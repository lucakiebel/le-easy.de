#!/bin/sh
# Start state for the unit "Dateien finden".
# Creates a small source tree in your home directory, with deliberate
# search bait: "main" as a word, "Main" capitalized, and "domain"
# (which contains the substring "main"). Needs no root rights.
# Safe to run twice: existing files are left alone.
set -eu

base="$HOME/quellcode"
mkdir -p "$base/src" "$base/include" "$base/docs"

[ -e "$base/src/main.c" ] || printf '%s\n' \
  '/* Beispielprojekt: Steuerung fuer die Werkstattbeleuchtung */' \
  '#include <stdio.h>' \
  '' \
  'int main(void) {' \
  '    printf("Start\n");' \
  '    return 0;' \
  '}' > "$base/src/main.c"

[ -e "$base/src/helper.c" ] || printf '%s\n' \
  '/* Hilfsfunktionen. Der Einstieg heisst Main-Class im Entwurf. */' \
  'int helper_add(int a, int b) { return a + b; }' > "$base/src/helper.c"

[ -e "$base/src/util.c" ] || printf '%s\n' \
  '/* Die Domain example.local wird aus der Konfiguration gelesen. */' \
  'const char *domain_name = "example.local";' > "$base/src/util.c"

[ -e "$base/src/notes.py" ] || printf '%s\n' \
  '# Auswertung der Messdaten' \
  'def main():' \
  '    print("auswerten")' > "$base/src/notes.py"

[ -e "$base/include/helper.h" ] || printf '%s\n' \
  '#pragma once' \
  'int helper_add(int a, int b);' > "$base/include/helper.h"

[ -e "$base/include/config.h" ] || printf '%s\n' \
  '#define DOMAIN "example.local"' \
  '#define MAX_LAMPS 8' > "$base/include/config.h"

[ -e "$base/docs/readme.txt" ] || printf '%s\n' \
  'Aktueller Entwicklungsstand: Der main-Zweig ist stabil.' \
  'Naechster Schritt: die Werkstatt-Testsablaeufe dokumentieren.' > "$base/docs/readme.txt"

echo "Fertig. Dein Projektordner: $base"
