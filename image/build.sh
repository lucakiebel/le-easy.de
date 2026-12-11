#!/usr/bin/env bash
# Builds the browser Linux for v86: an Alpine x86 root file system packed as initramfs,
# plus the kernel and a config.json for the terminal panel.
#
# Runs without root (apk user mode, own cpio writer), also in CI.
# Needs: bash, curl, tar, gzip, python3, network access to the Alpine mirror.
#
# Output (default: ../site/public/v86/): bzimage.bin, rootfs.cpio.gz, config.json
set -euo pipefail

cd "$(dirname "$0")"
ALPINE="${ALPINE:-3.25}"
ARCH=x86
MIRROR="${MIRROR:-https://dl-cdn.alpinelinux.org/alpine}"
WORK="${WORK:-$PWD/work}"
OUT="${OUT:-$PWD/../site/public/v86}"
# RAM must hold the unpacked root file system (tmpfs) plus working room for learners
MEMORY_MB="${MEMORY_MB:-384}"
ROOT_SIZE_MB="${ROOT_SIZE_MB:-240}"

log() { printf '\n== %s\n' "$*" >&2; }

# The mirror (and proxies in front of it) fail now and then, so every network step is retried.
retry() {
  local attempt=1
  until "$@"; do
    if [ "$attempt" -ge 10 ]; then
      echo "giving up after $attempt attempts: $*" >&2
      return 1
    fi
    echo "attempt $attempt failed, retrying: $*" >&2
    attempt=$((attempt + 1))
    sleep 3
  done
}

fetch() { retry curl -fsSL --max-time 300 -o "$2" "$1"; }

latest_file() { # <listing-url> <grep-pattern>
  retry curl -fsSL --max-time 120 "$1" | grep -oE "$2" | grep -v rc | sort -V | tail -1
}

mkdir -p "$WORK" "$OUT"
REPO="$MIRROR/v$ALPINE"

log "Fetching apk-tools-static and the minimal root file system"
if [ ! -x "$WORK/tools/sbin/apk.static" ]; then
  apk_tools="$(latest_file "$REPO/main/x86_64/" 'apk-tools-static-[0-9][^"<]*\.apk')"
  fetch "$REPO/main/x86_64/$apk_tools" "$WORK/$apk_tools"
  mkdir -p "$WORK/tools"
  tar -xzf "$WORK/$apk_tools" -C "$WORK/tools" 2>/dev/null
fi
minirootfs="$(latest_file "$REPO/releases/$ARCH/" "alpine-minirootfs-$ALPINE\.[0-9]+-$ARCH\.tar\.gz")"
[ -f "$WORK/$minirootfs" ] || fetch "$REPO/releases/$ARCH/$minirootfs" "$WORK/$minirootfs"
(cd "$WORK" && retry curl -fsSL -o "$minirootfs.sha256" "$REPO/releases/$ARCH/$minirootfs.sha256" && sha256sum -c "$minirootfs.sha256")

ROOT="$WORK/rootfs"
rm -rf "$ROOT"
mkdir -p "$ROOT"
tar -xzf "$WORK/$minirootfs" -C "$ROOT" 2>/dev/null || true # device nodes cannot be created without root

APK=("$WORK/tools/sbin/apk.static" --root "$ROOT" --no-progress --cache-dir "$WORK/cache"
  --repositories-file /dev/null -X "$REPO/main" -X "$REPO/community")
mkdir -p "$WORK/cache"

log "Updating the package index"
until "${APK[@]}" update 2>&1 | tee "$WORK/update.log" | grep -q '^OK:'; do
  echo "index incomplete, retrying" >&2
  sleep 3
done

log "Installing packages"
mapfile -t PACKAGES < <(grep -v -E '^\s*(#|$)' packages.txt)
retry "${APK[@]}" add --usermode --no-scripts "${PACKAGES[@]}"

log "Fetching the kernel"
mkdir -p "$WORK/kernel"
retry "${APK[@]}" fetch --output "$WORK/kernel" linux-virt
kernel_pkg="$(ls "$WORK"/kernel/linux-virt-*.apk | head -1)"
rm -rf "$WORK/kernel/extract"
mkdir -p "$WORK/kernel/extract"
tar -xzf "$kernel_pkg" -C "$WORK/kernel/extract" 2>/dev/null
cp "$WORK/kernel/extract"/boot/vmlinuz-virt "$OUT/bzimage.bin"

log "Fetching the BIOS files"
for bios in seabios.bin vgabios.bin; do
  [ -s "$OUT/$bios" ] || fetch "https://copy.sh/v86/bios/$bios" "$OUT/$bios"
done

log "Configuring the system"
cp -a overlay/. "$ROOT/"
ln -sf sbin/init "$ROOT/init"
echo "le-linux" > "$ROOT/etc/hostname"
mkdir -p "$ROOT/home/lerner" "$ROOT/root" "$ROOT/tmp" "$ROOT/proc" "$ROOT/sys" "$ROOT/dev" "$ROOT/run"
chmod 0700 "$ROOT/root"
chmod 1777 "$ROOT/tmp"
chmod 0755 "$ROOT/etc/le-sysinit.sh"
chmod 0440 "$ROOT/etc/sudoers.d/lerner"
grep -q '^lerner:' "$ROOT/etc/passwd" || echo 'lerner:x:1000:1000:Lerner:/home/lerner:/bin/bash' >> "$ROOT/etc/passwd"
grep -q '^lerner:' "$ROOT/etc/group" || echo 'lerner:x:1000:' >> "$ROOT/etc/group"
grep -q '^lerner:' "$ROOT/etc/shadow" || echo 'lerner:!:20000:0:99999:7:::' >> "$ROOT/etc/shadow"
grep -q '^/bin/bash$' "$ROOT/etc/shells" 2>/dev/null || echo '/bin/bash' >> "$ROOT/etc/shells"
# the package scripts were skipped, so the empty root password has to be set here
sed -i 's/^root:[^:]*:/root::/' "$ROOT/etc/shadow"
# apk in user mode does not keep the setuid bit, restore it for the tools that need it
for tool in usr/bin/sudo usr/bin/passwd usr/bin/su usr/bin/chsh usr/bin/chfn usr/bin/newgrp usr/bin/gpasswd; do
  [ -e "$ROOT/$tool" ] && chmod 4755 "$ROOT/$tool"
done

log "Trimming"
rm -rf "$ROOT/var/cache/apk"/* "$ROOT/usr/share/doc" "$ROOT/usr/share/apk" "$ROOT/usr/share/bash-completion/completions/.keep" 2>/dev/null || true
rm -rf "$ROOT/lib/apk/db/scripts.tar" 2>/dev/null || true

log "Packing the initramfs"
python3 make_initramfs.py "$ROOT" "$OUT/rootfs.cpio.gz"

version="$(date -u +%Y-%m-%d)-alpine-$ALPINE"
cat > "$OUT/config.json" <<EOF
{
  "version": "$version",
  "memoryMb": $MEMORY_MB,
  "bios": "seabios.bin",
  "vgaBios": "vgabios.bin",
  "bzimage": "bzimage.bin",
  "initrd": "rootfs.cpio.gz",
  "cmdline": "console=ttyS0 quiet loglevel=3 rootfstype=tmpfs rootflags=size=${ROOT_SIZE_MB}m",
  "readyPattern": "[#\$] \$"
}
EOF

log "Done"
du -sh "$ROOT" "$OUT/bzimage.bin" "$OUT/rootfs.cpio.gz"
