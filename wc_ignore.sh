#!/usr/bin/bash
set -euo pipefail

ROOT="${1:-.}"

# Directories to ignore
IGNORE_DIRS=(
	".git"
	"node_modules"
	"__pycache__"
	"build"
)

# files to ignore (glob patterns)
IGNORE_FILES=(
	"*.pyc"
	"*.log"
	"*.tmp"
)

# Build fine command safely as an array
find_cmd=(find "$ROOT")

# Add directory prunes: \( -name dir1 -o -name dir2 ... \) - prune -o
if ((${#IGNORE_DIRS[@]})); then
	find_cmd+=("(")
	for i in "${!IGNORE_DIRS[@]}"; do
		find_cmd+=(-name "${IGNORE_DIRS[$i]}")
		(( i < ${#IGNORE_DIRS[@]} - 1 )) && find_cmd+=(-o)
	done
	find_cmd+=(")" -prune -o)
fi

# File selection + file excludes
find_cmd+=(-type f)
for pat in "${IGNORE_FILES[@]}"; do
	find_cmd+=(! -name "$pat")
done

# Output files null-delimited for safety
find_cmd+=(-print0)

# CSV header
echo "bytes,chars,lines,words,max_line_length,filename"

# Run wc -> CSV
"${find_cmd[@]}" \
	| wc -c -m -l -w -L --files0-from=- \
	| awk '
NR > 1 {
		# wc columns: c m l w L filename
		printf "%s, %s, %s, %s, %s, \"%s\"\n", $1, $2, $3, $4, $5, $6
	}
'
