#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo_root"

archive="dist/iponz-linker.zip"
mkdir -p "$(dirname "$archive")"

# Package the current working tree, including non-ignored untracked files.
# Leave out dot paths, the GitHub Pages site, and this packaging script.
files=()
while IFS= read -r -d '' path; do
  case "$path" in
    .*|*/.*|docs/*|package-extension.sh) continue ;;
  esac
  [[ -f "$path" || -L "$path" ]] || continue
  files+=("$path")
done < <(git ls-files -z --cached --others --exclude-standard)

if ((${#files[@]} == 0)); then
  echo "No files found to package." >&2
  exit 1
fi

rm -f "$archive"
zip -q -X "$archive" "${files[@]}"
printf 'Created %s\n' "$archive"
