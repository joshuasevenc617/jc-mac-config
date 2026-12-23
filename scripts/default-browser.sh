#!/bin/bash
# Makes the browser chosen in the menu the default one. macOS shows a window to confirm it, which a
# script cannot skip, so this runs only after the menu and not at every `mac switch`.
set -euo pipefail

case "$(sed -n 's/^browser=//p' "$HOME/.config/jc-mac-config/apps")" in
  chrome) name='Google Chrome' id=com.google.chrome ;;
  firefox) name=Firefox id=org.mozilla.firefox ;;
  *) exit 0 ;;
esac
if [ ! -d "/Applications/$name.app" ]; then exit 0; fi

# macOS may not have noticed an app that was installed a moment ago
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister \
  -f "/Applications/$name.app"

result=$(osascript -l JavaScript - "$id" <<'JS'
ObjC.import("AppKit");
function run([id]) {
  const workspace = $.NSWorkspace.sharedWorkspace;
  const current = workspace.URLForApplicationToOpenURL($.NSURL.URLWithString("https://example.com"));
  if (!current.isNil() && $.NSBundle.bundleWithURL(current).bundleIdentifier.js.toLowerCase() === id) return "same";
  ObjC.bindFunction("LSSetDefaultHandlerForURLScheme", ["int", ["id", "id"]]);
  return String($.LSSetDefaultHandlerForURLScheme($("http"), $(id)));
}
JS
)
case "$result" in
  same) ;;
  0) echo "Making $name the default browser. macOS asks you to confirm it: choose \"Use\"" ;;
  *) echo "Could not make $name the default browser. Set it in System Settings > Desktop & Dock" ;;
esac
