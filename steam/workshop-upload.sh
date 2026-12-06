#!/usr/bin/env bash
# Uploads the packaged mod to the Steam Workshop with steamcmd (no in-game upload exists).
#
#   steam/workshop-upload.sh [package-dir]       default: artifacts/package
#
# Before: dotnet build -c Release -p:PackageMod=true -p:InstallMod=false
#         (or download and unzip <id>-<version>-workshop.zip from a GitHub release into
#          artifacts/package/workshop/)
#
# Environment:
#   STEAM_USERNAME   your Steam login (required). steamcmd asks for the password and Steam Guard code.
#   STEAMCMD         path to steamcmd / steamcmd.exe (default: steamcmd on PATH)
#   WORKSHOP_VISIBILITY  first upload only: 0 public, 1 friends, 2 private (default), 3 unlisted
#
# The first upload creates the item (private, so you can check the page first) and saves its ID
# in steam/workshop-id.txt: commit that file. Later uploads update that item and only send the
# content, preview and change note, so edits you make on the Workshop page are kept.
# On Windows run it from Git Bash.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
pkg="$(cd "${1:-$root/artifacts/package}" && pwd)"
content="$pkg/workshop/content"
id_file="$root/steam/workshop-id.txt"
appid=4348910   # Probably Stolen

: "${STEAM_USERNAME:?Set STEAM_USERNAME to your Steam login}"
steamcmd="${STEAMCMD:-steamcmd}"
command -v "$steamcmd" >/dev/null || { echo "steamcmd not found: set STEAMCMD" >&2; exit 1; }
[[ -f "$content/manifest.xml" ]] || { echo "No packaged mod in $content: run the Package build first." >&2; exit 1; }

tag() { sed -n "s:.*<$1>\(.*\)</$1>.*:\1:p" "$content/manifest.xml" | head -n1 | tr -d '\r'; }
version="$(tag ModVersion)"
id="$(tr -d ' \r\n' < "$id_file" 2>/dev/null || echo 0)"; id="${id:-0}"

# Paths steamcmd understands: C:/x/y on Windows (Git Bash), plain paths elsewhere.
native() { if command -v cygpath >/dev/null; then cygpath -m "$1"; else printf '%s' "$1"; fi; }
vdf_str() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }

note="$("$root/tools/changelog-section.sh" "$version" || true)"
note="Version $version"$'\n'"${note}"

vdf="$pkg/workshop/workshop_item.vdf"
{
  echo '"workshopitem"'
  echo '{'
  echo "  \"appid\" \"$appid\""
  echo "  \"publishedfileid\" \"$id\""
  echo "  \"contentfolder\" \"$(vdf_str "$(native "$content")")\""
  [[ -f "$content/preview.png" ]] && echo "  \"previewfile\" \"$(vdf_str "$(native "$content/preview.png")")\""
  if [[ "$id" == "0" ]]; then
    echo "  \"visibility\" \"${WORKSHOP_VISIBILITY:-2}\""
    echo "  \"title\" \"$(vdf_str "$(tag Name)")\""
    echo "  \"description\" \"$(vdf_str "$(tag Description)")\""
  fi
  echo "  \"changenote\" \"$(vdf_str "$note")\""
  echo '}'
} > "$vdf"

echo "Uploading $(tag Name) $version (Workshop item $id) ..."
"$steamcmd" +login "$STEAM_USERNAME" +workshop_build_item "$(native "$vdf")" +quit

# steamcmd writes the new item's ID back into the .vdf after creating it.
new_id="$(sed -n 's/.*"publishedfileid"[[:space:]]*"\([0-9]*\)".*/\1/p' "$vdf" | head -n1)"
if [[ "$id" == "0" && -n "$new_id" && "$new_id" != "0" ]]; then
  echo "$new_id" > "$id_file"
  echo "Created Workshop item $new_id (saved to steam/workshop-id.txt: commit it)."
  echo "Page: https://steamcommunity.com/sharedfiles/filedetails/?id=$new_id"
elif [[ "$id" == "0" ]]; then
  echo "Could not read the new item ID: copy it from steamcmd's output into steam/workshop-id.txt." >&2
fi
