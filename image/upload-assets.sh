#!/usr/bin/env bash
# Uploads the browser-Linux artefacts (rootfs + kernel) to S3-compatible
# storage (RustFS in the homelab) and rewrites the deployed config.json in
# site/dist/ to point at the public URLs.
#
# Why: the rootfs is ~33 MiB. Serving it from the object storage behind a
# Cloudflare-proxied hostname lets the Cloudflare edge cache it (with Tiered
# Cache the homelab uplink sees it about once per TTL window instead of once
# per learner), and versioned object keys make long caching safe.
#
# Prerequisites: `aws` CLI (with credentials for the bucket, e.g. via
# AWS_PROFILE or AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY) and a built site
# (`make build` in the repo root, which also builds the image).
#
# Environment:
#   RUSTFS_ENDPOINT     S3 endpoint for the upload, e.g. https://s3.example.com
#   RUSTFS_BUCKET       target bucket, e.g. le-easy-assets
#   ASSET_PUBLIC_BASE   public base URL the browser fetches from, including the
#                       bucket if the endpoint is path-style, e.g.
#                       https://static.example.com/le-easy-assets
#   ASSET_PREFIX        key prefix per version (default: le-easy)
#   DRY_RUN=1           only print the aws commands and patch the dist config
#
# The local site/public/v86/config.json keeps relative names, so the boot
# test (image/test-boot.mjs) is unaffected. Only the copy in site/dist/ —
# the one that gets deployed to the web server — receives full URLs.
set -euo pipefail

cd "$(dirname "$0")/.."
SRC="${SRC:-site/public/v86}"
DIST_CONFIG="${DIST_CONFIG:-site/dist/v86/config.json}"
PREFIX="${ASSET_PREFIX:-le-easy}"
DRY_RUN="${DRY_RUN:-}"

[ -f "$SRC/config.json" ] || { echo "missing $SRC/config.json — run 'make build' first" >&2; exit 1; }
[ -f "$DIST_CONFIG" ] || { echo "missing $DIST_CONFIG — run 'make build' first" >&2; exit 1; }

if [ -z "$DRY_RUN" ]; then
  : "${RUSTFS_ENDPOINT:?RUSTFS_ENDPOINT is required (S3 endpoint of the storage)}"
  : "${RUSTFS_BUCKET:?RUSTFS_BUCKET is required (target bucket)}"
  : "${ASSET_PUBLIC_BASE:?ASSET_PUBLIC_BASE is required (public URL prefix, incl. bucket for path-style)}"
  command -v aws >/dev/null || { echo "aws CLI not found — install it on the deploying machine" >&2; exit 1; }
else
  RUSTFS_ENDPOINT="${RUSTFS_ENDPOINT:-https://s3.example.com}"
  RUSTFS_BUCKET="${RUSTFS_BUCKET:-le-easy-assets}"
  ASSET_PUBLIC_BASE="${ASSET_PUBLIC_BASE:-https://static.example.com/le-easy-assets}"
fi
PUBLIC_BASE="${ASSET_PUBLIC_BASE%/}"

VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$SRC/config.json")"
KEY_PREFIX="$PREFIX/$VERSION"
echo "== le-easy browser Linux $VERSION -> s3://$RUSTFS_BUCKET/$KEY_PREFIX/"

upload() { # <file> <content-type>
  local file="$1" ctype="$2"
  [ -f "$SRC/$file" ] || { echo "missing $SRC/$file" >&2; exit 1; }
  if [ -n "$DRY_RUN" ]; then
    echo "+ aws --endpoint-url $RUSTFS_ENDPOINT s3 cp $SRC/$file s3://$RUSTFS_BUCKET/$KEY_PREFIX/$file --cache-control 'public, max-age=31536000, immutable' --content-type $ctype"
  else
    aws --endpoint-url "$RUSTFS_ENDPOINT" s3 cp "$SRC/$file" "s3://$RUSTFS_BUCKET/$KEY_PREFIX/$file" \
      --cache-control "public, max-age=31536000, immutable" --content-type "$ctype" --only-show-errors
    echo "   uploaded $file"
  fi
}

upload rootfs.cpio.gz application/gzip
upload bzimage.bin application/octet-stream

python3 - "$DIST_CONFIG" "$PUBLIC_BASE/$KEY_PREFIX" <<'PY'
import json, sys
path, base = sys.argv[1], sys.argv[2]
config = json.load(open(path))
config["initrd"] = f"{base}/rootfs.cpio.gz"
config["bzimage"] = f"{base}/bzimage.bin"
json.dump(config, open(path, "w"), indent=2)
open(path, "a").write("\n")
print(f"patched {path}: initrd={config['initrd']}")
PY

echo "Done. Remaining config.json (bios, wasm, libv86) stays same-origin in /v86/."
