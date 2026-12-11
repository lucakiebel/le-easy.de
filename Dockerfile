# syntax=docker/dockerfile:1
# check=skip=FromPlatformFlagConstDisallowed
# Build system for le-easy.de: builds the browser Linux (image/) and the
# static site (site/, Astro + Starlight) with Docker only — no native
# Node/Python/toolchain needed on the host (e.g. macOS on Apple Silicon).
#
# Build context is the repo root, because site/ reads ../content.
#
# Targets:
#   image-builder  builds the Alpine x86 browser Linux (image/build.sh)
#   image-export   scratch image containing only the files in site/public/v86/
#   site-builder   builds the static site into /repo/site/dist
#   dist-export    scratch image containing only the built site
#   boot-test      runs image/test-boot.mjs against the built image
#   dev            Astro dev server (used with the bind mounts in docker-compose.yml)
#   site           nginx serving the built site (default target)
#
# The image build must run as linux/amd64: image/build.sh executes the
# x86_64 apk.static and unpacks an x86 rootfs/kernel. On Apple Silicon this
# runs under emulation (Rosetta/QEMU) and takes a few minutes the first time;
# layer caching makes later runs fast. Everything else builds natively.

# ---------------------------------------------------------------- browser Linux
FROM --platform=linux/amd64 debian:bookworm-slim AS image-builder

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates curl gzip python3 tar \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /repo
COPY image/ ./image/
# build.sh writes to ../site/public/v86/ relative to image/, i.e. /repo/site/public/v86/
RUN mkdir -p site/public/v86 && ./image/build.sh

FROM --platform=linux/amd64 scratch AS image-export
COPY --from=image-builder /repo/site/public/v86/ /

# ---------------------------------------------------------------- site
FROM node:22-bookworm-slim AS site-deps

ENV ASTRO_TELEMETRY_DISABLED=1
WORKDIR /repo/site

COPY site/package.json site/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci

FROM site-deps AS site-builder
COPY content/ /repo/content/
COPY site/ /repo/site/
# Browser-Linux artefacts from the (emulated) amd64 stage; files only, so the
# copy into this native stage is fine. Must exist before `astro build`,
# because Astro copies public/ verbatim into dist/.
COPY --from=image-builder /repo/site/public/v86/ ./public/v86/
RUN npm run build

# Optional: serve rootfs/kernel from S3-compatible storage (RustFS) instead of
# the same origin. ASSET_PUBLIC_BASE is the public prefix the browser fetches
# from (including the bucket for path-style endpoints); the objects must be
# uploaded under <ASSET_PREFIX>/<version>/ by image/upload-assets.sh first.
# Empty (default) keeps the relative /v86/ URLs.
ARG ASSET_PUBLIC_BASE=
ARG ASSET_PREFIX=le-easy
RUN if [ -n "$ASSET_PUBLIC_BASE" ]; then \
      ASSET_PUBLIC_BASE="$ASSET_PUBLIC_BASE" ASSET_PREFIX="$ASSET_PREFIX" node -e ' \
        const fs = require("fs"); \
        const p = "dist/v86/config.json"; \
        const base = process.env.ASSET_PUBLIC_BASE.replace(/\/+$/, ""); \
        const prefix = process.env.ASSET_PREFIX || "le-easy"; \
        const c = JSON.parse(fs.readFileSync(p, "utf8")); \
        c.initrd = `${base}/${prefix}/${c.version}/rootfs.cpio.gz`; \
        c.bzimage = `${base}/${prefix}/${c.version}/bzimage.bin`; \
        fs.writeFileSync(p, JSON.stringify(c, null, 2) + "\n"); \
        console.log("asset URLs ->", base);'; \
    fi

FROM scratch AS dist-export
COPY --from=site-builder /repo/site/dist/ /

# ---------------------------------------------------------------- boot test
FROM site-deps AS boot-test
COPY image/test-boot.mjs /repo/image/test-boot.mjs
COPY --from=image-builder /repo/site/public/v86/ /repo/site/public/v86/
WORKDIR /repo
CMD ["node", "image/test-boot.mjs"]

# ---------------------------------------------------------------- dev server
FROM site-deps AS dev
COPY content/ /repo/content/
COPY site/ /repo/site/
COPY --from=image-builder /repo/site/public/v86/ ./public/v86/
EXPOSE 4321
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0", "--port", "4321"]

# ---------------------------------------------------------------- static site server
FROM nginx:alpine AS site
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=site-builder /repo/site/dist/ /usr/share/nginx/html/
EXPOSE 80
