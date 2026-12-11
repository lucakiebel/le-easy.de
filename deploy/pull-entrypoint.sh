#!/usr/bin/env sh
# Puller-Loop: immer wieder das neueste Release holen (Skript ist idempotent
# und beendet sich mit "bereits aktiv", wenn sich nichts geaendert hat).
set -u
INTERVAL="${POLL_INTERVAL:-300}"

while true; do
  /usr/local/bin/le-easy-pull-release.sh \
    || echo "le-easy pull fehlgeschlagen — neuer Versuch in ${INTERVAL}s" >&2
  sleep "$INTERVAL"
done
