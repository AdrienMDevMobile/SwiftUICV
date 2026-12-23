# Inventaire du thème et des comportements d'écran Android (ComposeCV)

Ticket : #4 (carte : #1). Source primaire : le code Kotlin de ComposeCV au commit `c4d10f8` (master) et son historique git. Tous les chemins sont relatifs à la racine de ComposeCV ; `…/` remplace le préfixe de paquet `src/main/java/com/adrienmandroid/composecv/`.

## 0. Synthèse

- Thème Material **2** (`androidx.compose.material`, pas Material 3) : palette verte monochrome, **aucune typographie personnalisée** (Typography M2 par défaut), formes 4 dp.
- 4 onglets, dans cet ordre : Accueil (départ), Expériences, Compétences, Autres. **Icônes seules, sans libellé visible** ; le libellé n'existe que comme `contentDescription`.
- Chaque écran a 3 états : `Loading` (spinner plein écran), `Error` (texte plein écran), `Content`. **Pas d'état vide dédié** : une liste vide affiche une page vide.
- Tout le contenu vient du serveur (Retrofit + cache Room) ; l'écran Accueil est entièrement piloté par le serveur (liste hétérogène d'éléments).
- L'accessibilité a fait l'objet d'une série de commits récents (scanner AccessibilityScanner par écran, previews 200 %, flèches de carrousel permanentes, `stateDescription` sur le bouton déplier). Il reste des trous (voir §8).

## 1. Thème

### 1.1 Couleurs (`core/ui/…/core/ui/theme/Color.kt`, `Theme.kt`)

Constantes :

| Nom Kotlin | Hex | Usage |
|---|---|---|
| `colorLighterGreen` | `#ADE350` | primary + surface (clair) ; en-tête expérience pro ; bordure (sombre) |
| `colorEvenGreen` | `#6FAB09` | primaryVariant (clair) |
| `colorFlashiestGreen` | `#91DE0B` | secondary (clair et sombre) ; point actif de l'indicateur de carrousel ; `carouselButton` (clair) |
| `colorDarkerGreen` | `#3D5E05` | primary (sombre) ; en-tête expérience non pro |
| `colorDarkestGreen` | `#284E11` | primaryVariant/secondaryVariant/surface (sombre) ; secondaryVariant (clair) ; points inactifs ; bordure (clair) |
| `colorSkillHigh` | `#49BF66` | barre de compétence ≥ 80 % |
| `colorSkillMedium` | `#F2D22E` | barre ≥ 60 % |
| `colorSkillLow` | `#F25749` | barre < 60 % |

Palettes (`ComposeCVTheme`, suit `isSystemInDarkTheme()`) ; les valeurs non surchargées sont les défauts Material 2 de `lightColors()`/`darkColors()` :

| Rôle | Clair | Sombre |
|---|---|---|
| primary | `#ADE350` | `#3D5E05` |
| primaryVariant | `#6FAB09` | `#284E11` |
| secondary | `#91DE0B` | `#91DE0B` |
| secondaryVariant | `#284E11` | `#284E11` |
| surface | `#ADE350` | `#284E11` |
| background (défaut M2) | `#FFFFFF` | `#121212` |
| onPrimary (défaut M2) | `#FFFFFF` | `#000000` |
| onSecondary (défaut M2) | `#000000` | `#000000` |
| onBackground / onSurface (défaut M2) | `#000000` | `#FFFFFF` |
| error (défaut M2, inutilisé) | `#B00020` | `#CF6679` |

Couleurs dérivées (extensions sur `Colors`, `Theme.kt`) :

| Extension | Clair | Sombre |
|---|---|---|
| `border` | `#284E11` | `#ADE350` |
| `onSurfaceTitle` | noir | blanc |
| `quoteBackground` | noir | `DarkGray` (`#444444`) |
| `onQuoteBackground` | blanc | blanc |
| `carouselButton` (défini, non utilisé) | `#91DE0B` | `#284E11` |

Le thème XML de l'activité (`app/src/main/res/values/themes.xml`, `purple_700 #3700B3`) n'est qu'un reliquat de démarrage : `MainActivity` passe en edge-to-edge avec barre d'état transparente (`app/…/MainActivity.kt`) et verrouille l'orientation en **portrait**.

### 1.2 Typographie

`MaterialTheme(colors, shapes, content)` sans paramètre `typography` → **Typography Material 2 par défaut** (police système Roboto). Styles réellement utilisés :

| Style M2 | Taille / graisse | Où |
|---|---|---|
| h5 | 24 sp, Normal (forcé Bold) | titre de carte expérience |
| h6 | 20 sp, Medium | titre de carte compétence |
| body1 | 16 sp | quasi tout le texte ; souvent forcé Bold (dates expérience, titres de section Autres, nom de hobby, mots-clés) |
| body2 | 14 sp | version ; textes de diplôme quand le nom fait > 10 caractères |
| styles libres | 24 sp / interligne 28 sp ; 12 sp | texte et auteur des citations (`QuoteCardComponents.kt`) |

L'écran Accueil reçoit le style depuis le serveur via `TypographyEnum` (H1…H6, SUBTITLE1/2, BODY1/2, BODY1BOLD, BUTTON, CAPTION, OVERLINE) mappé dans `core/ui/…/core/ui/TypographyMapperExt.kt`. Pour SwiftUI, il faudra une table `TypographyEnum` → `Font.TextStyle` (Dynamic Type) plutôt que des tailles fixes.

### 1.3 Formes

`core/ui/…/theme/Shape.kt` : small/medium 4 dp, large 0 dp ; `roundedTopEndSquare` = seul le coin haut-droit arrondi à 100 % (onglet de la « feuille » de l'accueil). Les cartes (expérience, compétence, diplôme, citation) appliquent `clip(RoundedCornerShape(25.dp))` **avant** le padding, donc la carte visible garde les coins 4 dp du thème ; le clip 25 dp ne rogne que la zone de padding (ombre).

## 2. Squelette de l'application (`app/`)

- `app/…/ui/MainScreen.kt` : `Scaffold` avec `bottomBar = BottomBar(...)`, padding `navigationBars`, contenu = `BottomNavGraphHost`.
- `app/…/navigation/BottomNavGraph.kt` : `NavHost`, `startDestination = "welcome"`. Onglets (`BottomNavElement(route, @StringRes name, imageSelected, imageUnSelected)`) :

| Ordre | Route | Libellé (`app/src/main/res/values/strings.xml`) | Icône Material (sélectionnée = pleine / non sélectionnée = contour) | Équivalent SF Symbol suggéré |
|---|---|---|---|---|
| 1 (départ) | `welcome` | Accueil | home | `house` / `house.fill` |
| 2 | `experience` | Expériences | work (mallette) | `briefcase` / `briefcase.fill` |
| 3 | `skill` | Compétences | lightbulb | `lightbulb` / `lightbulb.fill` |
| 4 | `other` | Autres | more (étiquette à trois points) | `ellipsis.rectangle` / `.fill` (à choisir) |

- `app/…/ui/nav/BottomBar.kt` → `BottomNavigation { BottomBarDesign(...) }`. `BottomBarDesign.kt` : `Surface(color = background)` contenant un filet de 1 dp (`Surface` couleur `surface` par défaut, donc vert) puis une `Row(Modifier.selectableGroup())`.
- `BottomBarItemDesign.kt` : `BottomNavigationItem` **sans `label`** (le label a été retiré, cf. ligne commentée supprimée en `05e9c07`), icône 30 dp, `contentDescription = stringResource(element.name)`, `selected = isSelected`. Couleur d'icône : `onBackground` (héritée de la `Surface`), non sélectionnée à alpha medium M2.
- `onClick = navController.navigate(route)` **sans `launchSingleTop` ni `popUpTo`** : chaque tap empile une destination (le bouton retour Android remonte l'historique des onglets, et re-taper l'onglet courant empile un doublon). Comportement à ne pas reproduire : `TabView` iOS est la bonne convention.

## 3. Briques partagées (`core/ui`)

- `states/PageState.kt` : `sealed interface PageState<T> { Content(value), Loading, Error }`. Chaque ViewModel démarre en `Loading`, collecte `repository.get()` et mappe `Response.Success` → `Content`, tout le reste → `Error`. Pas de rechargement / retry.
- `LoadingPage.kt` : `CircularProgressIndicator` couleur `primary`, centré plein écran, fond `background`. Pas de libellé d'accessibilité.
- `ErrorPage.kt` : texte centré « Erreur de chargement. Verifiez votre connection internet. » (`core/ui/src/main/res/values/strings.xml`). Pas de bouton réessayer, pas de live region.
- `LoadingPicture.kt` (`SelfLoadingPicture`) : Coil 3 `SubcomposeAsyncImage`, crossfade, caches mémoire+disque ; spinner pendant le chargement ; en erreur, image `core_placeholder` avec **`contentDescription = "placeholder"` codé en dur** (voir §8).
- `ShadowBelowStatusBar.kt` : bande `background` à 80 % d'opacité sous la barre d'état (Expériences, Compétences, Autres ; pas sur Accueil).
- `AutoResizeText.kt` : réduit la police de 5 % par passe tant que le texte déborde en hauteur (utilisé pour les citations).
- Carrousel : `carousel/CarouselArrows.kt` (boutons ronds 50 dp, chevrons 24 dp, `Button` M2 → fond `primary`, icône `onPrimary`), `CarouselPagerIndicator.kt` (points 8 dp, actif `#91DE0B`, inactifs `#284E11`, décoratifs). `CarouselScrollOnClick.kt` est vide.
- Dates : `DateTimeManagerStringExt.kt` — `DateFormat.DEFAULT` de la locale (fr : « 12 mars 2020 »), date de fin nulle → « A ce jour » ; durée « X années, Y mois » / « Moins d'un mois » via plurals (calcul approximatif 365 j/an, 31 j/mois, `DateTimeValueExt.kt`) ; âge « N ans ».
- HTML : `SpannedUtilExt.kt` convertit du HTML (gras, italique, souligné, couleur) en `AnnotatedString` — utilisé pour les détails d'expérience, les explications de compétence et la citation de l'accueil. En SwiftUI : `AttributedString(markdown:)` ou parse HTML équivalent.
- `PreviewFontScale200.kt` : annotation `@Preview(name = "Texte 200%", fontScale = 2f)` introduite en `53b81ca` et posée sur 29 fichiers de previews.

## 4. Accueil (`feature/welcome/ui`)

Fichiers : `…/feature/welcome/ui/WelcomeScreen.kt`, `viewmodel/WelcomeViewModel.kt`, `element/*`.

- États : `Loading` → `LoadingPage`, `Error` → `ErrorPage`, `Content(WelcomePageUiState(header, body))`. Header nul → `WelcomeHeader("", "")`.
- Mise en page (`WelcomeBottomSheet.kt`) : un `Box` avec **image de fond** (Coil, 250 dp de haut, pleine largeur, `contentDescription = null`, passe sous la barre d'état) recouverte par une `LazyColumn` : espace 20 dp → en-tête (`BottomsheetHeader.kt`) contenant la **photo de profil** ronde 140 dp (image 128 dp, anneau `background`, `contentDescription = null`) qui chevauche une bande de 32 dp au fond `background` et au coin haut-droit arrondi (`roundedTopEndSquare`) → éléments du corps sur fond `background`, padding 10 dp latéral / 5 dp haut. Effet « feuille » qui glisse sur la photo de fond au scroll.
- Corps piloté par le serveur (`WelcomeBodyElement`, `WelcomeConverterExt.kt`) :
  - `WelcomeImage(source, description?, tint)` → image Coil 80×80 `Fit`, teinte `onBackground` si `tint` ; `contentDescription = description` fourni par le serveur (null = décorative).
  - `WelcomeKeywordList` → `FlowRow` de pastilles « #mot » (body1 Bold, centré, fond `surface`, bordure 2 dp `border`, forme capsule).
  - `WelcomeQuote(quote HTML)` → encadré rectangulaire bordure 2 dp `border`, fond `surface`, texte body1 centré `onSurface`, padding 16.
  - `WelcomeText(icon?, value, style, clickable?)` → ligne icône 24 dp (MAIL, LOCATION, GITHUB, LINKEDIN ; `contentDescription = null`) + texte. Si `clickable` : texte **souligné** + `Modifier.clickable`.
  - `BirthdayText(date)` → âge calculé « N ans », body1.
- Liens : `Clickable.WebClick(url)` ouvre `https://$url` dans le navigateur ; `Clickable.MailClick(address)` ouvre `mailto:`. Passage par des LiveData d'évènement dans le ViewModel.
- Accessibilité : images de fond/profil et icônes décoratives masquées (`0b4eae7`) ; description des `WelcomeImage` rendue nullable de bout en bout (domaine, convertisseurs data) au lieu de la chaîne « @null » (`0b4eae7`). Previews 200 % sur en-tête, corps, mots-clés, citation (`53b81ca`). **Manques** : les textes cliquables n'ont ni rôle bouton/lien ni `onClickLabel` ; aucun `heading`.
- Pas de `ShadowBelowStatusBar` sur cet écran.

## 5. Expériences (`feature/experience/ui`)

Fichiers : `…/feature/experience/ui/ExperienceScreen.kt`, `state/UiConverterExt.kt`, `elements/*`.

- États : `Loading` / `Error` / `Content(List<ExperienceUiState>)`.
- `LazyColumn` (fond `background`, padding haut = barre d'état) de `ExperienceCard` + `ShadowBelowStatusBar`.
- Carte (`ExperiencesCard.kt`) : `Card` fond `background`, élévation 6 dp si pro / 2 dp sinon, marges 10 dp.
  - En-tête (`ExperienceHeader.kt`) : fond **`#ADE350` si expérience pro, `#3D5E05` sinon** ; logo Coil 50 dp teinté de la couleur de contenu (`contentDescription = null`) ; nom en h5 Bold centré. Couleur de contenu : noir pour pro ; `onSurfaceTitle` (noir en clair, blanc en sombre) sinon.
  - Infos (`ExperienceAdditionalInfo.kt`) : « début - fin » (fin nulle → « A ce jour »), durée, employeur optionnel ; body1 Bold `onBackground`.
  - Détails (`ExperienceDetailsItem.kt`) : une ligne body1 par information, HTML interprété.
- Pas d'interaction (pas de lien, pas de dépliage).
- Accessibilité : logo décoratif (`0b4eae7`, auparavant `contentDescription = name`, redondant) ; `1594501` (scanner) a introduit `headerContentColor` pour forcer le noir sur l'en-tête vert clair pro (en sombre le texte était blanc sur `#ADE350`). Previews 200 % partout. **Reste** : voir contraste en-tête non pro en mode clair (§8) ; pas de `heading` sur le nom.

## 6. Compétences (`feature/skills/ui`)

Fichiers : `…/feature/skills/ui/SkillScreen.kt`, `element/SkillCard.kt`, `SkillBar.kt`, `SegmentedProgressIndicator.kt`, `state/ConverterExt.kt`.

- États : `Loading` / `Error` / `Content(List<SkillUiState>)`. `LazyColumn` + `ShadowBelowStatusBar`.
- Modèle : `Skill` sealed (`74582e2`) → `PercentageSkill(targetValue 0…1)` ou `Subskills(Pair<String,String>)`.
- Carte (`SkillCard.kt`) : `Card` fond `background`, élévation 5, marges/padding 10 ; nom en h6 ; puis :
  - `PercentageSkillUiState` → `SkillBar` : barre **segmentée (8 segments, écart 8 dp, hauteur 20 dp, coins 10 dp)**, couleur selon seuil (≥ 0,8 `#49BF66`, ≥ 0,6 `#F2D22E`, sinon `#F25749`), fond = même couleur à 25 % ; texte « NN% » superposé à droite (`3277297` : l'info ne doit pas passer que par la couleur). Animation de remplissage à l'apparition (`animateFloatAsState` + boucle par pas de 10 %).
  - `SubskillsUiState` → deux textes body1 aux extrémités d'une ligne (padding 16).
  - Explication HTML **dépliable** (`SkillText`) masquée par défaut.
  - Bouton centré **40×20 dp**, fond `primaryVariant`, contenant une image flèche bas/haut 20 dp (`ic_skill_arrow_down/up`).
- État déplié : `remember { MutableLiveData(false) }` local à la carte → perdu quand la carte sort de la `LazyColumn` (pas de `rememberSaveable`).
- Accessibilité :
  - Barre : `semantics(mergeDescendants = true)` + `clearAndSetSemantics { contentDescription = "70% pour la compétence Kotlin" }` (`5224b79` ; avant : texte seul « 70% » depuis `3277297`). La `progressSemantics` du Canvas est donc écrasée : lue comme texte, pas comme jauge.
  - Image du bouton : `contentDescription` « En savoir plus sur %s » / « Réduire %s » (`5224b79`, avant « Etendre »/« Réduire »).
  - Bouton : `stateDescription` « Réduit » / « Développé » (`c4d10f8`). TalkBack lit donc libellé + état + « bouton ».
  - Previews 200 % sur carte, barre, page.

## 7. Autres (`feature/other/ui`)

Fichiers : `…/feature/other/ui/OtherScreen.kt`, `elements/OtherSection.kt`, `elements/study/*`, `elements/quote/*`, `HobbyRow.kt`, `HobbyCardView.kt`, `Gratitudes.kt`, `Version.kt`, `Signature.kt`.

- États : `Loading` / `Error` / `Content(List<OtherComponentUiState>)`. `LazyColumn` fond `background` + `ShadowBelowStatusBar`. **Ordre des sections = ordre renvoyé par le serveur.**
- Section (`OtherSection.kt`) : espace 10 dp (20 dp pour les diplômes, `firstElement = true`), titre optionnel body1 Bold `onBackground` avec **`semantics { heading() }`** (`05e9c07`), puis le contenu.

| Composant | Titre (`feature/other/ui/src/main/res/values/strings.xml`) | Rendu |
|---|---|---|
| Studies | « Diplomes » | carrousel `HorizontalPager` (padding 12 dp) de `StudyCard` + indicateur + flèches |
| Quotes | « Mes citations favorites » | carrousel de `QuoteCardDraw` + indicateur + flèches |
| Hobbies | « Temps libre, passions et santés » | `LazyRow` horizontale de cartes 200 dp |
| Gratitudes | « Remerciements » | paragraphes body1 centrés |
| Version | (aucun) | « Version x.y.z », body2 centré |
| Signature | (aucun) | logo dessiné au `Canvas` (ovales), couleur `secondaryVariant` `#284E11`, 72×100 dp, sans sémantique |

- **Diplôme** (`StudyCard.kt`) : `Card` fond `background`, bordure 1 dp `onBackground` (ajoutée en `05e9c07`), élévation 5, hauteur min 150 dp. Logo Coil chargé une fois et affiché deux fois : en fond à droite à 50 % d'opacité et en avant-plan (25 % de largeur, max 120 dp). Texte (nom, diplôme, « début - fin ») en body1, ou body2 si nom > 10 caractères. Chargement : spinner `secondary`. Erreur image : texte seul.
- **Citation** (`QuoteCardDraw.kt`, `QuoteSuccess.kt`, `QuoteCardComponents.kt`) : `Card` fond `quoteBackground` (noir / gris foncé), **hauteur `200.dp * fontScale`** (`48ed784`). Image de l'auteur (1/3) et texte (2/3), alternés gauche/droite selon l'index pair/impair. Texte blanc 24 sp `AutoResizeText` centré, auteur 12 sp aligné à droite, guillemets décoratifs gris 48 dp. Chargement : spinner ; erreur image : texte seul.
- **Hobby** (`HobbyCardView.kt`) : colonne 200 dp de large, hauteur min 250 dp (`48ed784`), image carrée 200 dp, nom body1 Bold, catégorie body1.
- Flèches de carrousel : affichées **en permanence** quand on peut défiler (`829eebc`, pour les handicaps moteurs ; auparavant seulement si TalkBack/exploration tactile actif, cf. `f07461d`) ; `scrollToPage` sans animation.
- Accessibilité :
  - Titres de section en `heading()` (`05e9c07`).
  - Carrousels : `Box` parent `isTraversalGroup = true`, flèche précédente `traversalIndex = -1`, suivante `+1` → ordre de lecture « Précédent : Diplomes », contenu, « Suivant : Diplomes » (`05e9c07`). Libellés `carousel_previous`/`carousel_next` paramétrés par le nom du carrousel.
  - Fusion (`357b860`) : texte de diplôme, carte hobby, bloc texte+auteur de citation en `mergeDescendants`. Auteur relu « Par <auteur> » via `semantics { text = … }`.
  - Images décoratives masquées (logos de diplôme, image hobby, image auteur, guillemets) (`0b4eae7`).
  - Grands textes (`48ed784`) : hauteurs fixes remplacées par des minimums (diplôme, hobby), hauteur de citation proportionnelle au `fontScale`.
  - Previews 200 % sur tous les composants sauf signature et chargement de citation.

## 8. Points de vigilance pour le portage

Constatés dans le code, à trancher dans les tickets parité/prototype/accessibilité :

1. **Contrastes faibles hérités des défauts M2** (calculs WCAG à partir des hex) :
   - Flèches de carrousel : `Button` M2 = icône `onPrimary` sur `primary` → blanc sur `#ADE350` ≈ 1,5:1 en clair, noir sur `#3D5E05` ≈ 2,8:1 en sombre. Le token `carouselButton` existe mais n'est pas utilisé.
   - En-tête d'expérience non pro en mode clair : texte et logo noirs sur `#3D5E05` ≈ 2,8:1 (le correctif `1594501` n'a traité que l'en-tête pro). Blanc donnerait ≈ 7,5:1.
2. **`AutoResizeText`** (citations) réduit la police jusqu'à ce qu'elle tienne : contraire à Dynamic Type. En SwiftUI, préférer une hauteur flexible (`fixedSize(horizontal: false, vertical: true)`) ou `ViewThatFits`, éventuellement `minimumScaleFactor` limité.
3. Placeholder d'image en erreur lu « placeholder » (`core/ui/…/LoadingPicture.kt`), y compris pour les images volontairement décoratives.
4. Cible tactile du bouton déplier : 40×20 dp, sous les 44 pt iOS. Une carte entière tappable ou un `DisclosureGroup` serait plus naturel.
5. Onglets sans libellé visible : iOS affiche normalement un libellé sous l'icône dans `TabView` ; reprendre les libellés Accueil/Expériences/Compétences/Autres.
6. Navigation qui empile les onglets (`navigate` sans `launchSingleTop`/`popUpTo`) : ne pas reproduire.
7. Pas d'état vide, pas de retry sur erreur, pas d'annonce d'accessibilité au chargement/erreur ; aucun `heading` hors écran Autres (titres d'expérience, de compétence, éléments H1–H6 de l'accueil).
8. Liens de l'accueil : simple `clickable`, sans rôle. En SwiftUI, `Link`/`Button` donnent le trait bouton/lien gratuitement.
9. L'état déplié d'une compétence se perd au scroll (`remember`, pas `rememberSaveable`).
10. Indicateur de carrousel à couleurs fixes (identiques en clair et sombre) ; en SwiftUI, `TabView(.page)` fournit indicateur et annonce « page n sur m ».
11. À vérifier côté Coil 3 : `QuoteContent` passe `contentDescription = quote.author` au `SubcomposeAsyncImage` alors que l'image de succès a `null` ; selon l'implémentation, le nom de l'auteur peut être lu deux fois.

## Sources

- Thème : `core/ui/…/core/ui/theme/Color.kt`, `Theme.kt`, `Shape.kt`, `core/ui/…/core/ui/TypographyMapperExt.kt`, `core/model/…/model/TypographyEnum.kt`.
- App : `app/…/MainActivity.kt`, `app/…/ui/MainScreen.kt`, `app/…/ui/nav/BottomBar.kt`, `BottomBarDesign.kt`, `BottomBarItemDesign.kt`, `app/…/navigation/BottomNavGraph.kt`, `app/src/main/res/values/strings.xml`, `app/src/main/res/drawable/ic_tab_*.xml`.
- Partagé : `core/ui/…/core/ui/*.kt`, `core/ui/…/core/ui/carousel/*.kt`, `core/ui/…/core/ui/states/PageState.kt`, `core/ui/src/main/res/values/strings.xml`.
- Écrans : `feature/{welcome,experience,skills,other}/ui/src/main/…` et `feature/*/domain/src/main/…/model/*.kt` ; chaînes `feature/skills/ui/src/main/res/values/strings.xml`, `feature/other/ui/src/main/res/values/strings.xml`.
- Commits accessibilité : `c4d10f8`, `5224b79`, `1594501`, `53b81ca`, `05e9c07`, `48ed784`, `829eebc`, `3277297`, `f07461d`, `357b860`, `0b4eae7` ; refonte du modèle compétence `74582e2`.
- Valeurs par défaut Material 2 (`lightColors`/`darkColors`, `Typography`) : bibliothèque `androidx.compose.material` (non surchargées dans le projet).
