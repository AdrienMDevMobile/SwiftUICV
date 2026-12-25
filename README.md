# SwiftUICV

Mon CV sous forme d'application iPhone native, écrite en SwiftUI.
Utilisation d'un workflow IA pour traduire l'application de Kotlin compose à Swift, SwiftUI !
L'application est en français. Elle tourne sur iPhone, en portrait uniquement, à partir d'iOS 17. Elle est écrite en Swift 6 et n'utilise aucune dépendance tierce.

## Écrans

### Accueil


<p>
  <img src="screenshots/01-accueil.png" alt="Accueil : photo de profil, nom, poste, âge et coordonnées" width="250">

</p>

### Expériences

<p>
  <img src="screenshots/02-experience.png" alt="Expériences : carte avec logo, intitulé, dates, durée et missions" width="250">
</p>

### Compétences

<p>
  <img src="screenshots/03-competences.png" alt="Compétences : cartes avec jauge de niveau" width="250">
</p>

### Autres

<p>
  <img src="screenshots/04-autres.png" alt="Autres : diplômes, citations et loisirs" width="250">

</p>

## Architecture

Chaque fonctionnalité (`Welcome`, `Experience`, `Skills`, `Other`) est découpée en trois dossiers :

- `Domain/` : modèles et protocole du repository ;
- `Data/` : DTO et repository réel, qui passe par `CachedLoader` (cache SwiftData) ;
- `UI/` : écrans et composants, affichés à travers `LoadableView` (chargement, erreur, contenu).

`Core/` regroupe les briques communes : `CachedLoader`, `LoadableView`, `Carousel`, `RemoteImage`, `Palette`, le rendu du HTML serveur (`AttributedString(lightHTML:)`), le calendrier de Paris et le texte des périodes.

## Compiler et lancer

Ouvrez `SwiftUICV.xcodeproj` dans Xcode et lancez le schéma `SwiftUICV`, ou utilisez la ligne de commande :

```sh
xcodebuild -project SwiftUICV.xcodeproj -scheme SwiftUICV \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

## Tests

Les tests sont des tests d'interface XCUITest, dans `SwiftUICVUITests/` :

```sh
xcodebuild test -project SwiftUICV.xcodeproj -scheme SwiftUICV \
  -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO
```

En Debug, l'argument de lancement `-uiTestScenario content|error|loading` remplace les repositories par les faux de `Testing/`, sans SwiftData ni réseau.
