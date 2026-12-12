# Build le-easy.de with Docker only — no native Node/Python needed.
# Outputs land where the native build puts them:
#   Browser-Linux  -> site/public/v86/   (make image)
#   Static site    -> site/dist/         (make build / make site)
#
# The browser Linux is x86 (see image/README.md). On Apple Silicon its build
# runs as linux/amd64 under emulation and takes a few minutes the first time;
# Docker layer caching keeps later runs fast.

DOCKER   ?= docker
BUILDX   := $(DOCKER) buildx build
AMD64    := --platform linux/amd64

.PHONY: help image site build dev preview test check clean pdfs offline-package

help: ## Diese Hilfe anzeigen
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "} {printf "  %-10s %s\n", $$1, $$2}'

image: ## Nur das Browser-Linux bauen -> site/public/v86/
	$(BUILDX) $(AMD64) --target image-export --output type=local,dest=site/public/v86 .

site: ## Nur die statische Seite bauen -> site/dist/ (Image wird im Container mitgebaut, Layer-Cache)
	rm -rf site/dist
	$(BUILDX) --target dist-export --output type=local,dest=site/dist .

build: image site ## Komplett bauen: Browser-Linux + statische Seite

dev: ## Astro-Devserver auf http://localhost:4321 (baut das Image erst, falls es fehlt)
	@if [ ! -f site/public/v86/config.json ]; then $(MAKE) image; fi
	@rm -f site/.astro/dev.json
	$(DOCKER) compose up --build dev

preview: ## Fertige Seite mit nginx auf http://localhost:8000 anzeigen (PREVIEW_PORT überschreibt den Port)
	$(DOCKER) compose up --build serve

upload-assets: ## Rootfs+Kernel nach S3/RustFS laden und dist/config.json umschreiben (Env: RUSTFS_ENDPOINT, RUSTFS_BUCKET, ASSET_PUBLIC_BASE; DRY_RUN=1 zum Testen)
	./image/upload-assets.sh

test: ## Boot-Test des Browser-Linux im Container ausführen
	$(BUILDX) --target boot-test --tag le-easy-boot-test --load .
	$(DOCKER) run --rm le-easy-boot-test

check: ## astro check im Container ausführen
	$(DOCKER) compose run --rm dev npm run check

pdfs: build ## PDFs pro Einheit + Loesungen nach site/dist/pdf/ erzeugen (scripts/make-pdfs.mjs; SITE_URL=https://… setzt die Domain in den Prep-Einzeilern)
	node scripts/make-pdfs.mjs

offline-package: pdfs ## Komplettes Offline-ZIP (Seite + Browser-Linux + PDFs) als le-easy-offline.zip bauen
	./scripts/make-offline-package.sh

clean: ## Gebaute Artefakte und Docker-Volumes entfernen
	$(DOCKER) compose down -v --remove-orphans
	rm -rf site/dist site/public/v86 site/.astro image/work
