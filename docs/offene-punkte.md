# Offene Punkte

Stand: 2026-12-12, Branch `relaunch`. Die Entscheidungen stehen in [konzept.md](konzept.md), diese Liste hält fest, was
noch zu tun ist.

## Etappe 1 abschließen

- [x] **Quiz, Fortschritt und „Mein Stand“ im Browser durchgeklickt (2026-12-12):** Gap-Frage beantwortet
      und Auswertung mit Erklärung geprüft, „Erledigt“ markiert (localStorage/Store geprüft), „Mein Stand“
      zeigt Einheit mit Datum und Erledigt-Status; Export-/Import-/Druck-Buttons vorhanden (Datei-Flow
      in dieser Runde nicht separat geklickt).
- [x] **Snapshot komprimieren:** Snapshots werden gzip-komprimiert als Blob in IndexedDB gespeichert
      (gemessen 187 MiB roh → 54 MiB gzip; `save_state()` selbst dauert nur ~0,1 s, der IndexedDB-Write
      ist der teure Teil). Ältere unkomprimierte Stände werden weiter geladen, ohne `CompressionStream`
      wird roh gespeichert.
- [x] **Lizenzdateien:** `LICENSE` (GPL-3.0, Code in `site/` und `image/`) und `content/LICENSE`
      (CC BY-NC-SA 4.0, Inhalte und `docs/`) liegen im Repo; Hinweis auf die Schriftlizenz
      (JetBrains Mono, SIL OFL 1.1) steht auf der Über-Seite.
- [ ] **Zwischenstand vorstellen**, wie im Konzept vorgesehen.

## Technik

- [x] **GitHub Action `.github/workflows/image.yml`:** läuft erfolgreich (Push-Runs auf `relaunch`,
      u. a. am 2026-12-11). Die Deploy-Pipeline (`.github/workflows/deploy.yml`) läuft ebenfalls.
- [ ] **Browser-Tests ins Repo übernehmen:** Die Playwright-Tests für Terminal, Scrollen, Fokus, Startzustand und Umlaute
      liefen bisher nur aus einem temporären Ordner. Sie gehören z. B. nach `site/tests/`. Der Boot-Test des Images
      (`image/test-boot.mjs`) ist schon im Repo.
- [x] **Scrollgeschwindigkeit an echten Geräten geprüft (2026-12-12):** Auf dem MacBook in Brave fühlt
      sich das Terminal-Scrolling natürlich an; `PIXELS_PER_LINE` (20) in `TerminalPanel.astro` bleibt wie
      abgestimmt (Mac-Trackpad war der abgestimmte Fall; Mausrad/Windows nicht separat geprüft).
- [x] **apple-touch-icon** als PNG (`site/public/images/apple-touch-icon.png`, 180×180) ist angelegt
      und in der Starlight-Head-Konfiguration verlinkt (SVG wird von Apple dort nicht unterstützt).
- [ ] Optional: Überschriften `h2` und `h3` in JetBrains Mono setzen, der Fließtext bleibt in der Systemschrift.

Hinweis: Das Image des Browser-Linux liegt nicht im Git (`site/public/v86/` ist ignoriert). Auf einem neuen Rechner baut
es `image/build.sh`, danach `npm run prepare:v86` in `site/`. Das Verhalten des virtuellen Netzes steht in
[image/README.md](../image/README.md).

## Inhalt

- [x] **LPI-Lernziele verifiziert (2026-12-12):** Es sind 19 Teilziele (nicht 18). Die aktuelle Prüfung ist
      Version 2.0 (010-200, Topics 011 bis 015, Gewichte summieren sich auf 40) — Frontmatter-Tags migriert,
      Probeprüfung gewichtet nach den offiziellen Weights. Inhaltliche Lücken in 2.0 geschlossen: for-Schleifen,
      systemctl, IPv6 und Redirection ergänzt sowie die neuen Einheiten Linux installieren (014.1) und
      Fernzugriff mit SSH (015.1, inkl. openssh im Browser-Image; VM-RAM dafür auf 512 MB erhöht).

## Aus dem Konzept

- [ ] Projektname (Arbeitstitel „Linux Easy“), davon abhängig Domain und Projekt-Mailadresse
- [x] Weg des Deployments ins Homelab: Pull-Modell per Docker Compose — GitHub Actions baut und
      lädt nach S3/RustFS, ein Puller-Sidecar im Homelab zieht Releases in ein Volume, nginx
      serviert es (siehe [deploy/README.md](../deploy/README.md))
- [x] Umfang des Fragenpools für die Probeprüfung: 123 Fragen aus allen Einheiten, Auswahl nach den
      offiziellen Gewichten (Summe 40); Erweiterung bei Bedarf offen
- [ ] Tag `legacy-2020` auf `master` (`d5d3aef`) über das GitHub-Release anlegen. Lokal gibt es bisher nur das Tag
      `legacy` auf demselben Commit.
- [x] Etappe 2 (Inhalte): alle Einheiten geschrieben und in Sidebar/Startseite eingehängt — 17 Einheiten
      (inkl. neuer 5.4 „Besondere Verzeichnisse", Installation 014.1 und SSH 015.1 sowie erweitertem 4.3
      mit /proc, Logs und dmesg) plus Probeprüfung (40 Fragen, 60 Minuten, `content/probepruefung.mdx`)
- [x] Etappe 2 (Rest): Lehrkräfte-Bereich (`content/lehrkraefte.mdx` mit Übersichtstabelle),
      PDFs pro Einheit + Lösungen aus der Pipeline (`scripts/make-pdfs.mjs`, Headless-Chrome/CDP),
      Offline-Paket als ZIP im Bucket (`releases/le-easy-offline-latest.zip`, `make offline-package`)
- [ ] Etappe 3: Domain, Deployment, Impressum und Datenschutz, Wechsel des Hauptzweigs

Entschieden seit dem Konzept: Das Browser-Linux basiert auf **Alpine Linux** (x86), siehe [image/README.md](../image/README.md).
