#!/bin/bash
set -e
cd "$(dirname "$0")"

./make_app.sh

APP="USBSound.app"
DMG="USBSound.dmg"
STAGE="dmg-stage"

rm -rf "$STAGE" "$DMG"
mkdir "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"

hdiutil create \
  -volname "USB Sound" \
  -srcfolder "$STAGE" \
  -ov -format UDZO \
  "$DMG"

rm -rf "$STAGE"
echo "Built: $(pwd)/$DMG"
