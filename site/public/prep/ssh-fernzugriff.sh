#!/bin/sh
# Start state for the unit "Fernzugriff mit SSH".
# Creates a practice folder with a file to copy over. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/ssh-uebung"
mkdir -p "$base/empfang"
[ -e "$base/beispiel.txt" ] || printf 'Datei fuer die erste Kopie per scp.\n' > "$base/beispiel.txt"

echo "Fertig. Dein Uebungsordner: $base (empfang/ ist das Zielverzeichnis)"
