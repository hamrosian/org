#!/usr/bin/env bash

# Usage: ./combine_pdfs.sh /path/to/files lecture output.pdf

set -euo pipefail

DIR_PATH="$1"
PREFIX="$2"
OUTPUT="$3"

if [[ ! -d "$DIR_PATH" ]]; then
  echo "Error: Directory $DIR_PATH does not exist."
  exit 1
fi

# mapping of words to numbers
word_to_num() {
  case "$1" in
    one) echo 1 ;;
    two) echo 2 ;;
    three) echo 3 ;;
    four) echo 4 ;;
    five) echo 5 ;;
    six) echo 6 ;;
    seven) echo 7 ;;
    eight) echo 8 ;;
    nine) echo 9 ;;
    ten) echo 10 ;;
    eleven) echo 11 ;;
    twelve) echo 12 ;;
    thirteen) echo 13 ;;
    fourteen) echo 14 ;;
    fifteen) echo 15 ;;
    sixteen) echo 16 ;;
    seventeen) echo 17 ;;
    eighteen) echo 18 ;;
    nineteen) echo 19 ;;
    twenty) echo 20 ;;
    *) echo "Error: Unsupported number word '$1'" >&2; exit 1 ;;
  esac
}

# collect files and sort numerically
FILES=$(for f in "$DIR_PATH"/"$PREFIX"-*.pdf; do
  [[ -f "$f" ]] || continue
  base=$(basename "$f" .pdf)
  numword=${base#"$PREFIX"-}
  num=$(word_to_num "$numword")
  echo "$num $f"
done | sort -n | awk '{print $2}')

if [[ -z "$FILES" ]]; then
  echo "Error: No files found matching $DIR_PATH/${PREFIX}-*.pdf"
  exit 1
fi

pdfunite $FILES "$OUTPUT"

echo "Combined PDF written to $OUTPUT"
