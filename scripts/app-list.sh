# shellcheck shell=bash disable=SC2034
# Reads optional-apps.txt and this Mac's answers. Sourced by choose-apps.sh and get-apps.sh;
# apps.nix reads the same two files. Must work with the bash 3.2 that comes with macOS.
list="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/optional-apps.txt"
choices="$HOME/.config/jc-mac-config/apps"

# Prints the saved answer to $1, or nothing
saved() {
  if [ -f "$choices" ]; then sed -n "s/^$1=//p" "$choices"; fi
}

trim() {
  local s="$1"
  s="${s#"${s%%[! ]*}"}"
  printf '%s' "${s%"${s##*[! ]}"}"
}

# Fills one array per column. ticks holds the saved answer, or else the default for purpose $1
read_apps() {
  local group='' line id personal work other name about source app tick
  ids=() groups=() ticks=() names=() abouts=() sources=() apps=()
  while IFS= read -r line; do
    case "$line" in
      '' | '#'*) continue ;;
      '['*']')
        group="${line#[}" group="${group%]}"
        continue
        ;;
    esac
    IFS='|' read -r id personal work other name about source app <<<"$line"
    id=$(trim "$id")
    tick=$(saved "$id")
    if [ -z "$tick" ]; then
      case "$1" in
        personal) tick=$(trim "$personal") ;;
        work) tick=$(trim "$work") ;;
        *) tick=$(trim "$other") ;;
      esac
    fi
    ids+=("$id") groups+=("$group") ticks+=("$tick") names+=("$(trim "$name")")
    abouts+=("$(trim "$about")") sources+=("$(trim "$source")") apps+=("$(trim "$app")")
  done <"$list"
}
