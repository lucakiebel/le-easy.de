#!/usr/bin/env bash
# Zieht das neueste le-easy-Release aus dem S3-Bucket (RustFS, oeffentlicher
# Pfad) und schaltet per Symlink um. Laeuft im Homelab per systemd-Timer
# (siehe le-easy-deploy.timer), als eigener System-User ohne Credentials —
# der Bucket gibt releases/* und le-easy/* anonym lesbar heraus.
#
# Umgebung:
#   LE_EASY_BASE_URL  Basis des Release-Pfads (Standard: Bucket-URL auf s3.kiebel.net)
#   LE_EASY_ROOT      Ablage im Homelab (Standard: /srv/le-easy)
#                     -> releases/<sha>/dist/, Symlink "current", Marker ".current-sha"
set -euo pipefail

BASE_URL="${LE_EASY_BASE_URL:-https://s3.kiebel.net/le-easy/releases}"
BASE_URL="${BASE_URL%/}"
ROOT="${LE_EASY_ROOT:-/srv/le-easy}"
RELEASES="$ROOT/releases"
CURRENT="$ROOT/current"
MARKER="$ROOT/.current-sha"

mkdir -p "$RELEASES"

SHA="$(curl -fsSL --retry 3 --max-time 60 "$BASE_URL/current.txt" | tr -d '[:space:]')"
[[ "$SHA" =~ ^[0-9a-f]{40}$ ]] || { echo "ungueltige Release-SHA: '$SHA'" >&2; exit 1; }

if [ -f "$MARKER" ] && [ "$(cat "$MARKER")" = "$SHA" ] && [ -f "$CURRENT/index.html" ]; then
  echo "Release $SHA bereits aktiv"
  exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "lade Release $SHA …"
curl -fsSL --retry 3 --max-time 600 -o "$TMP/release.tar.gz" "$BASE_URL/le-easy-$SHA.tar.gz"

mkdir -p "$RELEASES/$SHA"
tar -xzf "$TMP/release.tar.gz" -C "$RELEASES/$SHA"
if [ ! -f "$RELEASES/$SHA/dist/index.html" ]; then
  echo "Release $SHA enthaelt keine dist/index.html — breche ab" >&2
  rm -rf "$RELEASES/$SHA"
  exit 1
fi
# Tarball-Modi vom Bau koennen zu restriktiv sein (z. B. 700 vom Mac-Export) —
# der Webserver-Worker muss alles lesen koennen.
chmod -R a+rX "$RELEASES/$SHA/dist"

# Atomares Umschalten: erst Symlink daneben anlegen, dann per rename(2)
# ersetzen (GNU `mv -T` ist nicht ueberall verfuegbar, rename ersetzt auch
# einen Symlink-auf-Verzeichnis selbst statt hinein zu kopieren).
swap() { # <src> <dst>
  python3 -c 'import os, sys; os.rename(sys.argv[1], sys.argv[2])' "$1" "$2" \
    || mv -f "$1" "$2"
}
ln -sfn "releases/$SHA/dist" "$CURRENT.tmp"
swap "$CURRENT.tmp" "$CURRENT"
printf '%s' "$SHA" > "$MARKER.tmp" && swap "$MARKER.tmp" "$MARKER"

# Die drei juengsten Releases behalten (fuer manuelles Rollback).
ls -t "$RELEASES" | tail -n +4 | while read -r old; do
  [ -n "$old" ] && rm -rf "$RELEASES/$old"
done

echo "Release $SHA aktiviert"
