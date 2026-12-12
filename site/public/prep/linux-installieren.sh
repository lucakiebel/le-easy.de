#!/bin/sh
# Start state for the unit "Linux installieren".
# Creates a dummy ISO image (5 MiB random data, NOT a real installer) with
# its SHA-256 checksum file, plus a planning notebook. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/installation"
mkdir -p "$base"

if [ ! -e "$base/linux-test.iso" ]; then
  head -c 5242880 /dev/urandom > "$base/linux-test.iso"
  (cd "$base" && sha256sum linux-test.iso > linux-test.iso.sha256)
fi

[ -e "$base/plan.txt" ] || printf '%s\n' \
  'Installationsplan' \
  '=================' \
  '' \
  'Ziel:          (Dual Boot / VM / Live / Cloud - was und warum?)' \
  'Backup gemacht (was, wohin, wann geprueft?):' \
  'Geraet:        (Modell, RAM, Platte, UEFI/Secure Boot?)' \
  'VM-Werte:      (RAM, Kerne, Platte, Netz - falls VM)' \
  'Partitionen:   (geplant: /, swap, home - Groessen und warum)' \
  'Erster Login:  (Benutzer, Installations-Updates, Treiber pruefen)' > "$base/plan.txt"

echo "Fertig. Dein Ordner: $base (linux-test.iso ist eine Dummy-Datei, kein echtes Installationsmedium)"
