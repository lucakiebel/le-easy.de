#!/bin/sh
# Start state for the unit "Archivierung".
# Creates a small project folder with a text file (compresses well) and a
# binary file (hardly compressible). Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/archiv/projekt"
mkdir -p "$base"

if [ ! -e "$base/notizen.txt" ]; then
  i=1
  : > "$base/notizen.txt"
  while [ "$i" -le 200 ]; do
    echo "Besprechungsnotiz $i: Die Gruppe trifft sich donnerstags um 14 Uhr im Werkraum." >> "$base/notizen.txt"
    i=$((i + 1))
  done
fi
[ -e "$base/daten.bin" ] || head -c 30000 /dev/urandom > "$base/daten.bin"
[ -e "$base/readme.txt" ] || printf 'Projektdateien fuer die Abgabe am Freitag.\nNicht veraendern: daten.bin ist eine Testdatei.\n' > "$base/readme.txt"

echo "Fertig. Dein Projektordner: $base"
