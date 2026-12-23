#!/bin/bash
# Sets Xnip's capture shortcut to Ctrl+Command+A. Xnip's own settings are in a folder that macOS
# protects, and only a person can allow access to it. So this writes to the settings shared by all
# apps, where Xnip looks when its own settings have no shortcut. One recorded in Xnip itself wins.
set -euo pipefail

name=kXnipStartCaptureMASShortcut
# An archived MASShortcut: KeyCode 0 (A), ModifierFlags 0x140000 (Ctrl+Command)
shortcut=62706c6973743030d4010203040506070a582476657273696f6e592461726368697665725424746f7058246f626a6563747312000186a05f100f4e534b657965644172636869766572d1080954726f6f748001a30b0c1355246e756c6cd30d0e0f101112574b6579436f64655624636c6173735d4d6f646966696572466c616773100080021200140000d2141516175a24636c6173736e616d655824636c61737365735b4d415353686f7274637574a218195b4d415353686f7274637574584e534f626a65637408111a24293237494c5153575d646c738183858a8f9aa3afb2be0000000000000101000000000000001a000000000000000000000000000000c7

[ -d /Applications/Xnip.app ] || exit 0
current() { defaults export -g - | plutil -extract "$name" raw -o - - 2>/dev/null | base64 -d 2>/dev/null | xxd -p | tr -d '\n'; }
if [ "$(current)" = "$shortcut" ]; then exit 0; fi

echo "Setting the Xnip shortcut to Ctrl+Command+A"
defaults write -g "$name" -data "$shortcut"
# Xnip reads it when it starts
pkill -x Xnip || true
while pgrep -qx Xnip; do sleep 0.2; done
open -b com.zzd.Xnip
