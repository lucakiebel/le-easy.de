# Deployment ins Homelab (Pull-Modell per Docker Compose)

GitHub Actions baut die Seite, lädt Rootfs und Kernel in den S3-Bucket (RustFS) und stellt den
`dist/`-Tarball als Release daneben. Im Homelab läuft ein Compose-Stack (`docker-compose.yml`
hier): ein **Puller**-Container holt alle paar Minuten das neueste Release und schaltet per
Symlink in einem Volume um, ein **nginx** serviert dieses Volume. Es gibt **keinen** eingehenden
Zugriff von GitHub aufs Homelab: kein SSH, kein neuer Host-User, keine Credentials im Stack
(der Bucket gibt `le-easy/*` und `releases/*` anonym lesbar heraus — das sind ohnehin die
öffentlichen Dateien der Website).

```
Push nach relaunch ──► GitHub Actions: make build
                          ├── upload-assets.sh ──► s3://…/le-easy/<version>/rootfs.cpio.gz, bzimage.bin
                          └── tar + current.txt ─► s3://…/releases/
                                                     │
Homelab: puller (Sidecar) ──curl alle 5 min──► Volume le-easy-site (releases/<sha>/, Symlink current)
                                                     └──► web (nginx) ──► Cloudflare-Tunnel
```

## GitHub-Secrets

Die Pipeline (.github/workflows/deploy.yml) braucht dieselben Werte wie `site/.env`, als
Repository-Secrets: `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY`, `S3_BUCKET_NAME`, `S3_REGION`,
`S3_ENDPOINT`. Setzbar im UI (Settings → Secrets and variables → Actions) oder per CLI, z. B.:

```bash
gh secret set S3_ENDPOINT --repo lucakiebel/le-easy.de   # Wert wird interaktiv abgefragt
```

## Homelab: einmal einrichten

Den Ordner `deploy/` auf dem Homelab ablegen (wie bei den anderen Compose-Stacks) und starten:

```bash
docker compose up -d --build
docker compose logs -f puller   # erster Release-Download muss in den Logs stehen
```

- Der Web-Port ist per `LE_EASY_PORT` einstellbar (Standard `8081`); der bestehende
  Cloudflare-Tunnel zeigt auf diesen Port (bzw. auf das `web`-Service, falls cloudflared im
  selben Compose-Netz läuft).
- Das Volume heißt fest `le-easy-site` (unabhängig vom Projekt-/Ordnernamen) und enthält
  `releases/<sha>/dist/` plus den Symlink `current`, den nginx serviert. Beim allerersten
  Start ist die Site für die Dauer des ersten Downloads (einige Sekunden) noch leer —
  der Puller läuft sofort los, nicht erst nach dem Intervall.
- Variablen: `LE_EASY_BASE_URL` (Standard `https://s3.kiebel.net/le-easy/releases`),
  `POLL_INTERVAL` in Sekunden (Standard 300).

## Ablauf und Rollback

- Ausgelöst wird bei jedem Push nach `relaunch`, der `site/`, `content/`, `image/`, `Dockerfile`
  o. ä. berührt — oder manuell über *Actions → Deploy ins Homelab → Run workflow*.
- Der Puller schaltet innerhalb von ~5 Minuten um; die alten drei Releases bleiben im Volume.
- Rollback: Workflow für den gewünschten (alten) Commit per *Run workflow* auf dessen Branch/Ref
  erneut laufen lassen — die Pipeline lädt das Release unter derselben SHA wieder hoch und setzt
  `current.txt` zurück. (Der Puller selbst schaltet nur auf die SHA in `current.txt`.)
- Der Boot-Test aus `.github/workflows/image.yml` läuft unabhängig weiter und prüft nur das Image.
