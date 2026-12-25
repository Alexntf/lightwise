#!/bin/sh
# Compile, installe et relance l'app sur l'iPhone. Aucune interaction.
set -e
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
DEVICE=IPHONE
cd "$(dirname "$0")"

# On n'installe jamais une version qui change les résultats du calcul de référence.
tests/run.sh >/dev/null 2>&1 || { echo "Tests en échec : lancez tests/run.sh"; exit 1; }

xcodegen generate >/dev/null
# Release : la version de mise au point est plus lente sur le téléphone.
xcodebuild -project Lightwise.xcodeproj -scheme Lightwise -sdk iphoneos26.5 \
  -configuration Release -allowProvisioningUpdates build 2>&1 \
  | grep -E "error:|BUILD (SUCCEEDED|FAILED)"

APP=$(ls -d ~/Library/Developer/Xcode/DerivedData/Lightwise-*/Build/Products/Release-iphoneos/Lightwise.app | head -1)
xcrun devicectl device install app --device "$DEVICE" "$APP" 2>&1 | grep -E "App installed|error"
xcrun devicectl device process launch --device "$DEVICE" com.alexnataf.lightwise 2>&1 \
  | grep -iE "Launched|error"
