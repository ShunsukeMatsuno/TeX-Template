#!/bin/sh
set -eu

# Resolve repository root so the script works from any working directory
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if ! command -v kpsewhich >/dev/null 2>&1; then
  echo "Error: kpsewhich not found. Is TeX Live installed and on PATH?" >&2
  exit 1
fi

# Default to TEXMFLOCAL; optionally pass a target dir (e.g. TEXMFHOME) as $1
TEXMFLOCAL=$(kpsewhich -var-value=TEXMFLOCAL | tr -d '\r' | sed 's:/*$::')
TARGET_DIR=${1-$TEXMFLOCAL}
TARGET_DIR=$(printf '%s' "$TARGET_DIR" | sed 's:/*$::')

if [ -z "$TARGET_DIR" ]; then
  echo "Error: could not determine target TeX directory." >&2
  exit 1
fi

path_sty="$TARGET_DIR/tex/latex/local"
path_bst="$TARGET_DIR/bibtex/bst/local"
path_img="$path_sty/images"

mkdir -p "$path_sty" "$path_bst" "$path_img"

cp "$SCRIPT_DIR"/paper/*.sty "$path_sty/"
cp "$SCRIPT_DIR"/referee/*.sty "$path_sty/"
cp "$SCRIPT_DIR"/slide/*.sty "$path_sty/"
cp "$SCRIPT_DIR"/biblatex/biblatex-aer.tex "$path_sty/"
cp "$SCRIPT_DIR"/paper/*.bst "$path_bst/"
cp "$SCRIPT_DIR"/images/*.png "$path_img/"

# Refresh TeX's filename database for TEXMFLOCAL (or any tree using ls-R)
if [ "$TARGET_DIR" = "$TEXMFLOCAL" ] || [ -f "$TARGET_DIR/ls-R" ]; then
  texhash "$TARGET_DIR"
fi

echo "Installation complete. Copied files to $TARGET_DIR"
