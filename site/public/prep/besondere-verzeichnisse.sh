#!/bin/sh
# Start state for the unit "Besondere Verzeichnisse und Dateien".
# Creates a notebook for the system tour. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/tour"
mkdir -p "$base"
notiz="$base/notizen.txt"
[ -e "$notiz" ] || printf '%s\n' \
  'Systemtour: Wo liegt was?' \
  '==========================' \
  '' \
  'Verzeichnis   Zweck (Aufgabe 1)' \
  '/             ' \
  '/home         ' \
  '/etc          ' \
  '/usr          ' \
  '/var          ' \
  '/bin, /sbin   ' \
  '/dev          ' \
  '/proc, /sys   ' \
  '/boot         ' \
  '/tmp          ' \
  '/opt, /srv    ' \
  '/root         ' \
  '' \
  'Funde aus /etc (Aufgabe 2):' \
  'Hostname:        (cat /etc/hostname)' \
  'Distribution:    (cat /etc/os-release)' \
  'Shells:          (cat /etc/shells)' \
  '' \
  'Grosse Ordner unter /var (Aufgabe 3, du -sh):' \
  '' \
  'Geraete in /dev (Aufgabe 4):' \
  '' \
  'Versteckte Dateien im Home (Aufgabe 5):' > "$notiz"

echo "Fertig. Deine Notizdatei: $notiz"
