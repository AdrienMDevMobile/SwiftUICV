# Patron offline-first SwiftData en parité avec `ResponseLocalAndRemoteManager`

Recherche pour l'issue #3 (carte : #1). Cible : iOS 17 minimum, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, approachable concurrency, `MEMBER_IMPORT_VISIBILITY`.

## TL;DR

- **Pas besoin d'observer le store.** Avec la parité stricte (réseau seulement si le cache est vide, jamais de rafraîchissement, aucun autre écrivain), le `Flow` Android n'émet en pratique qu'**une seule** valeur utile : `Success` lu en local, ou `Success` ré-émis par Room après la sauvegarde, ou `Error`. Une simple fonction `async` qui lit, va chercher sur le réseau si c'est vide, sauvegarde, puis **relit** le store donne exactement le même résultat observable, sans `@Query`, `ModelContext.didSave` ni Observation.
- **Tout sur le main actor avec `container.mainContext`.** Les données font quelques Ko, `await URLSession.data(from:)` ne bloque pas le main thread, et ça évite `@ModelActor` ainsi que tous les problèmes de conformances isolées / `nonisolated` qu'introduit l'isolation par défaut à MainActor.
- **Modèle de données :** un `@Model` par élément de liste racine, avec un champ `position: Int` explicite pour l'ordre. Les sous-listes (ex. `informations`) sont stockées comme **attributs Codable** (`[Info]`), pas comme `@Relationship` : les relations to-many de SwiftData **ne conservent pas l'ordre**.
- **Erreurs :** n'importe quelle erreur lancée par la partie réseau donne `.error`. `Response.Error` n'a pas de payload, donc distinguer « pas de réseau » des autres erreurs n'apporte rien à l'UI. Attention : `URLSession` ne lance pas d'erreur sur un HTTP 4xx/5xx, il faut vérifier le status code.
- **Tests :** `ModelConfiguration(isStoredInMemoryOnly: true)`, un container neuf par test (Swift Testing parallélise), suite `@MainActor`.

## 1. Comportement Android de référence (lu dans le code)

`core/data/.../ResponseLocalAndRemoteManager.kt` :

```kotlin
fun get(): Flow<Response<H, L>> = local.getData()
    .distinctUntilChanged().transform { localData ->
        if (localData is Response.Error) {
            try {
                val remoteData = remote.getData()
                if (remoteData is Response.Success) local.saveData(remoteData) // Room ré-émet Success
                else emit(remoteData)
            } catch (_: NoConnectivityException) { emit(Response.Error()) }
        } else emit(localData)
    }.flowOn(Dispatchers.IO)
```

- `ExperienceLocalDataSourceRoomImpl.getData()` renvoie `Response.Error()` si la table est vide, sinon `Success`.
- `NoConnectivityException` n'est levée que par `NetworkConnectionInterceptor`, en pré-contrôle (`ConnectivityManager`, `NET_CAPABILITY_INTERNET` + `VALIDATED`).
- **Trou de parité côté Android :** `ExperienceRemoteDataSourceApiImpl` ne capture rien, et aucun ViewModel n'a de `.catch`. Un timeout, une `UnknownHostException`, une `HttpException` Retrofit (non-2xx) ou une erreur de désérialisation **ne sont donc pas** convertis en `Error` : elles remontent dans le `Flow` (crash ou flux mort). La reproduire à l'identique n'a pas d'intérêt. Recommandation : toute erreur → `.error` (écart volontaire, à acter dans le spec).
- Séquences observables : cache plein → `[Success(local)]`. Cache vide + réseau OK → `[Success(relu après save)]`. Cache vide + échec → `[Error]`, sans nouvel essai tant que le flux n'est pas recollecté. Tout cela tient dans une seule valeur de retour.

## 2. Observer le store hors des vues sur iOS 17 : options

| Option | Verdict |
|---|---|
| `@Query` | Uniquement dans une vue SwiftUI : c'est un `DynamicProperty` ([doc Query](https://developer.apple.com/documentation/swiftdata/query), iOS 17.0). Inutilisable dans un repository/ViewModel, et il court-circuiterait la couche data. **Rejeté.** |
| `ModelContext.didSave` (NotificationCenter) + re-fetch | Disponible en iOS 17.0, « posts when the context finishes processing pending inserts, changes, and deletes » ; `userInfo` contient les identifiants persistants ([doc](https://developer.apple.com/documentation/swiftdata/modelcontext/didsave)). Permet de construire un `AsyncStream` équivalent au `Flow` Room. Inutile ici, puisque le seul écrivain est le manager lui-même. **Alternative** si un jour il y a du rafraîchissement (hors périmètre, cf. #1). |
| Observation (`withObservationTracking`) | `@Model` rend chaque instance observable, mais pas le *résultat d'un fetch* : les insertions ne sont pas détectées. **Rejeté.** |
| SwiftData History (`fetchHistory`, `HistoryDescriptor`) | Sert à suivre les changements venus d'autres contextes ou processus ([WWDC24 « Track model changes with SwiftData history »](https://developer.apple.com/videos/play/wwdc2024/10075/)). API WWDC24, donc **iOS 18+** : indisponible en iOS 17. **Rejeté.** |
| **Fetch → (remote → save) → re-fetch, en une fonction `async`** | Même résultat observable que le `Flow` dans le périmètre de parité. Zéro machinerie. **Recommandé.** |

Si l'on tient à garder la forme « flux » du code Android pour la symétrie, on peut renvoyer un `AsyncStream` qui yield une seule valeur puis `finish()`. Ça coûte du code pour rien, je ne le recommande pas.

## 3. Patron recommandé (esquisse)

Fichiers sous `SwiftUICV/` (appartenance à la cible par dossier). Chaque fichier importe ce qu'il utilise (`MEMBER_IMPORT_VISIBILITY`).

```swift
// Core/Model/Response.swift
enum Response<Header, Item> {
    case success(header: Header?, page: [Item])
    case error
}

// Core/Data/ResponseLocalAndRemoteManager.swift
import Foundation

protocol ResponseLocalDataSource<Header, Item> {
    associatedtype Header
    associatedtype Item
    func getData() -> Response<Header, Item>          // .error si vide, comme Room
    func saveData(header: Header?, page: [Item]) throws
}

protocol ResponseRemoteDataSource<Header, Item> {
    associatedtype Header
    associatedtype Item
    func getData() async throws -> Response<Header, Item>
}

struct ResponseLocalAndRemoteManager<Local: ResponseLocalDataSource, Remote: ResponseRemoteDataSource>
where Local.Header == Remote.Header, Local.Item == Remote.Item {
    let local: Local
    let remote: Remote

    func get() async -> Response<Local.Header, Local.Item> {
        let cached = local.getData()
        guard case .error = cached else { return cached }    // cache présent : jamais de réseau
        do {
            let fresh = try await remote.getData()
            guard case let .success(header, page) = fresh else { return fresh }
            try local.saveData(header: header, page: page)
            return local.getData()                           // relecture = ré-émission Room
        } catch {
            return .error                                    // pas de réseau, HTTP, décodage, save
        }
    }
}
```

Source locale SwiftData (feature experience) :

```swift
// Features/Experience/Data/ExperienceEntity.swift
import Foundation
import SwiftData

@Model final class ExperienceEntity {
    var position: Int                 // l'ordre de fetch n'est pas garanti : on trie dessus
    var name: String
    var employer: String?
    var logoUrl: String
    var begin: Date
    var end: Date?
    var professional: Bool
    var informations: [ExperienceInfo] // attribut Codable : ordre conservé, pas de @Relationship
    init(position: Int, _ e: Experience) { /* copie des champs */ }
}

struct ExperienceInfo: Codable { var name: String }

// Features/Experience/Data/ExperienceLocalDataSource.swift
import SwiftData

struct ExperienceLocalDataSource: ResponseLocalDataSource {
    let context: ModelContext        // container.mainContext

    func getData() -> Response<Void, Experience> {
        let rows = (try? context.fetch(FetchDescriptor<ExperienceEntity>(sortBy: [SortDescriptor(\.position)]))) ?? []
        return rows.isEmpty ? .error : .success(header: nil, page: rows.map(\.domain))
    }

    func saveData(header: Void?, page: [Experience]) throws {
        for (i, e) in page.enumerated() { context.insert(ExperienceEntity(position: i, e)) }
        try context.save()           // save explicite : ne pas dépendre de l'autosave
    }
}
```

Source distante :

```swift
// Features/Experience/Data/ExperienceRemoteDataSource.swift
import Foundation

struct ExperienceRemoteDataSource: ResponseRemoteDataSource {
    var session: URLSession = .shared
    let url: URL   // https://pub-…r2.dev/fr/experience/experiences.json

    func getData() async throws -> Response<Void, Experience> {
        let (data, response) = try await session.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let dtos = try JSONDecoder().decode([ExperienceDTO].self, from: data)
        return .success(header: nil, page: dtos.map(\.domain))
    }
}
```

Le header `Void` correspond au `Unit` Android (`BasicResponse…`). Welcome est la seule feature qui pourrait avoir un header non vide : voir l'inventaire JSON (#2).

### 3.1 Absence de réseau

- `URLSessionConfiguration.waitsForConnectivity` vaut `false` par défaut ([doc](https://developer.apple.com/documentation/foundation/urlsessionconfiguration/waitsforconnectivity)) : sans réseau, la requête échoue tout de suite avec `URLError`. Ça joue le rôle du pré-contrôle de `NetworkConnectionInterceptor`, sans `NWPathMonitor`.
- Codes « connectivité » ([`URLError.Code`](https://developer.apple.com/documentation/foundation/urlerror/code)) : `notConnectedToInternet`, `networkConnectionLost`, `dataNotAllowed`, `internationalRoamingOff`, `cannotFindHost`, `cannotConnectToHost`, `dnsLookupFailed`, `timedOut`, `callIsActive`.
- Comme `Response.error` n'a pas de payload (pareil en Android), le `catch` global suffit. Ne créer un `isNoConnectivity` que si le spec exige un message UI différent (à trancher avec l'inventaire des états d'écran, #4).
- `URLSession` ne lance **pas** d'erreur sur un statut HTTP non-2xx (contrairement à Retrofit avec `HttpException`), d'où le `guard statusCode` ci-dessus.

## 4. Stocker du JSON imbriqué : attributs Codable vs `@Relationship`

- Types supportés : « basic value types… more complex value types, such as structs, enums, and codable types too, including collections ». Les types référence deviennent des relations ([WWDC23 « Meet SwiftData »](https://developer.apple.com/videos/play/wwdc2023/10187/)).
- `@Relationship(deleteRule: .cascade)` supprime les enfants avec le parent. Sans ce paramètre, la règle par défaut est *nullify* ([WWDC23 « Model your schema with SwiftData »](https://developer.apple.com/videos/play/wwdc2023/10195/)).
- **Piège principal : l'ordre.** Le store par défaut est Core Data, où une relation to-many est un `NSSet` non ordonné. `[Child]` revient donc dans un ordre arbitraire. Apple (DevRel, forums) confirme que ce n'est pas documenté et conseille de trier soi-même ([thread 735545](https://developer.apple.com/forums/thread/735545), [thread 756106](https://developer.apple.com/forums/thread/756106) : « SwiftData doesn't retain the order of a relationship »). Pour un CV où l'ordre des puces compte, une relation impose un champ `order` par enfant et un tri à la lecture.
- **Recommandation :**
  - Sous-listes feuilles, jamais requêtées, comme `informations: [{name}]` d'experience : **attribut Codable** (`[ExperienceInfo]`). L'ordre est conservé, pas de modèle enfant, pas de cascade, mapping DTO→entité trivial.
  - Éléments racine : un `@Model` par élément avec `position: Int`, et fetch trié par `position`. `FetchDescriptor` sans `sortBy` ne garantit aucun ordre.
  - `@Relationship` seulement si un sous-élément doit être requêté, filtré ou partagé. Rien de tel n'apparaît dans les 4 features.
- Pièges iOS 17 à garder en tête :
  - Ne pas filtrer ou trier (`#Predicate`, `SortDescriptor`) sur des champs *à l'intérieur* d'un attribut Codable : on trie seulement sur des propriétés scalaires du `@Model` (d'où `position`).
  - `#Unique` / `#Index` arrivent en iOS 18. En iOS 17, `@Attribute(.unique)` existe (upsert, [WWDC23 10195](https://developer.apple.com/videos/play/wwdc2023/10195/)), mais il est inutile ici : on n'insère qu'une fois, dans un store vide.
  - Tout changement de schéma = migration. Pour un cache, on peut aussi supprimer le store si l'ouverture échoue (à décider, hors parité).
- **Alternative plus paresseuse :** un seul `@Model CachedPayload { key: String; json: Data }` par endpoint, qui stocke la réponse brute et la redécode avec le même DTO que le remote. Un seul modèle, aucune migration quand le JSON évolue, même manager. Ce qu'on perd : la structure exploitable en SwiftData, et la ressemblance avec le schéma Room. Option valable à soumettre au grilling du modèle de données.

## 5. Isolation MainActor par défaut

État du projet : `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, `SWIFT_APPROACHABLE_CONCURRENCY = YES`, `SWIFT_VERSION = 5.0` (mode Swift 5 : la plupart des violations sont des warnings, pas des erreurs).

- [SE-0466](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0466-control-default-actor-isolation.md) (Swift 6.2) : les déclarations non annotées deviennent `@MainActor`, sauf le contenu d'un `actor`, ce qui est marqué `nonisolated`, et les types qui se conforment directement à un protocole héritant de `SendableMetatype` (exemple cité : les `CodingKeys`). `Task.detached` reste nonisolated.
- [SE-0470](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0470-isolated-conformances.md) (Swift 6.2, `InferIsolatedConformances`, activé par approachable concurrency) : la conformance `Decodable` d'un struct `@MainActor` implicite devient *isolée*. Elle n'est utilisable que depuis le main actor, et jamais avec une contrainte `Sendable`/`SendableMetatype`. Conséquence : `JSONDecoder().decode` appelé depuis le main actor marche, mais le même appel dans une fonction `nonisolated`/`@concurrent` ou dans un `@ModelActor` ne compile pas tant que le DTO n'est pas marqué `nonisolated struct`.
- `ModelContainer.mainContext` est `@MainActor` (« A model context that's bound to app's main actor », [doc](https://developer.apple.com/documentation/swiftdata/modelcontainer/maincontext), iOS 17.0). Il s'aligne naturellement sur l'isolation par défaut.
- `@ModelActor` (iOS 17.0, [doc](https://developer.apple.com/documentation/swiftdata/modelactor)) donne un contexte sérialisé hors du main thread. Sous isolation MainActor par défaut, les classes `@Model` sont inférées `@MainActor`. Pour les manipuler dans un model actor, il faut les déclarer `nonisolated @Model final class …`, d'après les retours de la communauté : [forum Apple 788262](https://developer.apple.com/forums/thread/788262), [Swift Forums](https://forums.swift.org/t/defaultisolation-mainactor-and-core-data-background-tasks/80569). Je n'ai pas pu le vérifier avec le compilateur (voir limites).
- **Recommandation :** rester entièrement sur le main actor (repository, data sources, `mainContext`). `await session.data(from:)` suspend sans bloquer, et décoder puis insérer quelques dizaines d'éléments est négligeable. Pas de `@ModelActor`, pas de `nonisolated`. Si un jour un traitement lourd apparaît : `nonisolated` sur les DTO, puis `@ModelActor` avec des `@Model` `nonisolated`, et on ne fait passer d'un acteur à l'autre que des `PersistentIdentifier` ou des structs du domaine (les `@Model` et `ModelContext` ne sont pas `Sendable`).

## 6. Tests (Swift Testing + container en mémoire)

```swift
import Foundation
import SwiftData
import Testing
@testable import SwiftUICV

@MainActor
struct ResponseLocalAndRemoteManagerTests {
    let container = try! ModelContainer(for: ExperienceEntity.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true))

    @Test func emptyCacheFetchesRemoteThenPersists() async throws {
        let local = ExperienceLocalDataSource(context: container.mainContext)
        let remote = FakeRemote(result: .success(header: nil, page: [.sample]))
        let manager = ResponseLocalAndRemoteManager(local: local, remote: remote)
        guard case let .success(_, page) = await manager.get() else { Issue.record(); return }
        #expect(page.count == 1)
        #expect(remote.calls == 1)
        _ = await manager.get()
        #expect(remote.calls == 1)       // jamais rafraîchi ensuite
    }

    @Test func noConnectivityGivesError() async {
        let manager = ResponseLocalAndRemoteManager(local: ExperienceLocalDataSource(context: container.mainContext),
                                                    remote: FakeRemote(error: URLError(.notConnectedToInternet)))
        guard case .error = await manager.get() else { Issue.record(); return }
    }
}
```

- `FakeRemote` est une `final class` (compteur `calls` mutable) qui implémente `ResponseRemoteDataSource`.
- `ModelConfiguration(isStoredInMemoryOnly: true)` : « persistent storage is ephemeral and exists only in memory » ([doc](https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:isstoredinmemoryonly:allowssave:groupcontainer:cloudkitdatabase:))).
- Swift Testing lance les tests **en parallèle par défaut**, dans le même processus ([Parallelization](https://developer.apple.com/documentation/testing/parallelization)) et crée une instance de suite par test. Un container stocké dans une propriété de la suite est donc neuf à chaque test et isolé. Pas besoin de `.serialized`.
- Marquer la suite `@MainActor`, car `mainContext` l'exige. La cible de tests a ses propres réglages : ne pas supposer qu'elle hérite de l'isolation MainActor par défaut.
- Garder une référence forte au `ModelContainer` pendant tout le test. Ne pas faire `ModelContainer(...).mainContext` en une ligne : le container serait libéré avant l'utilisation du contexte.
- Pour les XCUITest avec faux repository, le container en mémoire est aussi une option (lancement avec un argument → `isStoredInMemoryOnly`). L'injection reste à trancher (#1, « Not yet specified »).

## 7. Contraintes pour la décision du modèle de données

1. **Ordre :** chaque liste racine a besoin d'un `position: Int`, et les sous-listes ordonnées doivent être des attributs Codable, pas des `@Relationship`.
2. **Header :** `Response<Header, Item>` garde le header optionnel d'Android. Avec un `@Model` par item, un header réel (welcome ?) doit avoir son propre stockage (un `@Model` singleton ou un attribut). L'alternative « blob JSON par endpoint » règle ça d'office.
3. **Erreurs :** écart à acter : toute erreur remote/save → `.error`, alors qu'Android ne capture que `NoConnectivityException`.
4. **Deployment target :** le projet est actuellement à `IPHONEOS_DEPLOYMENT_TARGET = 27.3`. Il faut le passer à 17.0, sinon des API iOS 18+ (`#Unique`, `#Index`, History) seront utilisables par erreur.
5. **Concurrence :** tout reste sur le main actor. Les `@Model` restent implicitement `@MainActor`, ce qui est compatible avec `mainContext` et Swift Testing `@MainActor`.

## Alternatives considérées

- **`AsyncStream` + `ModelContext.didSave`** : copie plus fidèle du `Flow` Room, utile seulement s'il y a d'autres écrivains ou du rafraîchissement. Hors parité.
- **`@Query` dans les vues** : supprime la couche repository, contraire à la séparation domain/data/ui par protocoles décidée dans #1, et impossible à faker proprement dans les XCUITest.
- **`@ModelActor` en arrière-plan** : complexité de `nonisolated`, de conformances isolées et de transferts non-Sendable, pour quelques Ko de données. Rejeté.
- **`@Relationship` pour les sous-listes** : ordre perdu, modèle enfant et cascade à gérer. Rejeté pour les listes feuilles.
- **Blob JSON par endpoint** : le plus simple. Mis en concurrence avec le modèle structuré pour le grilling.

## Limites

- Les affirmations sur `@Model` sous isolation MainActor par défaut (besoin de `nonisolated` dans un `@ModelActor`) viennent des forums et des propositions SE. La sonde de compilation (`swiftc -typecheck -default-isolation MainActor` sur le SDK iOS 17) n'a pas pu tourner dans cet environnement (timeout). À vérifier au premier build.
- Les forums Apple 735545, 756106 et 788262 ont été consultés via des résumés de recherche (le site a répondu 429 à la lecture directe).
