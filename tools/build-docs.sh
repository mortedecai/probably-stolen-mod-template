#!/usr/bin/env bash
# Builds every docs/<section>/ folder from AsciiDoc to HTML.
#
#   tools/build-docs.sh [out-dir] [dist-dir]      (defaults: _site and _dist)
#
# For each docs/<section>/:
#   - every top-level *.adoc (except _partials.adoc) becomes <section>/<name>.html
#   - images/ is copied (web image types only); tools/ and anything else is not published
#   - index.html is index.adoc, else <section>.adoc, else the only/first .adoc
#   - every page is also a PDF: <section>/<name>.pdf, and _dist/docs-<section>[-<name>]-<version>.pdf
#     (the start page drops the -<name>)
#   - _dist/docs-<section>-<version>.zip holds that section (HTML, images, PDFs), for your website
# Then _site/index.html lists the sections, and _dist/docs-site-<version>.zip holds the whole site.
#
# Needs Asciidoctor and Asciidoctor PDF (gem install asciidoctor asciidoctor-pdf).
# Set DOCS_PDF=false to skip the PDFs. Version comes from the mod's manifest.xml.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/_site}"
dist="${2:-$root/_dist}"
docs="$root/docs"

command -v asciidoctor >/dev/null || { echo "asciidoctor not found: gem install asciidoctor" >&2; exit 1; }
pdf="${DOCS_PDF:-true}"
if [[ "$pdf" == "true" ]] && ! command -v asciidoctor-pdf >/dev/null; then
  echo "asciidoctor-pdf not found: gem install asciidoctor-pdf (or set DOCS_PDF=false)" >&2; exit 1
fi

manifest="$(find "$root/src" -mindepth 2 -maxdepth 2 -name manifest.xml 2>/dev/null | head -n1 || true)"
tag() { sed -n "s:.*<$1>\(.*\)</$1>.*:\1:p" "$manifest" | head -n1 | tr -d '\r'; }
if [[ -n "$manifest" ]]; then
  mod_name="$(tag Name)"
  mod_version="$(tag ModVersion)"
else
  # Not bootstrapped yet (the template itself).
  mod_name="Probably Stolen mod template"
  mod_version="dev"
fi

rm -rf "$out" "$dist"
mkdir -p "$out" "$dist"

html_escape() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
links=""

for dir in "$docs"/*/; do
  section="$(basename "$dir")"
  shopt -s nullglob
  pages=()
  for f in "$dir"*.adoc; do
    [[ "$(basename "$f")" == _* ]] || pages+=("$f")
  done
  shopt -u nullglob
  [[ ${#pages[@]} -gt 0 ]] || { echo "skip docs/$section (no .adoc)"; continue; }

  dest="$out/$section"
  mkdir -p "$dest"
  asciidoctor --failure-level WARN -a "revnumber=$mod_version" -a "mod-name=$mod_name" \
    -a linkcss! -a sectanchors -a toc=left -D "$dest" "${pages[@]}"

  if [[ -d "$dir/images" ]]; then
    (cd "$dir" && find images -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
       -o -iname '*.gif' -o -iname '*.svg' -o -iname '*.webp' \) -print0 \
       | while IFS= read -r -d '' img; do mkdir -p "$dest/$(dirname "$img")"; cp "$img" "$dest/$img"; done)
  fi

  main="${pages[0]}"
  [[ -f "$dir/$section.adoc" ]] && main="$dir/$section.adoc"
  [[ -f "$dir/index.adoc" ]] && main="$dir/index.adoc"
  main_name="$(basename "${main%.adoc}")"
  if [[ ! -f "$dest/index.html" ]]; then
    cp "$dest/$(basename "${main%.adoc}").html" "$dest/index.html"
  fi

  if [[ "$pdf" == "true" ]]; then
    for page in "${pages[@]}"; do
      name="$(basename "${page%.adoc}")"
      asciidoctor-pdf --failure-level WARN -a "revnumber=$mod_version" -a "mod-name=$mod_name" \
        -D "$dest" "$page"
      suffix="-$name"
      [[ "$name" == "$main_name" ]] && suffix=""
      cp "$dest/$name.pdf" "$dist/docs-$section$suffix-$mod_version.pdf"
    done
  fi

  title="$(sed -n 's/^= \(.*\)/\1/p' "${pages[0]}" | head -n1)"
  [[ -f "$dir/index.adoc" ]] && title="$(sed -n 's/^= \(.*\)/\1/p' "$dir/index.adoc" | head -n1)"
  title="${title//\{mod-name\}/$mod_name}"
  links+="      <li><a href=\"$section/\">$(printf '%s' "${title:-$section}" | html_escape)</a></li>"$'\n'

  (cd "$out" && zip -qr "$dist/docs-$section-$mod_version.zip" "$section")
  echo "built docs/$section -> $section/"
done

name_html="$(printf '%s' "$mod_name" | html_escape)"
cat > "$out/index.html" <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>$name_html: documentation</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 40rem; margin: 3rem auto; padding: 0 1rem; color: #222; }
    a { color: #b0207a; } li { margin: .4rem 0; } .v { color: #777; }
  </style>
</head>
<body>
  <h1>$name_html</h1>
  <p class="v">Version $mod_version</p>
  <ul>
$links  </ul>
</body>
</html>
HTML
touch "$out/.nojekyll"
(cd "$out" && zip -qr "$dist/docs-site-$mod_version.zip" .)
echo "site: $out   zips: $dist"
