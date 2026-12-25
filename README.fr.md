<h1 align="center"><img src="docs/images/banniere-fr.png" alt="Lightwise. Un posemètre pour la photo argentique, sur iPhone. Choisissez votre photo, pas des chiffres."></h1>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-ee764e?style=flat-square" alt="iOS 17+">
  <img src="https://img.shields.io/badge/SwiftUI-c45068?style=flat-square" alt="SwiftUI">
  <img src="https://img.shields.io/badge/6_langues-7a3e7a?style=flat-square" alt="6 langues">
  <img src="https://img.shields.io/badge/données_collectées-aucune-3a3068?style=flat-square" alt="Aucune donnée collectée">
</p>

<p align="center"><a href="README.md">English</a> · <b>Français</b></p>

## Une scène, 2 photos

<p align="center"><img src="docs/images/deux-fr.png" alt="Les mêmes piments à f/1,8 avec un fond flou, et à f/16 où presque tout est net"></p>

Le diaphragme change ce qui est net, donc toute la photo. La plupart des posemètres
affichent des chiffres. Lightwise montre ce que chaque réglage change sur la photo.

1. **Visez** la scène avec votre iPhone.
2. **Choisissez** la photo que vous voulez, du fond flou au tout net.
3. **Réglez** le diaphragme et la vitesse sur votre appareil argentique.

C'est un posemètre. Il ne prend pas de photo.

## Ce qu'il y a dedans

| | |
|---|---|
| 💬 **Des mots simples** | Fond flou ou net, mouvement figé ou non, main levée ou trépied. |
| 🎚️ **3 modes** | Conseil donne les réglages. Avec Ouverture ou Vitesse, vous fixez une valeur et l'app trouve l'autre. |
| 🎞️ **31 pellicules** | Kodak, CineStill et Ilford. L'app corrige les poses de plus de 1 seconde. |
| ⏱️ **Chrono de pose B** | Il part du temps corrigé et vous prévient quand ouvrir et fermer. |
| 🏮 **Guide de nuit** | Comment mesurer une ruelle éclairée par un lampadaire, avec ou sans neige. |
| 🔒 **Widget de l'écran verrouillé** | Il garde le dernier réglage figé. Un appui relance une mesure. |
| 📷 **Mode Pro** | Choisissez votre boîtier et votre objectif. L'app ne propose alors que leurs réglages. |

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

Les écrans viennent du simulateur iOS. De vraies photos sont ajoutées dans le viseur. Voir les [crédits photo](docs/photos/CREDITS.md).
