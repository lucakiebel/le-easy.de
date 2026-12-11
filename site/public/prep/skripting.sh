#!/bin/sh
# Start state for the unit "Skripting".
# Creates the two empty working folders the scripts below write into.
# Needs no root rights. Safe to run twice.
set -eu

mkdir -p "$HOME/skripte" "$HOME/projekte"

echo "Fertig. Leere Ordner: $HOME/skripte und $HOME/projekte"
