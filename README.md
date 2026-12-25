<p align="center"><img src="docs/images/icon.png" width="128" alt="Lightwise icon"></p>
<h1 align="center">Lightwise</h1>
<p align="center">A light meter for film cameras, on iPhone.<br><b>Choose your photo, not the numbers.</b></p>
<p align="center">English · <a href="README.fr.md">Français</a></p>

<p align="center"><img src="docs/images/screens-en.png" width="720" alt="The 3 modes: Advice, Aperture and Shutter"></p>
<p align="center"><sub>Screens from the iOS simulator. On an iPhone, the black area shows the camera.</sub></p>

## What it does

Aim your iPhone at the scene. Lightwise offers 3 settings, from a blurry backdrop
to all sharp. Take the one that makes the photo you want. Then set the aperture and
the shutter speed on your film camera.

It is a light meter. It does not take photos.

- **Plain words.** Each setting shows its effect: soft or sharp backdrop, frozen motion or not, handheld or tripod.
- **3 modes.** Advice gives the settings. Aperture or Shutter lets you fix one value, and the app finds the other.
- **31 films.** Kodak, CineStill and Ilford. The app corrects exposures longer than 1 second.
- **Bulb timer.** It starts from the corrected time and tells you when to open and close the shutter.
- **Night guide.** It shows how to meter an alley that a street lamp lights, with or without snow.
- **Lock Screen widget.** It keeps your last held setting. One tap starts a new reading.
- **Pro mode.** Choose your camera and lens. The app then offers only the settings that they have.
- **6 languages.** English, French, German, Spanish, Italian and Japanese.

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
