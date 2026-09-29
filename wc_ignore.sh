#!/usr/bin/bash
set -euo pipefail

ROOT="${1:-.}"
if [[ ! -d "$ROOT" ]]; then
	printf 'Not a directory: %s\n' "$ROOT" >&2
	exit 1
fi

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

# Build find command safely as an array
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

# Count each file independently. Reading NUL-delimited names preserves spaces,
# quotes, and newlines; quoting doubled double-quotes produces valid CSV.
"${find_cmd[@]}" | while IFS= read -r -d '' file; do
	bytes=$(wc -c < "$file")
	chars=$(wc -m < "$file")
	lines=$(wc -l < "$file")
	words=$(wc -w < "$file")
	max_line_length=$(wc -L < "$file")
	escaped_file=${file//\"/\"\"}
	printf '%s,%s,%s,%s,%s,"%s"\n' \
		"$bytes" "$chars" "$lines" "$words" "$max_line_length" "$escaped_file"
done
