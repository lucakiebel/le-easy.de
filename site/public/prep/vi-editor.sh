#!/bin/sh
# Start state for the unit "vi-Editor".
# Creates the working folder only; the .htaccess template is typed in vim
# as part of the exercises. Needs no root rights.
set -eu

mkdir -p "$HOME/webseite"

echo "Fertig. Dein Arbeitsordner: $HOME/webseite"
