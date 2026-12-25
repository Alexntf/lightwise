# Lightwise

Anciens noms : Posemètre, Diaph. Le projet et ses fichiers gardent ce nom.

Une app iPhone qui mesure la lumière et donne les couples diaphragme / vitesse
pour la photo argentique. Elle sert à tout appareil : f/1,4 à f/32, 30 s à
1/8000, et la pose B. Le calcul est validé sur une pellicule du Yashica Mat-124G.

## Ce qu'elle fait

- Elle lit l'exposition que choisit la caméra de l'iPhone et en déduit l'IL.
- Elle convertit l'IL à la sensibilité du film que vous chargez.
- Rappel après 5 min hors de l'app si une correction est encore active.
- Bouton « ISO » : sensibilité et pellicule. La pellicule règle l'ISO et
  corrige les poses de plus de 1 s. L'ISO se change ensuite, pour pousser un film.
- Chrono de pose B, réglé sur le temps corrigé. Il attend 3 s, puis il prévient à
  l'ouverture et à la fermeture. Le temps restant est dans la Dynamic Island.
- Cadre sur l'aperçu : aucun, 35 mm couché ou debout, 120 carré. Il montre la
  forme de la photo, pas ce que voit l'objectif.
- Mode Pro, dans les Réglages, désactivé au départ : on choisit son appareil et
  son objectif, et l'app ne propose que les réglages gravés dessus.
- Mode Conseil : les 3 meilleurs couples, exposition juste d'abord, tenable à
  main levée ensuite. Toucher une proposition l'affiche en grand.
- Mode Ouverture : on fixe un diaphragme gravé, et la vitesse
  suit. Un choix surexposé reste affiché, en rouge, avec une solution proche.
- Mode Vitesse : on fixe une vitesse gravée, et le diaphragme suit la lumière.
  Si l'appareil ne peut pas suivre, un message donne la raison et une solution.
- Elle passe en pose B au-delà de la vitesse la plus lente, et prévient quand il y
  a trop de lumière.
- Le bouton « Figer » bloque la mesure, pour viser puis lire.
- Widget de l'écran verrouillé, à ajouter sous l'heure : il montre le dernier
  réglage figé. Après 15 min, il le signale comme ancien. Après 1 h, il l'efface.
- Un appui sur le widget ouvre l'app et relance une mesure.
- Une correction de −2 à +2 éclaircit (+) ou assombrit (−) la
  photo. Elle revient à 0 au lancement de l'app.
- Chaque ligne montre l'effet sur la photo : flou du fond selon le
  diaphragme, risque de bougé selon la vitesse.
- Un appui sur l'aperçu mesure un point précis au lieu de la moyenne.
- L'app suit la langue de l'iPhone : français, anglais, allemand, espagnol,
  italien ou japonais. Pour une autre langue, elle s'affiche en anglais.

## Installation

1. Installez Xcode depuis l'App Store. Lancez-le une fois, acceptez la licence.
2. Dans le Terminal :
   ```
   cd ~/private/posemetre-124g
   xcodegen generate
   open Posemetre124G.xcodeproj
   ```
   Pas besoin de `sudo xcode-select`. En ligne de commande, exportez
   `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` : la variable prend
   le pas sur `xcode-select` et ne demande pas de mot de passe.
3. Dans Xcode : menu Xcode > Settings > Accounts, ajoutez votre identifiant Apple.
4. Sélectionnez la cible `Posemetre124G`, onglet « Signing & Capabilities »,
   cochez « Automatically manage signing », choisissez votre équipe personnelle.
5. Sur l'iPhone : Réglages > Confidentialité et sécurité > Mode développeur,
   activez-le. L'iPhone redémarre. Sans cela, Xcode refuse d'installer l'app.
6. Branchez l'iPhone en USB, déverrouillez-le, répondez « Se fier ».
7. Choisissez l'iPhone comme destination en haut de la fenêtre, puis Cmd+R.
8. Sur l'iPhone : Réglages > Général > VPN et gestion de l'appareil,
   faites confiance à votre certificat de développeur. Relancez l'app.

Avec un compte Apple gratuit, l'app cesse de se lancer au bout de 7 jours.

## Mettre à jour, ou réinstaller après les 7 jours

Branchez l'iPhone, déverrouillez-le, puis :

```sh
cd ~/private/posemetre-124g && ./deploy.sh
```

Le script compile, installe et relance l'app. Il ne demande rien.
Pas besoin d'ouvrir Xcode.

Si l'identifiant de l'iPhone change, retrouvez-le avec
`xcrun devicectl list devices` et corrigez `DEVICE` dans `deploy.sh`.

### Si la signature redemande le mot de passe

Au premier build, macOS demande l'accès à la clé privée. Cliquez sur
**Toujours autoriser**, pas sur **Autoriser** : le second ne vaut que pour une
fois. Le préfixe `!` de Claude Code et `sudo` ne peuvent pas lire un mot de
passe, car ils n'ont pas de terminal. Utilisez Terminal.app pour cela.

## Calibration

À faire une fois, avant de l'utiliser pour de vrai.

En plein soleil, ombres nettes, visez une scène moyenne. La mesure doit donner
IL 15 à 100 ISO. C'est la règle du f/16 : à 100 ISO, f/16 au 1/125.
Si l'écart existe, ouvrez « Calibrer » et réglez le curseur.

## Limites à connaître

- Le capteur de l'iPhone couvre environ IL −2 à IL 20 à 100 ISO. L'app prévient
  au-delà.

- La mesure est en lumière réfléchie, comme la cellule d'origine. Une scène très
  claire ou très sombre la trompe. Visez un gris moyen, ou votre paume en
  ajoutant 1 IL.
- Les vitesses gravées sont nominales. Le 1/15 réel vaut souvent 1/16, et un
  Copal SV de 50 ans dérive. L'écart reste sous 1/10 de diaphragme en théorie.
- Au-delà de la seconde, le film perd de la sensibilité (effet Schwarzschild).
  L'app corrige pour le film choisi. Elle affiche « estimé » ou « ≈ » quand le
  fabricant ne donne pas de chiffre : films couleur Kodak et CineStill. Faites alors une 2e photo avec le double du temps.

## Les langues

Le français est la langue source : le texte français du code sert de clé. Les
traductions sont dans `Shared/Localizable.xcstrings`. Le nom de l'app et le texte
de la caméra sont dans `Sources/InfoPlist.xcstrings` et `Widget/InfoPlist.xcstrings`.

Pour ajouter un texte :

1. Écrivez le texte français dans le code. `Text("…")` suffit. Pour un `String`,
   utilisez `String(localized: "…")`.
2. Écrivez une phrase entière. Passez les nombres en texte, avec `Format`.
3. Ajoutez une ligne avec les 5 traductions dans `tools/langues.py`, puis lancez-le.
   Il réécrit les catalogues. Une valeur `\(x)` devient `%@` dans la clé.
4. Lancez `tests/run.sh`. Il signale une clé absente, périmée ou mal traduite.

Un texte enregistré, comme l'étiquette d'une vitesse, ne se traduit jamais.

## Les fichiers

| Fichier | Rôle |
|---|---|
| `Sources/Setup.swift` | Vitesses, ouvertures et cadres proposés à tous. Swift pur. |
| `Sources/Exposure.swift` | Calcul des couples. Swift pur. |
| `Sources/Film.swift` | Pellicules, correction des poses longues, choix mémorisé. |
| `Sources/FilmSheet.swift` | Choix de l'ISO et de la pellicule. |
| `Sources/BulbTimer.swift`, `BulbTimerView.swift` | Chrono de pose B. |
| `Sources/PhotoFormatFrame.swift` | Cadre sur l'aperçu et son bouton. |
| `Sources/Gear.swift` | Mode Pro : boîtier, objectif, format. |
| `Sources/Catalog*.swift` | Mode Pro : appareils et objectifs connus, avec leurs sources. `toCheck` marque une valeur sans source. |
| `Sources/CorrectionReminder.swift` | Rappel d'une correction restée active. |
| `Sources/GearStore.swift` | Mode Pro : mémorise les appareils et objectifs. |
| `Sources/GearSheet.swift` | Mode Pro : choix et ajout d'un appareil ou d'un objectif. |
| `tests/run.sh` | Vérifie que les résultats du Yashica n'ont pas changé, et les langues. |
| `tests/langues.py` | Compare les textes du code et ceux des catalogues. |
| `Sources/LightMeter.swift` | Mesure par la caméra, lissage, calibration. |
| `Sources/ContentView.swift` | Écran principal. |
| `Sources/MeterModes.swift` | Couple en grand, bagues des 3 modes et sélecteur. |
| `Sources/SoftStyle.swift` | Style des commandes : pastille, appui, arrondis. |
| `Sources/PairLabels.swift` | Libellés et couleurs d'un couple. |
| `Sources/PhotoEffect.swift` | Repères visuels : flou du fond et risque de bougé. |
| `Sources/NightGuide.swift` | Guide : mesurer une ruelle la nuit. |
| `Sources/CorrectionSheet.swift` | Correction d'exposition. |
| `Sources/CalibrationView.swift` | Réglage de la correction et détail de la mesure. |
| `Sources/CameraPreview.swift` | Aperçu caméra et mesure sur un point. |
| `Sources/HeldReadingController.swift` | Affiche, met à jour et retire la mesure figée hors de l'app. |
| `Shared/` | Données et vues communes à l'app et à l'extension. |
| `Widget/` | Extension : Dynamic Island et écran verrouillé. |
| `tools/langues.py` | Les traductions, une ligne par texte. |
| `tools/icon.py` | Dessine l'icône. |

Le projet Xcode est généré par `xcodegen generate` à partir de `project.yml`.

## Deux pièges rencontrés

`xcodegen` **génère** `Sources/Info.plist` à partir du bloc `info.properties` du
`project.yml`. Il écrase donc un fichier écrit à la main. Toute clé doit vivre
dans le YAML. Sans cela l'app perd `NSCameraUsageDescription`, et iOS la tue dès
qu'elle demande la caméra.

Xcode 26 isole tout sur le MainActor par défaut. `project.yml` met
`SWIFT_DEFAULT_ACTOR_ISOLATION: nonisolated`, et `LightMeter` marque sa session
de capture `nonisolated(unsafe)` : elle est protégée par sa propre file, comme
AVFoundation le demande.

## Vérifications faites

| Quoi | Résultat |
|---|---|
| Build iOS arm64, SDK 26.5 | réussi, 0 erreur, 0 avertissement |
| Clés du plist embarqué | caméra, nom, orientation, iOS 16 mini : présentes |
| Règle du f/16 (IL 15 à 100 ISO) | f/16 au 1/125, écart nul |
| Cohérence des 8 couples | chacun redonne l'IL mesuré |

## App Store

- `tools/fiche.py NOM` écrit la fiche en 6 langues dans `appstore/`, et vérifie les limites d'Apple.
- `tools/icon.py` dessine l'icône choisie : 7 ronds qui se touchent en un point. Les autres pistes restent dans `appstore/`.
- `appstore/site/` contient les pages de confidentialité et d'aide. Remplacez `[NOM]`, `[EMAIL]` et `[DATE]` avant de les publier.
