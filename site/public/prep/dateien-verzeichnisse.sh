#!/bin/sh
# Start state for the unit "Dateien und Verzeichnisse".
# Creates a small practice area in your home directory. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/uebung"
mkdir -p "$base"
cd "$base"

# A few files so there is something to look at and to move around.
[ -e notizen.txt ] || printf 'Meine erste Notiz.\n' > notizen.txt
[ -e .versteckt ] || printf 'Diese Datei ist versteckt.\n' > .versteckt
mkdir -p Bilder Musik

echo "Fertig. Dein Übungsordner: $base"
