#!/usr/bin/env bash
# Turns a fresh copy of the template into your mod. Run once, from any folder:
#
#   tools/init-mod.sh <ProjectName> <mod_id> "<Display Name>" ["<Author>"] ["<Description>"]
#   tools/init-mod.sh SynthNoodles synth_noodles "Synth Noodles" Mortedecai "Noodles, but synthetic."
#
# ProjectName: C# project, namespace, DLL and Mods/ folder name (letters and digits, starts with a letter).
# mod_id:      permanent mod key: lower case letters, digits, _ - . (max 64). Never change it after release.
# Also runnable from GitHub: Actions > "Initialize mod from template" > Run workflow.
set -euo pipefail

if [[ $# -lt 3 ]]; then sed -n '2,10p' "$0"; exit 2; fi
name="$1"; id="$2"; display="$3"; author="${4:-}"; description="${5:-}"

[[ "$name" =~ ^[A-Za-z][A-Za-z0-9]*$ ]] || { echo "ProjectName must be letters and digits, starting with a letter: $name" >&2; exit 1; }
[[ "$id" =~ ^[a-z0-9_.-]{1,64}$ ]] || { echo "mod_id must be lower case letters, digits, _ - . (max 64): $id" >&2; exit 1; }
[[ "$display" != *'<'* && "$display" != *'&'* && "$author$description" != *'<'* && "$author$description" != *'&'* ]] \
  || { echo "Please avoid < and & in names and descriptions (they go into XML)." >&2; exit 1; }

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
[[ -d src/ProbablyStolenMod ]] || { echo "Already initialized (src/ProbablyStolenMod is gone)." >&2; exit 1; }

# sed -i differs between GNU (Linux, Git Bash) and BSD (macOS): write to a temp file instead.
esc() { printf '%s' "$1" | sed -e 's/[\/&|]/\\&/g'; }
replace_in() {
  local f="$1"; shift
  sed "$@" "$f" > "$f.tmp" && cat "$f.tmp" > "$f" && rm "$f.tmp"
}

mv_path() { if git -C "$root" rev-parse >/dev/null 2>&1; then git mv "$1" "$2"; else mv "$1" "$2"; fi; }
mv_path src/ProbablyStolenMod/ProbablyStolenMod.csproj "src/ProbablyStolenMod/$name.csproj"
mv_path src/ProbablyStolenMod "src/$name"
mv_path tests/ProbablyStolenMod.Tests/ProbablyStolenMod.Tests.csproj "tests/ProbablyStolenMod.Tests/$name.Tests.csproj"
mv_path tests/ProbablyStolenMod.Tests "tests/$name.Tests"
mv_path ProbablyStolenMod.sln "$name.sln"

# Text replacements everywhere except .git, workflows (GitHub refuses workflow edits from Actions;
# they find projects by pattern anyway) and this script.
files=$(git ls-files 2>/dev/null || find . -type f -not -path './.git/*')
for f in $files; do
  case "$f" in .github/workflows/*|tools/init-mod.sh|*.png|*.jpg) continue;; esac
  [[ -f "$f" ]] || continue
  grep -qE 'ProbablyStolenMod|probably_stolen_mod|Probably Stolen Mod' "$f" || continue
  replace_in "$f" -e "s|ProbablyStolenMod|$(esc "$name")|g" \
                  -e "s|probably_stolen_mod|$(esc "$id")|g" \
                  -e "s|Probably Stolen Mod|$(esc "$display")|g"
done

manifest="src/$name/manifest.xml"
[[ -n "$author" ]] && replace_in "$manifest" -e "s|<Author>.*</Author>|<Author>$(esc "$author")</Author>|"
[[ -n "$description" ]] && replace_in "$manifest" -e "s|<Description>.*</Description>|<Description>$(esc "$description")</Description>|"

echo "Initialized $display ($id) as $name."
echo "Next: copy Local.props.example to Local.props and set GameDir, then: dotnet build"
