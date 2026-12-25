<p align="center"><img src="docs/images/icon.png" width="128" alt="Icône de Lightwise"></p>
<h1 align="center">Lightwise</h1>
<p align="center">Un posemètre pour la photo argentique, sur iPhone.<br><b>Choisissez votre photo, pas des chiffres.</b></p>
<p align="center"><a href="README.md">English</a> · Français</p>

<p align="center"><img src="docs/images/screens-fr.png" width="720" alt="Les 3 modes : Conseil, Ouverture et Vitesse"></p>
<p align="center"><sub>Captures du simulateur iOS. Sur un iPhone, la zone noire montre la caméra.</sub></p>

## Ce qu'elle fait

Visez la scène avec votre iPhone. Lightwise propose 3 réglages, du fond flou au tout
net. Prenez celui qui donne la photo que vous voulez. Réglez ensuite le diaphragme et
la vitesse sur votre appareil argentique.

C'est un posemètre. Il ne prend pas de photo.

- **Des mots simples.** Chaque réglage montre son effet : fond flou ou net, mouvement figé ou non, main levée ou trépied.
- **3 modes.** Conseil donne les réglages. Avec Ouverture ou Vitesse, vous fixez une valeur et l'app trouve l'autre.
- **31 pellicules.** Kodak, CineStill et Ilford. L'app corrige les poses de plus de 1 seconde.
- **Chrono de pose B.** Il part du temps corrigé et vous prévient quand ouvrir et fermer.
- **Guide de nuit.** Il montre comment mesurer une ruelle éclairée par un lampadaire, avec ou sans neige.
- **Widget de l'écran verrouillé.** Il garde le dernier réglage figé. Un appui relance une mesure.
- **Mode Pro.** Choisissez votre boîtier et votre objectif. L'app ne propose alors que leurs réglages.
- **6 langues.** Français, anglais, allemand, espagnol, italien et japonais.

## Vie privée

Pas de compte et pas de publicité. L'app n'enregistre et n'envoie aucune image. Elle
ne collecte aucune donnée.

## Est-ce précis ?

L'auteur a exposé une pellicule entière avec ce posemètre, et les photos sont
réussies. Les tests comparent à chaque fois le calcul avec cette version.

Lightwise mesure la lumière réfléchie avec la caméra de l'iPhone. Comparez-la une
fois avec un posemètre fiable, et ajustez-la dans les Réglages si besoin.

## L'installer

Lightwise n'est pas encore sur l'App Store. Il faut un Mac, Xcode, un iPhone sous
iOS 17 ou plus, et [XcodeGen](https://github.com/yonaskolb/XcodeGen).

1. Clonez ce dépôt.
2. Dans `project.yml` et `Shared/HeldReading.swift`, remplacez `com.alexnataf.lightwise` par votre identifiant.
3. Lancez `xcodegen generate`, puis ouvrez `Lightwise.xcodeproj`.
4. Choisissez votre équipe dans « Signing & Capabilities », pour les 2 cibles.
5. Branchez l'iPhone et lancez l'app.

Avec un compte Apple gratuit, l'app s'arrête au bout de 7 jours. Il faut alors la
réinstaller.

Le reste est dans les [notes de développement](docs/developpement.md).

## Fait avec

SwiftUI, AVFoundation et WidgetKit, sans bibliothèque externe. Le code a été écrit
avec [Claude Code](https://claude.com/claude-code).

Les noms de films et d'appareils appartiennent à leurs propriétaires. Cette app n'est
liée à aucun d'eux.
