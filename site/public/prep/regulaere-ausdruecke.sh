#!/bin/sh
# Start state for the unit "Reguläre Ausdrücke".
# Creates a synthetic Apache access log (Common Log Format) to analyze.
# Needs no root rights. Safe to run twice: existing files are left alone.
set -eu

base="$HOME/logs"
mkdir -p "$base"
log="$base/access.log"

if [ ! -e "$log" ]; then
  printf '%s\n' \
    '203.0.113.10 - - [11/Dec/2026:09:02:11 +0100] "GET / HTTP/1.1" 200 1024' \
    '198.51.100.7 - - [11/Dec/2026:09:03:44 +0100] "GET /lernen/netzwerk/ HTTP/1.1" 200 8412' \
    '203.0.113.10 - - [11/Dec/2026:09:05:01 +0100] "GET /lernen/dateien-verzeichnisse/ HTTP/1.1" 200 15320' \
    '192.0.2.55 - - [11/Dec/2026:09:11:37 +0100] "GET /nichtda.html HTTP/1.1" 404 153' \
    '127.0.0.1 - - [11/Dec/2026:09:15:00 +0100] "GET /healthz HTTP/1.1" 200 2' \
    '203.0.113.10 - - [12/Dec/2026:08:14:02 +0100] "GET /lernen/finden/ HTTP/1.1" 200 22140' \
    '198.51.100.7 - - [12/Dec/2026:08:15:29 +0100] "GET /lernen/archivierung/ HTTP/1.1" 200 19870' \
    '192.168.10.21 - - [12/Dec/2026:08:16:03 +0100] "GET / HTTP/1.1" 200 1024' \
    '192.168.10.21 - - [12/Dec/2026:08:16:40 +0100] "GET /mein-stand/ HTTP/1.1" 200 3102' \
    '192.168.10.21 - - [12/Dec/2026:08:17:05 +0100] "GET /v86/rootfs.cpio.gz HTTP/1.1" 200 34994520' \
    '203.0.113.10 - - [12/Dec/2026:08:19:51 +0100] "POST /login HTTP/1.1" 500 87' \
    '198.51.100.7 - - [12/Dec/2026:08:21:12 +0100] "GET /%2e%2e/etc/passwd HTTP/1.1" 403 199' \
    '127.0.0.1 - - [12/Dec/2026:08:25:00 +0100] "GET /healthz HTTP/1.1" 200 2' \
    '203.0.113.11 - - [12/Dec/2026:08:31:47 +0100] "GET /lernen/netzwerk/ HTTP/1.1" 200 8412' \
    '192.0.2.55 - - [12/Dec/2026:08:33:19 +0100] "GET /favicon.ico HTTP/1.1" 404 153' \
    '198.51.100.7 - - [12/Dec/2026:08:35:56 +0100] "GET /api/status HTTP/1.1" 301 178' \
    '203.0.113.10 - - [12/Dec/2026:08:40:08 +0100] "GET /lernen/finden/ HTTP/1.1" 200 22140' \
    '192.168.10.21 - - [12/Dec/2026:08:44:31 +0100] "GET /ueber/ HTTP/1.1" 200 2540' \
    '198.51.100.9 - - [12/Dec/2026:08:51:26 +0100] "GET /wp-login.php HTTP/1.1" 404 153' \
    '203.0.113.10 - - [12/Dec/2026:09:02:59 +0100] "GET /lernen/archivierung/ HTTP/1.1" 200 19870' \
    > "$log"
fi

echo "Fertig. Deine Logdatei: $log"
