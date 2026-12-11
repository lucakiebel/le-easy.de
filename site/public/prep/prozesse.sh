#!/bin/sh
# Start state for the unit "Prozesse, Speicher und Logs".
# Creates a harmless runaway script (stoerung.sh) that learners start in the
# background and then hunt down and stop. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/prozesse"
mkdir -p "$base"

if [ ! -e "$base/stoerung.sh" ]; then
  printf '%s\n' \
    '#!/bin/bash' \
    '# Stoerprozess fuer die Einheit: schreibt alle 2 Sekunden eine Zeile.' \
    'while true; do' \
    '  echo "tick $(date +%H:%M:%S)" >> "$HOME/prozesse/stoerung.log"' \
    '  sleep 2' \
    'done' > "$base/stoerung.sh"
  chmod +x "$base/stoerung.sh"
fi

echo "Fertig. Dein Stoerprozess liegt bereit: $base/stoerung.sh (noch nicht gestartet)"
