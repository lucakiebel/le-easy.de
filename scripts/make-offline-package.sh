#!/usr/bin/env bash
# Builds le-easy-offline.zip: the complete site (including the browser Linux
# in site/v86/ and the per-unit PDFs in site/pdf/) plus a short German
# readme and start helpers. Self-contained: the enclosed config.json must
# reference the local /v86/ files, so this script refuses to run on a dist/
# that upload-assets.sh has already pointed at S3 — run it right after
# `make build`/`make pdfs`, before any upload-assets step.
set -euo pipefail

cd "$(dirname "$0")/.."
DIST="site/dist"
OUT="le-easy-offline.zip"

[ -f "$DIST/index.html" ] || { echo "site/dist not found — run 'make build' first" >&2; exit 1; }
[ -d "$DIST/pdf" ] || { echo "site/dist/pdf not found — run 'make pdfs' first" >&2; exit 1; }
if grep -q '"initrd": "http' "$DIST/v86/config.json"; then
  echo "dist config already points at S3 (externally hosted assets)." >&2
  echo "For a self-contained offline package, rebuild without ASSET_PUBLIC_BASE (make build) first." >&2
  exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/le-easy"
cp -R "$DIST" "$STAGE/le-easy/site"

cat > "$STAGE/le-easy/README.txt" <<'EOF'
Linux Easy – Offline-Paket
==========================

Inhalt: die komplette Website inkl. Browser-Linux (site/v86/) und aller
PDFs (site/pdf/: pro Einheit eine PDF und eine Loesungen-PDF).

Starten:
  1. Diesen Ordner entpacken (er bleibt, wo er ist).
  2. Server starten:
       Linux/macOS:  ./starte.sh
       Windows:      starte.bat doppelklicken
     Oder von Hand im Ordner "site":  python3 -m http.server 8000
     (Windows: py -m http.server 8000) — Python 3 wird benoetigt.
  3. Im Browser oeffnen: http://localhost:8000

Das Browser-Linux laeuft vollstaendig lokal aus diesem Ordner; es braucht
kein Internet. Wichtig: Die Seite nicht per Doppelklick auf die HTML-Datei
(file://) oeffnen — im Browser funktioniert das Terminal nur ueber den
lokalen Server aus Schritt 2.

Fortschritt der Lernenden bleibt lokal im jeweiligen Browser gespeichert
(kein Konto, kein Server). Das Paket darf unter den Bedingungen der
CC-BY-NC-SA-4.0-Lizenz (Namensnennung, keine kommerzielle Nutzung,
Weitergabe unter gleichen Bedingungen) weitergegeben werden.
EOF

cat > "$STAGE/le-easy/starte.sh" <<'EOF'
#!/bin/sh
# Linux Easy offline starten (Linux/macOS). Python 3 wird benoetigt.
cd "$(dirname "$0")/site" || exit 1
echo "Linux Easy laeuft jetzt auf http://localhost:8000 – im Browser oeffnen."
echo "Beenden mit Strg+C."
exec python3 -m http.server 8000 --bind 127.0.0.1
EOF
chmod +x "$STAGE/le-easy/starte.sh"

cat > "$STAGE/le-easy/starte.bat" <<'EOF'
@echo off
rem Linux Easy offline starten (Windows). Python wird benoetigt: https://www.python.org
cd /d "%~dp0site"
echo Linux Easy laeuft jetzt auf http://localhost:8000 - im Browser oeffnen.
echo Beenden mit Strg+C.
py -m http.server 8000 --bind 127.0.0.1 || python -m http.server 8000 --bind 127.0.0.1
pause
EOF

rm -f "$OUT"
(cd "$STAGE" && zip -qr "$OLDPWD/$OUT" le-easy)
echo "gebaut: $OUT ($(du -h "$OUT" | cut -f1))"
