#!/usr/bin/env bash
set -euo pipefail

README="README.md"
START="<!-- CV_PREVIEW_START -->"
END="<!-- CV_PREVIEW_END -->"

shopt -s nullglob

render_lang() {
  local title="$1"
  local base="$2"
  local pdf="$3"
  local images=("preview/${base}-"*.png)

  echo "## ${title}"
  echo
  if [ ${#images[@]} -eq 0 ]; then
    echo "_No hay imágenes generadas._"
    echo
    return
  fi

  local page=1
  for img in "${images[@]}"; do
    echo "[![${title} (página ${page})](${img})](${pdf})"
    echo
    page=$((page + 1))
  done
}

block="$(
  echo "$START"
  echo "# Currículum"
  echo
  render_lang "Castellano" "cv_cast" "cv_cast.pdf"
  render_lang "Euskera" "cv_eus" "cv_eus.pdf"
  echo "$END"
)"

awk -v start="$START" -v end="$END" -v block="$block" '
  $0 == start { print block; skip = 1; next }
  $0 == end { skip = 0; next }
  !skip { print }
' "$README" > "${README}.tmp"
mv "${README}.tmp" "$README"
