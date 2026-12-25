# Développement

Installer, modifier et vérifier Lightwise. La présentation est dans le
[README](../README.fr.md).

## Installation

1. Installez Xcode depuis l'App Store. Lancez-le une fois, acceptez la licence.
2. Dans le Terminal :
   ```
   cd lightwise
   xcodegen generate
   open Lightwise.xcodeproj
   ```
   Pas besoin de `sudo xcode-select`. En ligne de commande, exportez
   `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` : la variable prend
   le pas sur `xcode-select` et ne demande pas de mot de passe.
3. Dans Xcode : menu Xcode > Settings > Accounts, ajoutez votre identifiant Apple.
4. Sélectionnez la cible `Lightwise`, onglet « Signing & Capabilities »,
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
cd lightwise && ./deploy.sh
```

Le script compile, installe et relance l'app. Il ne demande rien.
Pas besoin d'ouvrir Xcode.

Avant la première fois, créez le fichier `local.env` à côté de `deploy.sh`. Git ne
le suit pas. `xcrun devicectl list devices` donne l'identifiant de l'iPhone.

```sh
DEVICE=identifiant-de-votre-iphone
TEAM=identifiant-de-votre-equipe-apple
```

Si vous n'êtes pas l'auteur, remplacez aussi `com.alexnataf.lightwise` par votre
identifiant : dans `project.yml`, `deploy.sh` et `Shared/HeldReading.swift`.

### Si la signature redemande le mot de passe

Au premier build, macOS demande l'accès à la clé privée. Cliquez sur
**Toujours autoriser**, pas sur **Autoriser** : le second ne vaut que pour une
fois.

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
| `tests/run.sh` | Vérifie que le calcul de référence n'a pas changé, et les langues. |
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
| `Sources/HeldReadingController.swift` | Garde la mesure figée pour le widget et le prochain lancement. |
| `Shared/` | Données et vues communes à l'app et à l'extension. |
| `Widget/` | Extension : widget de l'écran verrouillé et chrono de pose B. |
| `tools/langues.py` | Les traductions, une ligne par texte. |
| `tools/icon.py` | Dessine l'icône. |
| `tools/presentation.py` | Dessine les images du README et du dépôt. |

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
| Clés du plist embarqué | caméra, nom, orientation, iOS 17 mini : présentes |
| Règle du f/16 (IL 15 à 100 ISO) | f/16 au 1/125, écart nul |
| Cohérence des 8 couples | chacun redonne l'IL mesuré |

## App Store

- `tools/fiche.py NOM` écrit la fiche en 6 langues dans `appstore/`, et vérifie les limites d'Apple.
- `tools/icon.py` dessine l'icône choisie : 6 formes pleines, comme du papier découpé. Les autres pistes restent dans `appstore/`.
- `appstore/site/` contient les pages de confidentialité et d'aide. Remplacez `[NOM]`, `[EMAIL]` et `[DATE]` avant de les publier.
