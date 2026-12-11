# image

Baut das Browser-Linux für das Terminal-Panel: ein Alpine-Linux (x86), das als initramfs im Arbeitsspeicher läuft.
Der Code steht unter GPL-3.0-or-later. Das Image enthält Software unter eigenen Lizenzen, deren Quellen im Alpine-Paketarchiv
(`https://dl-cdn.alpinelinux.org/alpine/`) liegen.

## Bauen

```bash
image/build.sh            # schreibt nach site/public/v86/
node image/test-boot.mjs  # bootet das Ergebnis in Node und prüft einige Befehle
```

Auf macOS (Apple Silicon) läuft der Bau nativ nicht: `apk.static` ist eine x86_64-Linuxbinary
und macOS liefert kein GNU-Bash 4. Stattdessen baut `make image` im Repo-Root dasselbe in einem
`linux/amd64`-Container (emuliert, siehe `../Dockerfile`); `make test` fährt dort auch den Boot-Test.

Der Bau braucht kein root: `apk.static` installiert im Benutzermodus in ein Verzeichnis, `make_initramfs.py` packt es mit
Besitzer root, und das setuid-Bit für `sudo` und Co. wird danach gesetzt. Benötigt werden `bash`, `curl`, `tar`, `gzip`,
`python3` und Netzzugriff auf den Alpine-Spiegel und `copy.sh` (BIOS-Dateien).

Wichtige Variablen: `ALPINE` (Version, Standard 3.25), `WORK` (Arbeitsordner), `OUT` (Zielordner), `MEMORY_MB` (RAM der VM).

## Optional: Rootfs und Kernel über S3/RustFS ausliefern

Das Rootfs ist mit ~33 MiB die mit Abstand größte Datei — beim Start des Terminals lädt sie
jeder Browser einmal. Statt sie vom Webserver auszuliefern, kann sie (ebenso wie der Kernel)
in S3-kompatiblen Speicher (z. B. RustFS im Homelab) liegen; die Seite selbst bleibt, wo sie ist.
Vor den RustFS-Endpunkt gehört eine eigene, über Cloudflare proxiete Hostname (z. B. `s3.example.com`),
damit der Edge die Dateien cached — mit aktiviertem Tiered Cache (Smart, im Free-Plan enthalten)
läuft die Datei pro Cache-Fenster praktisch einmal über den Hausanschluss, nicht pro Lernendem.
In Cloudflare zusätzlich eine Cache-Regel für diese Hostname/Pfad (Eligible for cache, Edge-TTL
aus dem Origin-Header) und für `/v86/*.json` auf der Site-Hostname nichts Besonderes: `config.json`
wird vom Panel schon mit `cache: 'no-cache'` geladen.

Einstellungen am Bucket (einmalig):

- Public-Read-Policy nur für das Asset-Präfix, z. B. `arn:aws:s3:::le-easy-assets/le-easy/*`
  (`s3:GetObject`, Principal `*`), kein Listing (`s3:ListBucket` nicht erlauben), RustFS-Console
  **nicht** öffentlich machen.
- CORS nur für die Site-Origin, z. B. per Umgebungsvariable
  `RUSTFS_CORS_ALLOWED_ORIGINS="https://le-easy.example.com"` (explizit setzen, nicht den
  permissiven Default) oder per `PutBucketCors` mit `GET`/`HEAD`, `AllowedHeaders: ["*"]`.

Ablauf (vom Repo-Root, `aws`-CLI mit Bucket-Credentials auf dem Deploy-Rechner):

```bash
make build   # baut Image + Seite -> site/public/v86/, site/dist/
RUSTFS_ENDPOINT=https://s3.example.com RUSTFS_BUCKET=le-easy-assets \
ASSET_PUBLIC_BASE=https://s3.example.com/le-easy-assets \
make upload-assets
```

`upload-assets.sh` lädt Rootfs und Kernel unter `le-easy/<version>/…` mit
`Cache-Control: public, max-age=31536000, immutable` hoch (die Version steht in der `config.json`)
und schreibt die vollen URLs in `site/dist/v86/config.json`. Die lokale
`site/public/v86/config.json` mit relativen Namen bleibt unverändert, der Boot-Test läuft weiter lokal.
Das Panel akzeptiert in allen Asset-Feldern volle `http(s)`-URLs; `v86.wasm`/`libv86.mjs` bleiben same-origin.

Für die Auslieferung über das nginx-Image wird dieselbe Umschreibung im Build gesetzt:

```bash
ASSET_PUBLIC_BASE=https://s3.example.com/le-easy-assets docker compose up --build serve
```

(Mit `DRY_RUN=1` zeigt `make upload-assets` nur die `aws`-Befehle und patcht die `dist/`-Config.)

## Inhalt

| Datei | Zweck |
|---|---|
| `packages.txt` | Pakete im Image. Es gibt kein Netz in der VM, alles Nötige muss hier stehen. |
| `overlay/` | Dateien, die ins Image kopiert werden (`inittab`, Startskript, Profil, `sudoers`) |
| `make_initramfs.py` | Packt das Rootfs als cpio.gz mit uid/gid 0 |
| `test-boot.mjs` | Boot-Test mit v86 in Node |

Benutzer: `lerner` (Anmeldung automatisch, `sudo` ohne Passwort). Root hat kein Passwort.

## Netzwerk

Das Image hat eine emulierte NE2000-Karte (`eth0`). Die Module `8390`, `ne2k-pci` und `af_packet` werden beim Start geladen
(`overlay/etc/le-sysinit.sh`), `depmod` erzeugt vorher den Modulindex. Die Adresse kommt per DHCP vom virtuellen Router von v86
(`relayUrl: "fetch"` in `config.json`):

- Adresse `192.168.86.100/24`, Gateway und DNS `192.168.86.1`
- Der Router beantwortet `ping` an **jede** Adresse, auch an solche, die es nicht gibt (`10.99.99.99`, `8.8.8.8`)
- Namen werden zu Platzhalteradressen aus `192.168.87.x` aufgelöst
- HTTP (Port 80) läuft über `fetch` des Browsers und klappt nur bei Servern, die CORS erlauben. HTTPS geht nicht
  (`Connection refused`), deshalb kann `apk` keine Pakete laden
- Es gibt keine anderen Rechner im Netz

Für die Netzwerk-Einheit ist außerdem das Modul `dummy` dabei. `overlay/etc/modprobe.d/dummy.conf` setzt
`numdummies=0`, damit `sudo ip link add dummy0 type dummy` nicht an einer schon angelegten `dummy0` scheitert.
`ifupdown-ng` kann mit `link-type dummy` eine Übungs-Schnittstelle aus `/etc/network/interfaces` starten.
