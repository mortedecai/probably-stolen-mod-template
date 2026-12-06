#!/usr/bin/env bash
# Prints the CHANGELOG.md section for one version (used for release notes and Workshop change notes).
#   tools/changelog-section.sh 1.2.0
set -euo pipefail
version="${1:?version}"
root="$(cd "$(dirname "$0")/.." && pwd)"
awk -v v="$version" '
  /^## / { if (found) exit; if (index($0, "[" v "]") || $2 == v) { found = 1; next } }
  found { print }
' "$root/CHANGELOG.md" | tr -d '\r' | sed -e '/./,$!d'
