#!/bin/sh
# Vérifie que le calcul de référence n'a pas bougé, que le catalogue est sain, et
# que chaque texte existe dans toutes les langues.
set -e
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT

# Les textes que voit le compilateur, comparés aux catalogues.
mkdir "$OUT/textes"
swiftc -swift-version 5 -wmo -parse-as-library -module-name P -target arm64-apple-ios17.0 \
  -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -emit-localized-strings \
  -emit-localized-strings-path "$OUT/textes" -c -o "$OUT/p.o" Sources/*.swift Shared/*.swift
swiftc -swift-version 5 -wmo -parse-as-library -module-name W -target arm64-apple-ios17.0 \
  -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -emit-localized-strings \
  -emit-localized-strings-path "$OUT/textes" -c -o "$OUT/w.o" Widget/*.swift Shared/*.swift
python3 tests/langues.py "$OUT/textes" Shared/Localizable.xcstrings Sources/InfoPlist.xcstrings Widget/InfoPlist.xcstrings

# Un vrai paquet .app : les textes et la langue de repli s'y lisent comme sur l'iPhone.
APP="$OUT/t.app/Contents"
mkdir -p "$APP/MacOS" "$APP/Resources"
xcrun xcstringstool compile Shared/Localizable.xcstrings -o "$APP/Resources"
plutil -create xml1 "$APP/Info.plist"
plutil -insert CFBundleExecutable -string t "$APP/Info.plist"
plutil -insert CFBundleIdentifier -string lightwise.test "$APP/Info.plist"
plutil -insert CFBundleDevelopmentRegion -string \
  "$(plutil -extract CFBundleDevelopmentRegion raw Sources/Info.plist)" "$APP/Info.plist"
swiftc -Onone tests/main.swift tests/Reference.swift Sources/Setup.swift Sources/Format.swift Sources/Film.swift Sources/Gear.swift Sources/Exposure.swift Sources/Catalog*.swift Sources/GearStore.swift Sources/PhotoEffect.swift Sources/PairLabels.swift Sources/CorrectionReminder.swift Sources/SoftStyle.swift Shared/HeldReading.swift -o "$APP/MacOS/t"

# Les textes attendus sont en français, quelle que soit la langue du Mac.
"$APP/MacOS/t" -AppleLanguages "(fr)"

# Ce qui est enregistré ne dépend pas de la langue. Une langue inconnue donne l'anglais.
"$APP/MacOS/t" -AppleLanguages "(fr)" -enregistre YES > "$OUT/fr.txt"
for paire in fr-CA:fr en-GB:en de-CH:de es-MX:es it:it ja:ja pt-BR:en ko:en; do
  "$APP/MacOS/t" -AppleLanguages "(${paire%:*})" -langue "${paire#*:}"
  "$APP/MacOS/t" -AppleLanguages "(${paire%:*})" -enregistre YES | cmp - "$OUT/fr.txt"
done
