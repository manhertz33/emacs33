#!/bin/bash
# kindle-import.sh — Import Kindle clippings into org-roam notes
# Usage: ./kindle-import.sh /path/to/My\ Clippings.txt

CLIPPINGS="${1:-/mnt/c/Users/$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')/Documents/My Clippings.txt}"
OUTPUT_DIR=~/org-roam-files/books/

mkdir -p "$OUTPUT_DIR"

if [ ! -f "$CLIPPINGS" ]; then
  echo "Clippings file not found: $CLIPPINGS"
  echo "Usage: $0 /path/to/My\\ Clippings.txt"
  exit 1
fi

python3 << EOF
import re, os, datetime

clippings_file = """$CLIPPINGS"""
output_dir = os.path.expanduser("$OUTPUT_DIR")

with open(clippings_file, 'r', encoding='utf-8-sig') as f:
    content = f.read()

entries = content.split('==========')
books = {}

for entry in entries:
    lines = [l.strip() for l in entry.strip().split('\n') if l.strip()]
    if len(lines) < 3:
        continue
    title_author = lines[0]
    highlight = '\n'.join(lines[2:])
    if not highlight:
        continue
    # Clean title for filename
    title = re.sub(r'\s*\(.*?\)\s*$', '', title_author).strip()
    if title not in books:
        books[title] = []
    books[title].append(highlight)

for title, highlights in books.items():
    safe_title = re.sub(r'[^\w\s-]', '', title).strip().replace(' ', '-').lower()
    filepath = os.path.join(output_dir, f"{safe_title}.org")
    date = datetime.date.today().isoformat()

    # Don't overwrite, append new highlights
    existing = set()
    if os.path.exists(filepath):
        with open(filepath, 'r') as f:
            existing = set(f.read().split('\n'))

    new_highlights = [h for h in highlights if h not in existing]
    if not new_highlights:
        continue

    with open(filepath, 'a') as f:
        if os.path.getsize(filepath) == 0:
            f.write(f":PROPERTIES:\n:ID: {safe_title}\n:END:\n")
            f.write(f"#+title: {title}\n#+date: {date}\n#+filetags: :book:\n\n")
            f.write("* Highlights\n\n")
        for h in new_highlights:
            f.write(f"** {h[:60].strip()}...\n{h}\n\n")

    print(f"Imported {len(new_highlights)} highlights -> {filepath}")

print("Done.")
EOF
