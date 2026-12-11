#!/bin/sh
# Start state for the unit "Benutzer und Gruppen".
# Creates a notebook with the personnel table. The user accounts themselves
# are created in the exercises (with sudo). Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/benutzer"
mkdir -p "$base"
notiz="$base/notizen.txt"
[ -e "$notiz" ] || printf '%s\n' \
  'Firma Holzmann GmbH — neue Konten' \
  '==================================' \
  '' \
  'Gruppen: mitarbeiter (primaer fuer alle), buchhaltung, verwaltung, produktion' \
  '' \
  'Benutzer   Home-Verzeichnis              Sekundaergruppen' \
  'schmidt    /home/buchhaltung/schmidt      buchhaltung, verwaltung' \
  'meier      /home/buchhaltung/meier        buchhaltung, verwaltung' \
  'koch       /home/verwaltung/koch          verwaltung, produktion' \
  'mueller    /home/verwaltung/mueller       verwaltung, produktion' \
  'kowalsky   /home/produktion/kowalsky       produktion' \
  'thomas     /home/produktion/thomas         produktion' \
  '' \
  'Alle: Primaergruppe mitarbeiter, Shell /bin/bash' > "$notiz"

echo "Fertig. Deine Notizdatei: $notiz"
