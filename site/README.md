# site

Der Code der neuen Seite: Astro mit Starlight. Er steht unter GPL-3.0-or-later.
Die Inhalte (Einheiten, Quizfragen) liegen bewusst getrennt im Ordner `../content` und stehen unter CC BY-NC-SA 4.0.

## Entwickeln

```bash
cd site
npm install
npm run dev      # Entwicklungsserver
npm run build    # statische Seite nach dist/
```

`npm run dev` und `npm run build` rufen vorher `npm run prepare:v86` auf. Das kopiert die v86-Laufzeit
(`libv86.mjs`, `v86.wasm`) aus `node_modules` nach `public/v86/`.

Die Astro-Telemetrie lässt sich mit `ASTRO_TELEMETRY_DISABLED=1` abschalten.

### Mit Docker bauen (ohne natives Node/Python)

Auf Rechnern ohne passende lokale Toolchain — etwa auf einem Mac mit Apple Silicon —
läuft der Bau komplett in Containern. Einzige Voraussetzung ist Docker (mit Buildx).
Die Befehle stehen im `Makefile` im Repo-Root:

```bash
make build     # Browser-Linux + statische Seite -> site/public/v86/ und site/dist/
make image     # nur das Browser-Linux -> site/public/v86/
make dev       # Astro-Devserver auf http://localhost:4321 (mit Live-Reload)
make preview   # fertige Seite mit nginx auf http://localhost:8000
make test      # Boot-Test des Browser-Linux (image/test-boot.mjs) im Container
make check     # astro check im Container
make clean     # gebaute Artefakte und Docker-Volumes entfernen
```

Die Ausgaben landen an denselben Orten wie beim nativen Bau.
Der Image-Bau läuft als `linux/amd64`, weil `apk.static` und das x86-Rootfs x86_64-Binaries sind;
auf Apple Silicon wird er emuliert (erster Lauf einige Minuten, danach greift der Layer-Cache).
Der Vorschau-Port lässt sich mit `PREVIEW_PORT=…` ändern, falls 8000 belegt ist.
Details stehen in [`../Dockerfile`](../Dockerfile), [`../docker-compose.yml`](../docker-compose.yml)
und [`../Makefile`](../Makefile).

## Aufbau

| Ort | Inhalt |
|---|---|
| `../content/lernen/*.mdx` | Lerneinheiten (Frontmatter: `unit`, `objectives`, `environments`, `bestEnv`, `prerequisites`, `duration`) |
| `../content/questions/<unit>.yaml` | Quizfragen einer Einheit (`type`: `single`, `multiple`, `gap`) |
| `public/prep/<unit>.sh` | Vorbereitungsskript einer Einheit (läuft im Browser-Linux, auf dem Pi und auf eigenem Linux) |
| `src/components/` | Bausteine für die Einheiten: `Task`, `Hint`, `Solution`, `Classroom`, `EnvTabs`, `PrepScript`, `Quiz`, `MarkDone` |
| `src/components/overrides/` | Starlight-Overrides (Kopfzeile, Seitenrahmen, Seitentitel, Head) |
| `src/components/TerminalPanel.astro` | Andockbares Terminal mit v86 |
| `src/lib/store.ts` | Lokaler Zustand im Browser (Umgebung, Fortschritt, Quiz) |
| `src/pages/mein-stand.astro` | Fortschrittsseite mit Druckansicht, Sicherung und Import |

In MDX-Dateien importierst du Komponenten über den Alias `@components/…`. Npm-Pakete lassen sich aus `../content`
nicht direkt importieren, dafür gibt es Re-Exports wie `src/components/starlight.ts`.

## Browser-Linux (v86)

Das Terminal-Panel startet erst auf Klick und braucht in `public/v86/`:

- `libv86.mjs` und `v86.wasm` (kommen aus `npm run prepare:v86`)
- `seabios.bin`, `vgabios.bin`, `bzimage.bin`, `rootfs.cpio.gz` und `config.json` (kommen aus dem Image-Bau)

Das Image ist ein Alpine-Linux (x86) mit GNU-Werkzeugen, `sudo`, `shadow`, `iproute2`, `mandoc` und `vim`. Es entsteht
mit `../image/build.sh` ohne root (siehe `../image/README.md`) und lässt sich mit `node ../image/test-boot.mjs` headless
testen. Fehlt `config.json`, zeigt das Panel einen Hinweis. Rootfs und Kernel lassen sich optional aus S3-kompatiblem
Speicher (RustFS) laden, statt same-origin — Ablauf und Bucketeinstellungen stehen in `../image/README.md`
(`make upload-assets`).

Das Format der `config.json` steht als Typ `TermConfig` in `src/components/TerminalPanel.astro`. Die Konsole läuft über
die serielle Schnittstelle (`console=ttyS0`). Ändert sich das Image, erhöht der Bau `version`, damit alte gespeicherte
Stände verworfen werden.
