#!/bin/sh
# Start state for the unit "Rechteverwaltung".
# Creates a notebook with the folder plan. The groups, users and the real
# folder tree under /srv/firma are created in the exercises (with sudo).
# Needs no root rights. Safe to run twice.
set -eu

base="$HOME/rechte"
mkdir -p "$base"
notiz="$base/notizen.txt"
[ -e "$notiz" ] || printf '%s\n' \
  'Autowerkstatt Carfix GmbH — Ordnerplan' \
  '=======================================' \
  '' \
  'Gruppen:   mitarbeiter (alle), werkstatt (Bob, Peter), verwaltung (Alice, Susan)' \
  '' \
  '/srv/firma/mitarbeiter   gemeinsam, alle Mitarbeiter' \
  '/srv/firma/werkstatt     nur Werkstatt' \
  '/srv/firma/verwaltung    nur Verwaltung' \
  '' \
  'Schichtplan: Verwaltung lesen+schreiben, Werkstatt nur lesen.' > "$notiz"

echo "Fertig. Deine Notizdatei: $notiz"
