#!/bin/sh
# Start state for the unit "Netzwerk-Schnittstellen".
# Creates a folder for the configuration notes. It does not change any network settings.
set -eu

base="$HOME/netzwerk"
mkdir -p "$base"
[ -e "$base/notizen.txt" ] || printf 'Meine Netzwerk-Notizen\n======================\n' > "$base/notizen.txt"

echo "Fertig. Dein Ordner für Notizen: $base"
