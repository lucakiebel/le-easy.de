#!/bin/sh
# Start state for the unit "Hardware".
# Creates a notebook for the hardware inventory. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/hardware"
mkdir -p "$base"
notiz="$base/notizen.txt"
[ -e "$notiz" ] || printf '%s\n' \
  'Hardware-Bestand (Aufgabe 1)' \
  '============================' \
  '' \
  'Prozessor (lscpu):' \
  'Arbeitsspeicher (free -h):' \
  'Speichergeraete (lsblk):' \
  'PCI-Geraete (lspci):' \
  'USB-Geraete (lsusb):' \
  '' \
  'Teileliste fuer den neuen PC (Aufgabe 2):' \
  '==========================================' > "$notiz"

echo "Fertig. Deine Notizdatei: $notiz"
