# image

Baut das Browser-Linux für das Terminal-Panel: ein Alpine-Linux (x86), das als initramfs im Arbeitsspeicher läuft.
Der Code steht unter GPL-3.0-or-later. Das Image enthält Software unter eigenen Lizenzen, deren Quellen im Alpine-Paketarchiv
(`https://dl-cdn.alpinelinux.org/alpine/`) liegen.

## Bauen

```bash
image/build.sh            # schreibt nach site/public/v86/
node image/test-boot.mjs  # bootet das Ergebnis in Node und prüft einige Befehle
```

Der Bau braucht kein root: `apk.static` installiert im Benutzermodus in ein Verzeichnis, `make_initramfs.py` packt es mit
Besitzer root, und das setuid-Bit für `sudo` und Co. wird danach gesetzt. Benötigt werden `bash`, `curl`, `tar`, `gzip`,
`python3` und Netzzugriff auf den Alpine-Spiegel und `copy.sh` (BIOS-Dateien).

Wichtige Variablen: `ALPINE` (Version, Standard 3.25), `WORK` (Arbeitsordner), `OUT` (Zielordner), `MEMORY_MB` (RAM der VM).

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
