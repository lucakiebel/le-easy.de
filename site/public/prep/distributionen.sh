#!/bin/sh
# Start state for the unit "Distributionen und Open Source".
# This unit is mostly research and needs no files, so the script only shows system information.
set -eu

echo "Dein System:"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  echo "  Distribution: ${PRETTY_NAME:-unbekannt}"
fi
echo "  Kernel:       $(uname -r)"
echo "Fertig."
