# wc-ignore

`wc_ignore.sh` prints a CSV record for each regular file below a directory,
excluding `.git`, `node_modules`, `__pycache__`, `build`, and files matching
`*.pyc`, `*.log`, or `*.tmp`.

```sh
bash wc_ignore.sh [directory] > counts.csv
python3 -m unittest discover -s tests -v
```

The default directory is `.`. Columns are bytes, characters, newline count,
words, maximum display line width, and filename. Filenames are CSV quoted,
including names with quotes or newlines. No files produces only the header.
Missing directories and unreadable files produce a nonzero exit. Counts use
GNU `wc` and the current locale; no files are modified.
