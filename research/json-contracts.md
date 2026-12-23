# Contrats JSON et modèles par feature (ComposeCV → SwiftUICV)

Ticket : #2 — carte : #1. Recherche faite le 2026-12-23.

**Sources primaires uniquement** : les 4 fichiers JSON récupérés en direct (HTTP 200, sans authentification) sur
`https://pub-fba7df2a6bea4ada805f19cb1dc2292b.r2.dev`, et le code Kotlin du dépôt ComposeCV (branche `master`, commit `c4d10f8`).

Les chemins de fichiers sont relatifs à la racine de ComposeCV. Abréviations des répertoires source :

| Abréviation | Chemin réel |
|---|---|
| `welcome/data/…` | `feature/welcome/data/src/main/java/com/adrienmandroid/composecv/feature/data/…` (attention : le package est `feature.data`, pas `feature.welcome.data`) |
| `welcome/domain/…` | `feature/welcome/domain/src/main/java/com/adrienmandroid/composecv/feature/welcome/domain/…` |
| `welcome/ui/…` | `feature/welcome/ui/src/main/java/com/adrienmandroid/composecv/feature/welcome/ui/…` |
| `<f>/data/…`, `<f>/domain/…`, `<f>/ui/…` | `feature/<f>/<couche>/src/main/java/com/adrienmandroid/composecv/feature/<f>/<couche>/…` pour `experience`, `skills`, `other` |
| `core/data/…` | `core/data/src/main/java/com/adrienmandroid/composecv/data/…` |
| `core/model/…` | `core/model/src/main/java/com/adrienmandroid/composecv/model/…` |
| `core/ui/…` | `core/ui/src/main/java/com/adrienmandroid/composecv/core/ui/…` |

---

## 0. Socle commun

### Réseau
- URL de base : `core/data/remote/ApiConstant.kt` (`BASE_URL`). Les chemins sont **en dur avec `/fr/`** dans chaque interface Retrofit (`welcome/data/remote/api/WelcomeApi.kt`, `experience/data/remote/ExperienceApi.kt`, `skills/data/remote/api/SkillApi.kt`, `other/data/remote/api/OtherApi.kt`). Aucune autre langue n'est demandée.
- Décodage : kotlinx.serialization avec `Json { ignoreUnknownKeys = true }` (`core/data/remote/RetrofitInstance.kt`). Les clés JSON inconnues sont ignorées ; une clé **requise** absente ou une **valeur d'enum inconnue** (ex. `style: "FOO"`, `icon: "TWITTER"`) fait échouer le décodage du fichier entier → exception non rattrapée hormis `NoConnectivityException`. Équivalent Swift : `JSONDecoder` + `Codable` se comporte pareil sur les enums inconnues.
- Hors ligne : `NetworkConnectionInterceptor` lève `NoConnectivityException` si le réseau n'a pas `NET_CAPABILITY_INTERNET` + `NET_CAPABILITY_VALIDATED` (`core/data/remote/NetworkConnectionInterceptor.kt`).

### Offline-first (`core/data/ResponseLocalAndRemoteManager.kt`)
1. On observe le flux local (Room).
2. Si le local renvoie `Response.Error` (= **base vide** pour la feature), on appelle le remote ; en cas de succès on **écrit en base et on n'émet rien** : c'est la ré-émission du flux Room qui alimente l'UI. Donc la forme qui atteint l'UI est **toujours** celle relue depuis Room, jamais celle du réseau.
3. `NoConnectivityException` → `Response.Error()` → écran d'erreur.
4. **Règle cachée importante : il n'y a aucun rafraîchissement.** Dès que la base contient des données, le remote n'est plus jamais appelé (pas de TTL, pas de pull-to-refresh, pas de suppression). Une mise à jour du JSON sur R2 n'atteint un utilisateur existant qu'après effacement des données de l'app. La base est en `version = 1` avec `fallbackToDestructiveMigration(false)` (`app/src/main/java/com/adrienmandroid/composecv/database/AppDatabase.kt`, `app/src/main/java/com/adrienmandroid/composecv/di/DatabaseModule.kt`).
5. Ordre d'affichage : aucune requête DAO n'a d'`ORDER BY` ; en pratique SQLite rend l'ordre d'insertion (rowid auto-incrémenté) = **ordre du tableau JSON**. Sur iOS, SwiftData ne garantit aucun ordre → il faudra stocker un index de position explicite.

### Types partagés
- `Response<H, L>` = `Success(header: H?, page: List<L>)` | `Error` (`core/model/response/Response.kt`). `H` vaut `Unit` partout sauf Welcome (`WelcomeHeader`).
- `PageState<T>` = `Loading` | `Content(value)` | `Error` (`core/ui/states/PageState.kt`). Chaque ViewModel démarre en `Loading`, passe à `Content` sur `Success`, à `Error` sinon.
- `Dates(begin: Date, end: Date?)` (`core/model/Dates.kt`) ; `end == null` = « en cours ».
- `Link(url, text)` (`core/model/Link.kt`) : **inutilisé** (commenté dans `experience/domain/model/Experience.kt`).
- `TypographyEnum` (`core/model/TypographyEnum.kt`) : `H1…H6, SUBTITLE1, SUBTITLE2, BODY1, BODY2, BODY1BOLD, BUTTON, CAPTION, OVERLINE`. Mappé vers Material 2 dans `core/ui/TypographyMapperExt.kt` ; `BODY1BOLD` = `body1` + `FontWeight.Bold`. Seul Welcome l'utilise (valeurs servies aujourd'hui : `H4`, `H5`, `BODY1`, `BODY1BOLD`). Le même enum est dupliqué 3 fois (remote `TypographyRemoteBody`, local `TypographyLocalEntity`, domain) avec des `when` de conversion 1-pour-1.

### Dates : stockage Room (`core/data/local/RoomDateConverter.kt`)
- JSON : epoch **millisecondes** (`Long`). Remote → domain : `Date(long)`.
- Domain → Room : `SimpleDateFormat("yyy-MM-dd", Locale.FRANCE)` dans le **fuseau du téléphone** → la date est **tronquée au jour** et relue à minuit local. Comme la lecture se fait toujours via Room (cf. §0), l'heure est systématiquement perdue.
- Tous les timestamps servis sont **minuit heure de Paris** (ex. `800056800000` = `1995-05-09T22:00Z` = `1995-05-10 00:00 Europe/Paris`), sauf deux qui ont une heure arbitraire (`1728075200000` = 2024-10-04 22:53 Paris, `1699575200000` = 2023-11-10 01:13 Paris). Conséquence : sur un téléphone dans un fuseau à l'ouest de Paris (UTC, Amériques), les dates affichées sont **décalées d'un jour** (le 10 mai devient le 9 mai). Pour iOS : soit formater avec `TimeZone(identifier: "Europe/Paris")`, soit accepter ce comportement ; SwiftData stocke `Date` nativement, la troncature-au-jour n'est donc pas à reproduire.

### Durées : `getDifferenceInts` (`core/ui/DateTimeValueExt.kt`) — c'est le « DateDifferenceCalculator »
```kotlin
val endDate = end ?: Date()                       // fin nulle = aujourd'hui
val diffDays = (abs(endDate.time - begin.time) / 86_400_000).toInt()
numberYears  = diffDays / 365                     // pas d'années bissextiles
numberMonths = (diffDays % 365) / 31              // mois de 31 jours, volontairement approximatif
```
- `abs` : l'ordre begin/end n'importe pas (exploité pour l'âge, cf. Welcome).
- Approximation : l'âge et les durées « basculent » quelques jours trop tôt (1 jour par 29/02 traversé).

Formatage (`core/ui/DateTimeManagerStringExt.kt`, chaînes `core/ui/src/main/res/values/strings.xml`) :
- `Date?.toMonthString()` : malgré son nom, `DateFormat.getDateInstance(DateFormat.DEFAULT, locale)` → date **complète** au style medium de la locale (fr : « 10 mai 1995 »). `null` → « A ce jour ».
- `Difference.getDifferenceToString()` : années>0 et mois>0 → `"%1$s, %2$s"` (« 2 années, 3 mois ») ; sinon années seules (« 1 année » / « N années ») ; sinon mois seuls (« N mois ») ; sinon « Moins d'un mois ».
- `Difference.getDifferenceYearsToString()` : `"%1$s ans"` avec `numberYears`.
- Les chaînes n'existent qu'en français (`values/` uniquement).

### Tests unitaires (`app/src/test/java/com/adrienmandroid/composecv/`)
- `DateDifferenceCalculatorTest.kt` : 10 mai 1995 → 10 mai 1996 = (1 an, 0 mois) ; 10 mai → 15 juillet 1995 = (0, 2) (66 jours / 31) ; `Date()`→`Date()` = (0, 0).
- `ConvertDateStringToLong.kt` : helper `"dd MMMM yyyy"` + `Locale.FRANCE` (fuseau par défaut de la JVM).
- `MyDateConverter.kt` : entièrement commenté (bac à sable pour calculer des timestamps, montre `556 jours → 1 an 6 mois`).
- Aucun test sur les converters JSON/Room ni sur le formatage.

### Texte riche (HTML)
`String.toAnnotatedString()` (`core/ui/SpannedUtilExt.kt`) = `Html.fromHtml(FROM_HTML_MODE_LEGACY)` puis conservation de **gras, italique, souligné, couleur** uniquement. Les JSON utilisent `<b>` et `<br>`. Utilisé pour : citation Welcome (`welcome/ui/element/QuoteTextDraw.kt`), `informations[].name` des expériences (`experience/ui/elements/ExperienceDetailsItem.kt`), `explanation` des skills (`skills/ui/element/SkillCard.kt`). Partout ailleurs le texte est brut. Sur iOS, `AttributedString(markdown:)` ne lit pas le HTML : prévoir un mini-parseur `<b>`/`<br>` (ou `NSAttributedString(html:)`, lourd et main-thread).

### Images
Toutes les images sont des **URL absolues** vers le même bucket R2 (`.png`, `.jpg`, `.jpeg`), stockées telles quelles (String) en base. Chargement via Coil 3 avec cache mémoire + **disque** activés (`core/ui/LoadingPicture.kt`, `other/ui/elements/quote/QuoteCardDraw.kt`, `other/ui/elements/study/StudyCard.kt`) ; placeholder `core_placeholder` en cas d'erreur. **Les images ne sont pas stockées dans Room** : le hors-ligne des images repose uniquement sur le cache disque HTTP de Coil (donc une image jamais vue en ligne n'est pas disponible hors ligne). Inventaire : 2 header Welcome + 1 image Welcome + 8 logos d'expérience (6 fichiers distincts) + 6 hobbies + 3 logos d'études + 3 images de citations = **23 URL, 21 fichiers distincts**.

---

## 1. Welcome — `GET /fr/welcome/welcome.json`

### Forme JSON servie
```jsonc
{
  "header": { "profilePictureUrl": "https://…/fr/welcome/profile_picture.jpeg",
              "backgroundPictureUrl": "https://…/fr/welcome/background_picture.jpeg" },
  "body": [                                   // liste hétérogène, discriminée par "type"
    { "type": "TEXT", "value": "Adrien MICHEL", "style": "H4", "icon": null },
    { "type": "TEXT", "value": "Ingénieur développeur Android", "style": "H5", "icon": null },
    { "type": "BIRTHDAY", "value": "800056800000", "style": "BODY1", "icon": null },   // epoch ms EN STRING
    { "type": "TEXT", "value": "adrienpmichel@gmail.com", "style": "BODY1", "icon": "MAIL",
      "clickable": { "type": "Mail", "value": "adrienpmichel@gmail.com" } },
    { "type": "TEXT", "value": "Paris, France", "style": "BODY1", "icon": "LOCATION" },
    { "type": "TEXT", "value": "github.com/AdrienMDevMobile", "style": "BODY1", "icon": "GITHUB",
      "clickable": { "type": "Web", "value": "https://github.com/AdrienMDevMobile" } },
    { "type": "TEXT", "value": "linkedin.com/adrien-michel-android", "style": "BODY1", "icon": "LINKEDIN",
      "clickable": { "type": "Web", "value": "https://www.linkedin.com/in/adrien-michel-android/" } },
    { "type": "QUOTE", "value": "Ingénieur en informatique,<br>j'ai développé une <b>passion</b>…", "style": null, "icon": null },
    { "type": "TEXT", "value": "Keywords:", "style": "BODY1BOLD", "icon": null },
    { "type": "KEYWORDS", "keywords": ["Android", "Kotlin", "Compose", "Growth mindset", "Creativity"] },
    { "type": "IMAGE", "value": "https://…/fr/welcome/auboulotavelo.png",
      "imageDescription": "Au boulot à velo", "tint": true }
  ]
}
```

### RemoteBody (`welcome/data/remote/elements/WelcomeRemoteResponse.kt`, `WelcomeRemoteBodyElement.kt`, `ClickableRemoteBody.kt`, `IconRemoteBody.kt`, `welcome/data/remote/WelcomeRemoteResponseHeader.kt`, `welcome/data/remote/TypographyRemoteBody.kt`)
- `header` et `body` **requis** ; `header.profilePictureUrl`, `header.backgroundPictureUrl` requis.
- Élément : `type: String` requis ; tout le reste optionnel : `value: String?`, `style: TypographyRemoteBody?`, `icon: IconRemoteBody?` (`MAIL|LOCATION|GITHUB|LINKEDIN`), `clickable: {type: String?, value: String?}?`, `imageDescription: String?`, `tint: Boolean = false`, `keywords: [String]?`.

### Remote → domain (`welcome/data/converter/WelcomeRemoteConverterExt.kt`) — règles cachées
Les éléments invalides sont **silencieusement supprimés** (`mapNotNull` dans `welcome/data/remote/WelcomeRemoteDataSourceApiImpl.kt`) :
| `type` | Condition | Domain |
|---|---|---|
| `IMAGE` | `value != null` | `WelcomeImage(source=value, description=imageDescription, tint)` |
| `QUOTE` | `value != null` | `WelcomeQuote(quote=value)` (`style` ignoré) |
| `TEXT` | `value != null && style != null` | `WelcomeText(icon, value, style, clickable)` |
| `KEYWORDS` | `keywords != null` | `WelcomeKeywordList([Keyword])` |
| `BIRTHDAY` | `value` parsable en `Long` | `BirthdayText(Date(ms))` (`style`/`icon` ignorés) |
| autre | — | supprimé |
- `clickable.type` : `"Web"` → `WebClick(url)`, `"Mail"` → `MailClick(address)` (casse exacte), sinon `null` (texte non cliquable). `value` null → `null`.
- Domain : `welcome/domain/model/WelcomeBodyElement.kt` (sealed : `WelcomeImage`, `WelcomeKeywordList`, `WelcomeQuote`, `WelcomeText`, `BirthdayText`), `WelcomeHeader.kt`, `WelcomeIcon.kt`, `Clickable.kt`, `Keyword.kt`.

### Domain ↔ Room (`welcome/data/converter/WelcomeBodyLocalConverterExt.kt`, `WelcomeHeaderLocalConverterExt.kt`, `WelcomeLocalClickableConverterExt.kt`, `WelcomeLocalKeywordConverterExt.kt`, `WelcomeLocalIconConverterExt.kt`, `WelcomeLocalTypographyLocalConverterExt.kt`)
- Table `welcome_header` (`WelcomeHeaderEntity`: `id` auto, `profilePicture`, `backgroundPicture`) ; lue avec `LIMIT 1`.
- Table `welcome_elements` (`WelcomeElementEntity`) : table « à plat » unique, `id` auto, `type` (`BIRTHDAY|IMAGE|KEYWORDS|QUOTE|TEXT`), `value?`, `style?`, `icon?`, `clickableType?` (`WEB|MAIL`, ≠ casse du JSON), `clickableValue?`, `imageResId?` (**mort**, jamais écrit), `imageDescription?`, `tint`.
- Règles : `BIRTHDAY` stocké en `"yyy-MM-dd"` (troncature au jour, §0) ; **`KEYWORDS` stockés en une String jointe par `,`** puis re-splittés → un mot-clé contenant une virgule serait coupé en deux.
- Lecture (`welcome/data/local/WelcomeLocalDataSourceRoomImpl.kt`) : `zip` des deux flux ; `Error` si header absent **ou** body vide.
- `TODO v3 delete all before inserting new` dans `WelcomeHeaderDao.kt` : confirme qu'aucun remplacement n'est géré.

### UI (`welcome/ui/viewmodel/WelcomeViewModel.kt`, `WelcomePageUiState.kt`, `welcome/ui/element/WelcomeConverterExt.kt`, `welcome/ui/WelcomeScreen.kt`)
- Pas de UI state dédié par élément : `WelcomePageUiState(header, body: List<WelcomeBodyElement>)` expose directement le domain. Header null → `WelcomeHeader("", "")`.
- Rendu par élément (`CheckUiType`) :
  - `WelcomeText` → icône 24dp optionnelle + texte avec `style.toMaterialTypography()` ; si cliquable : **souligné** + `clickable` (`TextDraw.kt`). Texte brut (pas de HTML).
  - `BirthdayText` → **âge** calculé : `Dates(Date(), naissance).getDifferenceInts().getDifferenceYearsToString()` → « 31 ans », style `body1` forcé (le `style` JSON est ignoré). Avec l'approximation 365 j, l'âge change ~8 jours avant l'anniversaire (8 années bissextiles depuis 1995).
  - `WelcomeQuote` → HTML (`QuoteTextDraw.kt`).
  - `WelcomeKeywordList` → puces (`Keywords.kt`).
  - `WelcomeImage` → 80×80 dp, `ContentScale.Fit`, **si `tint` : teinte `onBackground`** (image monochrome adaptée au mode sombre) (`ImageDraw.kt`).
- Liens : le ViewModel pousse l'URL/l'adresse dans des LiveData one-shot ; l'écran lance `ACTION_SENDTO mailto:<adresse>` pour Mail et **`ACTION_VIEW "https://$webEvent"`** pour Web (`WelcomeScreen.kt` l.40). Or le JSON fournit déjà `https://…` → l'URI devient `https://https://github.com/…`. **Bug probable côté Android** ; sur iOS utiliser `value` tel quel avec `Link`/`openURL`.

---

## 2. Experience — `GET /fr/experience/experiences.json`

### Forme JSON servie (tableau racine, 8 éléments)
```jsonc
[
  {
    "name": "Mécénat pour Open Food Fact",
    "employer": "Astek",                      // ABSENT sur les expériences perso (4/8)
    "logoUrl": "https://…/fr/experience/exp_off.png",
    "expDates": { "begin": 1728075200000, "end": null },   // end null = en cours (3/8)
    "professional": true,
    "informations": [ { "name": "Travail sur<b> Flutter</b>" }, … ]   // HTML
  }, …
]
```

### Chaîne
- RemoteBody (`experience/data/remote/ExperienceRemoteBody.kt`) : `name`, `logoUrl`, `expDates{begin: Long, end: Long?}`, `professional`, `informations[{name}]` requis ; `employer: String? = null`.
- Domain (`experience/domain/model/Experience.kt`) : même forme, `expDates: Dates`. Conversion 1-pour-1 (`experience/data/converter/ExperienceRemoteConverterExt.kt`).
- Room (`experience/data/local/Experience.kt`, `ExperienceDao.kt`, `experience/data/converter/ExperienceLocalConverterExt.kt`) : `experiences` (`experienceId` auto, `name`, `employer?`, `logo_url`, `date_start`/`date_end?` en String `yyy-MM-dd`, `professional`) + `experience_information` (`informationId`, `parentExperienceId`, `name`) en 1-N via `@Relation`. Pas de clé étrangère déclarée ni d'ordre sur les informations.
- Lecture : `Error` si aucune expérience (`ExperienceLocalDataSourceRoomImpl.kt`).
- UI state (`experience/ui/state/ExperienceUiState.kt`, `UiConverterExt.kt`) — **règles métier** :
  - `expDuration = expDates.getDifferenceInts()` (fin nulle = aujourd'hui, donc la durée d'une expérience en cours évolue).
  - `professional == true` → `headerColor = colorLighterGreen`, contenu noir, élévation 6dp ; sinon `colorDarkerGreen`, couleur de contenu non spécifiée, élévation 2dp. C'est le **seul** usage de `professional` (pas de section/filtre séparé).
  - `informations` → `List<String>` (HTML rendu à l'affichage).
- Affichage dates (`experience/ui/elements/ExperienceAdditionalInfo.kt`) : `"<début> - <fin|A ce jour>"`, puis la durée, puis `employer` **seulement s'il est non nul**. Le logo est dessiné avec `ColorFilter.tint(contentColor)` (`ExperienceHeader.kt` l.48) → les logos sont traités comme des pictogrammes monochromes.

---

## 3. Skills — `GET /fr/skills/skills.json`

### Forme JSON servie (tableau racine, 14 éléments, 2 variantes)
```jsonc
[
  { "name": "Android", "targetValue": 0.8,
    "explanation": "La technologie qui <b>me plait le plus</b>.<br>…" },          // variante pourcentage (12/14)
  { "name": "Mad skills",
    "subSkills": { "first": "Growth mindset", "second": "Capacité d'apprentissage" },
    "explanation": "Growth mindset (état d’esprit de croissance) : …" }           // variante sous-compétences (2/14)
]
```
Valeurs de `targetValue` servies : 0.5, 0.6, 0.7, 0.8, 0.9.

### Chaîne
- RemoteBody (`skills/data/remote/SkillRemoteBody.kt`) : `name`, `explanation` requis ; `targetValue: Float? = null` ; `subSkills: {first, second}? = null` (les deux sous-champs requis si l'objet est présent).
- Remote → domain (`skills/data/converter/SkillRemoteConverterExt.kt`) : **`targetValue` prioritaire** (si les deux sont présents, `subSkills` est ignoré) → `PercentageSkill` ; sinon `subSkills` → `Subskills` ; sinon **élément supprimé** (`mapNotNull`, `SkillRemoteDataSourceApiImpl.kt`). Domain : `skills/domain/model/Skill.kt` (sealed, avec `uid` mis à 0 depuis le remote).
- Room (`skills/data/local/Skill.kt`, `skills/data/converter/SkillLocalConverterExt.kt`) : table unique `skills` (`uid` auto, `name`, `target_value?`, `sub_skill_one?`, `sub_skill_two?`, `explanation`) ; même règle de discrimination à la relecture (les deux sub-skills doivent être non nulls).
- UI state (`skills/ui/state/SkillUiState.kt`, `ConverterExt.kt`) :
  - `percentString = (targetValue * 100).toInt() + "%"` (troncature `toInt()`, pas d'arrondi ; sur iOS utiliser le même calcul en `Float` pour la parité).
  - Couleur : `>= 0.8` → `colorSkillHigh`, `>= 0.6` → `colorSkillMedium`, sinon `colorSkillLow`.
  - `explanation` en HTML.

---

## 4. Other — `GET /fr/others/others.json`

### Forme JSON servie (objet à 4 listes)
```jsonc
{
  "hobbies":   [ { "name": "League of Legends", "pictureUrl": "https://…/fr/others/hobby_lol.jpg", "category": "Hobby, compétition" }, … ],  // 6
  "studies":   [ { "logoUrl": "https://…/fr/others/image_ece.png", "name": "ECE Paris", "diploma": "Diplome d'ingénieur",
                   "dates": { "begin": 1504562400000, "end": 1593900000000 } }, … ],                                                  // 3
  "quotes":    [ { "text": "Intelligence is the ability to adapt to change.", "author": "Stephen Hawking",
                   "imageUrl": "https://…/fr/others/quote_stephen_hawing.png" }, … ],                                                // 3
  "gratitudes":[ { "text": "Merci à Manon F et Jérome L pour leurs conseils…" }, … ]                                                // 3
}
```
Tous les champs sont **requis** (`other/data/remote/OtherJsonBody.kt`, `other/data/remote/elements/*RemoteBody.kt`) sauf `studies[].dates.end: Long?`. Certains textes ont une espace en tête (`" Become a better person…"`, `" Merci à Frédéric U.…"`) qui n'est pas nettoyée.

### Chaîne
- Remote → domain (`other/data/remote/OtherRemoteDataSourceApiImpl.kt`, `other/data/converter/*ConverterExt.kt`) : `List<OtherComponent>` = `[Studies, Hobbies, Quotes, Gratitudes]` ; `Gratitudes` ne garde que `List<String>`. Domain : `other/domain/model/OtherComponent.kt` (sealed : `Hobbies`, `Quotes`, `Studies`, `Version`, `Gratitudes`, `Signature`), `Hobby.kt`, `Quote.kt`, `Study.kt`, `VersionName.kt`.
- Room (`other/data/local/*LocalEntity.kt`, `other/data/local/dao/*Dao.kt`) : 4 tables plates `hobbies`, `studies` (dates en String `yyy-MM-dd`), `quotes`, `gratitudes`. Écriture dans une transaction (`OtherLocalDataSourceRoomImpl.kt`).
- Lecture : `combine` des 4 flux + `debounce(500)` ; une section vide est **omise** (pas d'erreur) ; `Error` seulement si les 4 sont vides. **Ordre des sections imposé par le code local** : `Studies, Quotes, Hobbies, Gratitudes` (≠ ordre JSON et ≠ ordre du remote, qui n'est jamais affiché).
- Ajouts non issus du JSON (`other/data/OtherRepositoryImpl.kt`) : sur tout `Success`, on ajoute en fin de liste `Version(versionNameRepository.getAppVersionName())` puis `Signature`. **Surprise** : `VersionNameRepository.getAppVersionName()` renvoie `Build.VERSION.RELEASE(_OR_CODENAME)`, c'est-à-dire la **version d'Android du téléphone**, pas la version de l'app (`other/data/VersionNameRepository.kt`), affichée « Version %1$s ». Probablement un bug ; sur iOS, utiliser `CFBundleShortVersionString`.
- UI state (`other/ui/state/OtherComponentUiState.kt`, `UiConverterExt.kt`, `StudyUiState.kt`, `QuoteUiState.kt`, `HobbyUiState.kt`) — **règles métier** :
  - Citations : `textPosition = LEFT` si index pair, `RIGHT` si impair (alternance de mise en page, `other/ui/elements/quote/QuoteSuccess.kt`).
  - Études : `isLongString = name.length > 10` → change le style de texte de la carte (`other/ui/elements/study/StudyCard.kt` l.128) ; dates affichées `"<début> - <fin|A ce jour>"` via `toMonthString` (l.150). Pas de calcul de durée pour les études.
  - Hobbies, gratitudes : passage direct.

---

## 5. Ce qui compte pour SwiftUICV (#9 modèle SwiftData, #7 images hors ligne, #5 parité)

1. **Pas de rafraîchissement côté Android** : la base est remplie une seule fois. Décider explicitement pour iOS (reproduire « une fois pour toutes » ou ajouter un refresh / TTL / remplacement complet). Si refresh : il faut une stratégie de remplacement (Android n'a aucune clé naturelle, que des id auto-incrémentés, et dupliquerait les lignes s'il ré-insérait).
2. **Ordre** : à stocker explicitement (`position: Int`) dans SwiftData — Android dépend implicitement du rowid. L'ordre des sections de « Other » est fixé par le code, pas par le JSON.
3. **Welcome est une liste hétérogène pilotée par le serveur** (server-driven UI) : en SwiftData, soit une entité plate « à la Room » (`type` + champs optionnels), soit un enum `Codable` stocké en bloc. Les éléments inconnus/incomplets doivent être ignorés, pas faire échouer le décodage — sauf les enums (`style`, `icon`) qui font échouer Android : à décider (plus tolérant sur iOS ?).
4. **`BIRTHDAY.value` est une String** contenant un epoch ms, alors que les autres dates sont des nombres. L'UI n'affiche jamais la date mais **l'âge**.
5. **Dates** : epoch ms ; l'intention est des dates calendaires de Paris. Android tronque au jour dans le fuseau du téléphone (décalage d'un jour possible). Les durées utilisent 365 j/an et 31 j/mois — à reproduire à l'identique pour la parité, avec les 3 cas de test ci-dessus comme tests XCTest.
6. **HTML** (`<b>`, `<br>`) dans 3 champs : prévoir un parseur minimal.
7. **Images** : 21 fichiers distincts, URL absolues, non persistés en base ; le hors-ligne Android = cache disque Coil seulement. Plusieurs images sont **teintées** (logos d'expérience toujours ; image Welcome si `tint`) → assets à traiter comme templates (`.renderingMode(.template)`).
8. **Liens** : seulement 3 dans Welcome (1 mail, 2 web). Le bug `https://https://` d'Android ne doit pas être reproduit.
9. **Version** affichée = version de l'OS sur Android (bug) ; utiliser la version de l'app sur iOS.
10. Langue : `/fr/` codé en dur ; chaînes UI en français uniquement.
