#!/bin/bash
# Sets Xnip's capture shortcut to Ctrl+Command+A. Xnip keeps its settings in its app group,
# which `defaults` reaches only by path, and reads them when it starts.
set -euo pipefail

prefs="${XNIP_PREFS:-$HOME/Library/Group Containers/ME7L72N3S3.group.com.zzd.Xnip/Library/Preferences/ME7L72N3S3.group.com.zzd.Xnip}"
name=kXnipStartCaptureMASShortcut
# An archived MASShortcut: KeyCode 0 (A), ModifierFlags 0x140000 (Ctrl+Command). To change it, record the
# new one in Xnip and print it with: plutil -extract NAME raw -o - FILE.plist | base64 -d | xxd -p | tr -d '\n'
shortcut=62706c6973743030d4010203040506070a582476657273696f6e592461726368697665725424746f7058246f626a6563747312000186a05f100f4e534b657965644172636869766572d1080954726f6f748001a30b0c1355246e756c6cd30d0e0f101112574b6579436f64655624636c6173735d4d6f646966696572466c616773100080021200140000d2141516175a24636c6173736e616d655824636c61737365735b4d415353686f7274637574a218195b4d415353686f7274637574584e534f626a65637408111a24293237494c5153575d646c738183858a8f9aa3afb2be0000000000000101000000000000001a000000000000000000000000000000c7

[ -d /Applications/Xnip.app ] || exit 0
current() { plutil -extract "$name" raw -o - "$prefs.plist" 2>/dev/null | base64 -d | xxd -p | tr -d '\n'; }
if [ "$(current)" = "$shortcut" ]; then exit 0; fi

echo "Setting the Xnip shortcut to Ctrl+Command+A. Allow access to data from other apps if macOS asks"
# Xnip creates its settings the first time it runs
if [ ! -f "$prefs.plist" ]; then
  open -b com.zzd.Xnip
  for _ in $(seq 30); do
    if [ -f "$prefs.plist" ]; then break; fi
    sleep 1
  done
  sleep 2
fi
if [ ! -f "$prefs.plist" ]; then
  echo "Xnip has no settings yet. Open it once, then run: mac switch"
  exit 0
fi
pkill -x Xnip || true
while pgrep -qx Xnip; do sleep 0.2; done
defaults write "$prefs" "$name" -data "$shortcut" ||
  echo "Could not set it. Allow the terminal in System Settings > Privacy & Security, then run: mac switch"
open -b com.zzd.Xnip
