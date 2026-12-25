<h1 align="center"><img src="docs/images/banniere-en.png" alt="Lightwise. A light meter for film cameras, on iPhone. Choose your photo, not the numbers."></h1>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-17%2B-ee764e?style=flat-square" alt="iOS 17+">
  <img src="https://img.shields.io/badge/SwiftUI-c45068?style=flat-square" alt="SwiftUI">
  <img src="https://img.shields.io/badge/6_languages-7a3e7a?style=flat-square" alt="6 languages">
  <img src="https://img.shields.io/badge/data_collected-none-3a3068?style=flat-square" alt="No data collected">
</p>

<p align="center"><b>English</b> · <a href="README.fr.md">Français</a></p>

## One scene, 2 photos

<p align="center"><img src="docs/images/deux-en.png" alt="The same peppers at f/1.8 with a blurry backdrop, and at f/16 with most of them sharp"></p>

The aperture changes what is sharp, and so the whole photo. Most meters show you numbers.
Lightwise shows you what each setting does to the photo.

1. **Aim** your iPhone at the scene.
2. **Choose** the photo that you want, from a blurry backdrop to all sharp.
3. **Set** the aperture and the shutter speed on your film camera.

It is a light meter. It does not take photos.

## What is inside

| | |
|---|---|
| 💬 **Plain words** | Soft or sharp backdrop, frozen motion or not, handheld or tripod. |
| 🎚️ **3 modes** | Advice gives the settings. With Aperture or Shutter, you fix one value and the app finds the other. |
| 🎞️ **31 films** | Kodak, CineStill and Ilford. The app corrects exposures longer than 1 second. |
| ⏱️ **Bulb timer** | It starts from the corrected time and tells you when to open and close the shutter. |
| 🏮 **Night guide** | How to meter an alley that a street lamp lights, with or without snow. |
| 🔒 **Lock Screen widget** | It keeps your last held setting. One tap starts a new reading. |
| 📷 **Pro mode** | Choose your camera and lens. The app then offers only the settings that they have. |

## Privacy

No account and no ads. The app does not save or send images. It collects no data.

## Is it accurate?

The author exposed a full roll of film with this meter, and the photos came out
well. The tests compare the calculation with that version each time.

Lightwise measures reflected light with the iPhone camera. Compare it one time with
a meter that you trust, and adjust it in Settings if necessary.

## Install it

Lightwise is not on the App Store yet. You need a Mac, Xcode, an iPhone with
iOS 17 or later, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

1. Clone this repository.
2. In `project.yml` and `Shared/HeldReading.swift`, replace `com.alexnataf.lightwise` with your own identifier.
3. Run `xcodegen generate`, then open `Lightwise.xcodeproj`.
4. Choose your team in "Signing & Capabilities" for the 2 targets.
5. Connect your iPhone and press Run.

With a free Apple account, the app stops after 7 days. Install it again to continue.

The [developer notes](docs/developpement.md) are in French. The code comments are also in French.

## Made with

SwiftUI, AVFoundation and WidgetKit, with no external library. The code was written
with [Claude Code](https://claude.com/claude-code).

Film and camera names belong to their owners. This app is not affiliated with them.

The app screens come from the iOS simulator. We added real photos in the camera area. See the [photo credits](docs/photos/CREDITS.md).
