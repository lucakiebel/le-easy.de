#!/bin/sh
# Start state for the unit "Erste Kommandos".
# Creates a notebook for the support ticket questions. Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/erste-kommandos"
mkdir -p "$base"
notiz="$base/notizen.txt"
[ -e "$notiz" ] || printf 'Support-Ticket: Rechner des Kollegen\n===================================\n\nWer bin ich?        (whoami, id, hostname)\nSeit wann laeuft das System?   (uptime, who -b)\nRechte?             (sudo, su)\nHerunterfahren?     (Handbuchsuche, nicht ausfuehren!)\n' > "$notiz"

echo "Fertig. Deine Notizdatei: $notiz"
