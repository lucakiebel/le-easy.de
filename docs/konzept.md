# Konzept: Neugestaltung von Linux Essentials Easy

Stand: 2026-12-11. Ergebnis einer Grilling-Session. Die Entscheidungen sind getroffen, aber noch nicht umgesetzt.

## Ausgangslage

Die alte Seite (le-easy.de, letzter Commit 2020, Fassung im Tag `legacy-2020`):

- Frameset aus der Zeit um 2012 mit vier Bereichen: Home, WebQuests, Lehrplan-Integration und Impressum.
- 15 WebQuests mit jeweils 7 HTML-Seiten (Einleitung, Thema, Aufgabe, Vorgehen, Materialien, Präsentation, Evaluation). Jede WebQuest gibt es auch als ZIP.
- Die Aufgaben sind für den Unterricht geschrieben: Partnerarbeit, Präsentation vor anderen Gruppen, Evaluationsbogen von der Lehrkraft. Lösungen und Hilfen für das Selbstlernen fehlen.
- Die Aufgaben setzen ein echtes Linux mit root-Zugang voraus. Im Unterricht waren das landesfinanzierte Raspberry Pis.
- Lehrplan-Integration: 3 PDFs zu NRW-Bildungsgängen (ITA AHR/FHR, FISI und IT-Systemelektronik), inzwischen veraltet.
- Autoren: Kolja Strauss (IBL, FH Münster) und Klaus Suthe (Hans-Böckler-Berufskolleg Münster). Lizenz: CC BY-NC-SA 3.0 Unported.
- Fremdmaterial, das nicht unter dieser Lizenz steht: Logos von LPI, HBBK und IBL, ein WDR-Zeitzeichen als MP3 und Datenblätter als PDF.
- Piwik-Tracking mit Cookies, ohne Einwilligung.

### Alte WebQuests und LPI-Lernziele

Die Lernziele stammen aus LE 010-160 (Version 1.6). Die Zuordnung wurde am 12.12.2026 gegen die offizielle Objectives-Seite geprüft; die aktuelle Prüfung ist Version 2.0 (010-200) mit den Themen 011 bis 015 und 19 Teilzielen, auf die diese Fassung jetzt ausgerichtet ist.

| Thema (alt/neu) | Einheit | Lernziele (v2.0) |
|---|---|---|
| Distributionen | distributionen | 011.1 |
| Open-Source-Anwendungen | distributionen (Aufgabe 5) | 011.2 |
| Lizenzen und Freiheit | distributionen (Aufgabe 4) | 011.3 |
| IuK-Kenntnisse | iuk-kenntnisse | 011.4 |
| Erste Kommandos | erste-kommandos | 012.1, 012.2 (sudo/su berührt 015.1) |
| Dateien und Verzeichnisse | dateien-verzeichnisse | 012.3, 012.4 (Symlinks berührt 015.4) |
| Archivierung | archivierung | 013.1 |
| Finden | finden | 012.3, 013.2 |
| Reguläre Ausdrücke | regulaere-ausdruecke | 013.2 |
| Skripting | skripting | 013.3 |
| vi-Editor | vi-editor | 013.3 |
| Installation (neu) | linux-installieren | 014.1 |
| Hardware | hardware | 014.2 |
| Prozesse und Speicher | prozesse | 014.3 |
| Network Interfaces | netzwerk | 014.4 |
| SSH (neu) | ssh-fernzugriff | 015.1 |
| Benutzer und Gruppen | benutzer | 015.2 |
| Rechteverwaltung | rechteverwaltung | 015.3 |
| Besondere Verzeichnisse (neu) | besondere-verzeichnisse | 015.4 (berührt 014.2, 014.3) |

Die damaligen Lücken sind geschlossen: 5.4 (Special Directories and Files) ist eine eigene Einheit, 4.3 deckt Prozesse, Speicher, `/proc` und Logs ab. Neu hinzu kamen Installation (014.1) und SSH (015.1), die in der alten Sammlung keine WebQuest hatten. Die Gewichte der Teilziele (Summe 40) steuern die Fragenverteilung der Probeprüfung.

## Entscheidungen

### Zielgruppe und Didaktik

- **Zielgruppe:** Die Seite dient dem Unterricht mit Lehrkraft und dem Selbstlernen gleichermaßen. Jede Einheit muss auch ohne Lehrkraft funktionieren.
- **Umfang v1:** Alle 19 Teilziele der aktuellen Linux-Essentials-Prüfung (010-200, Version 2.0) werden abgedeckt. Die 15 alten Einheiten werden überarbeitet, mit aktuellen Befehlen und Texten, die auch für das Selbstlernen taugen. Für die Lücken kommen neue Einheiten dazu.
- **Aufbau einer Einheit:** eine Seite pro Einheit.
  - Der WebQuest-Kern bleibt: ein realistisches Szenario, die Schritte und das Material bzw. eine Befehlsübersicht.
  - Ein Kasten „Im Unterricht“ nennt Dauer, Sozialform, Präsentation und Evaluation.
  - Für das Selbstlernen kommen Hinweise zum Aufklappen dazu und am Ende ein Quiz.
  - Jede Einheit ist mit ihrem Lernziel und den passenden Umgebungen gekennzeichnet.
- **Lösungen:** Lösungen sind offen zugänglich, aber gestuft: erst die Hinweise, dann die volle Lösung per bewusstem Klick. Im Lehrkräfte-Bereich stehen alle Lösungen gesammelt, mit Erwartungshorizont. Eine Sperre nur für Lehrkräfte ließe sich ohne Konten ohnehin nicht durchsetzen, und die Lizenz erlaubt die freie Weitergabe.
- **Quiz:**
  - Pro Einheit 5–10 Fragen im Format der LPI-Prüfung: Multiple Choice mit einer oder mehreren richtigen Antworten, dazu Lückenfragen.
  - Jede Antwort bekommt eine Erklärung.
  - Dazu kommt eine Probeprüfung: 40 zufällige Fragen, gewichtet wie die Lernziele, mit 60-Minuten-Timer.
  - Die Fragen liegen als Daten im Repo. Alle sind selbst geschrieben; echte LPI-Fragen werden nicht übernommen.
- **Ergebnisse:** Ergebnisse bleiben im Browser, es gibt weder Konten noch einen Server. Zwei Exporte sind vorgesehen:
  - eine Druck- bzw. PDF-Ansicht „Mein Stand“ als Lern-Nachweis. Sie ist ausdrücklich als nicht fälschungssicher gekennzeichnet und nicht für Noten gedacht.
  - eine Sicherungsdatei, mit der man den Fortschritt auf ein anderes Gerät mitnimmt.
- **Navigation:** Hauptnavigation ist ein empfohlener Lernpfad. Jede Einheit nennt, was vorher hilfreich ist. Eine zweite Sicht ordnet die Einheiten nach LPI-Topics 1–5 und zeigt deren Gewichtung.
- **Sprache:** nur Deutsch. Lernende werden geduzt, Lehrkräfte sowie Impressum und Datenschutz siezen.

### Linux-Umgebung

- **Drei Umgebungen:**
  - Raspberry Pi: die Hauptumgebung im Unterricht
  - eigenes Linux: VM, WSL oder Live-USB
  - Browser-Linux mit v86
- **Systemwahl:** Ein Umschalter in der Kopfzeile wählt die Umgebung aus, ohne Frage beim ersten Besuch. Standard ist das Browser-Linux, die Wahl wird lokal gespeichert. Nur die Stellen, die sich je Umgebung unterscheiden, erscheinen als synchronisierte Tabs, etwa Setup, Netzwerk, Hardware oder Herunterfahren. Funktioniert etwas in einer Umgebung nicht, steht dort ein Hinweis mit Alternative, z. B. „`shutdown` beendet das Browser-Linux“. Hardware (4.2) und Netzwerk (4.4) sind als „am besten auf dem Pi“ markiert.
- **Warum v86 statt WebVM/CheerpX:** v86 ist Open Source (BSD-2) und lässt sich selbst hosten und ins Offline-Paket packen. CheerpX ist proprietär, wird über ein CDN geladen, und seine Lizenzbedingungen für Schulen sind ungeklärt. Den Preis zahlt v86 mit Tempo und einer kleineren Distribution.
- **Terminal-Panel:** Das Panel lässt sich andocken, auf breiten Bildschirmen rechts, auf schmalen unten. Das Linux startet erst auf Klick und läuft beim Seitenwechsel weiter.
- **Zustand:**
  - Der Zustand wird automatisch als Snapshot im Browser gespeichert.
  - Ein Knopf „Zurücksetzen“ stellt ein frisches System her.
  - Für jede Einheit lässt sich ein eigener Startzustand laden.
- **Vorbereitungsskripte:** Für jede Einheit gibt es ein Skript im Repo. Es erzeugt den Startzustand für v86 und läuft auch auf dem Pi und auf eigenem Linux, als Einzeiler. Sein Inhalt ist auf der Seite einsehbar. Es legt nur Dateien im Home an und braucht kein root.
- **Nicht in v1:** ein zentraler Schul-Server für VMs. Die Inhalte bleiben umgebungsneutral, damit er später dazukommen kann.

### Lehrkräfte-Bereich

- Lösungen und Erwartungshorizont
- Zuordnung zu den Lernfeldern der KMK-Rahmenlehrpläne für die IT-Ausbildungsberufe. Sie gilt bundesweit; Zuordnungen für einzelne Länder kommen später als Beiträge.
- Setup für Raspberry Pi und die anderen Umgebungen
- Vorschlag für die Reihenfolge, Umfang über ein Halbjahr, Organisation der LPI-Prüfung
- Download-Paket:
  - die komplette Seite als Offline-ZIP. Das Browser-Linux braucht dafür einen Webserver (Schulserver oder `python3 -m http.server`), weil es über `file://` nicht läuft.
  - ein PDF pro Einheit, die Lösungen separat
  - Ein Export für Moodle oder andere Lernplattformen kommt erst später.

### Technik und Gestaltung

- **Stack:** Astro mit Starlight. Die Seite ist statisch und baut zu reinem HTML. Inhalte liegen als Markdown/MDX vor, die Volltextsuche (Pagefind) funktioniert auch offline. Interaktive Teile sind einzelne Komponenten: Hinweise, Quiz, Fortschritt, Terminal.
- **Geräte:** Desktop, Laptop und der Browser auf dem Pi haben Vorrang. Die Seite muss deshalb schlank genug für den Pi bleiben. Tablets sind voll nutzbar. Auf dem Handy kann man lesen und das Quiz machen; beim Terminal steht der Hinweis „besser mit Tastatur“.
- **Gestaltung:** Starlight mit eigener Farbwelt und eigenem Logo, als Akzent ein Terminal-Stil (Monospace, Prompt-Motiv). Hell- und Dunkelmodus, keine Stockfotos, einheitliche kleine Illustrationen. LPI-Logos werden nicht verwendet.

### Recht und Betrieb

- **Inhalte:** Die neue Fassung ist eine Bearbeitung der Originale und steht unter CC BY-NC-SA 4.0. Lizenz 3.0 erlaubt dieses Upgrade, weil die Lizenzelemente gleich bleiben. Kolja Strauss und Klaus Suthe werden als Autoren der Originale genannt, die Änderungen sind kenntlich gemacht. Fremdmaterial wird ersetzt.
- **Code:** GPL-3.0-or-later. Inhalte und Code liegen in getrennten Ordnern, jeweils mit eigener LICENSE-Datei. Die Quellen der GPL-Software im v86-Image werden verlinkt.
- **Name:** Ein neuer Name ohne „Linux Essentials“ im Titel ist entschieden, der Name selbst noch offen. Die Über-Seite nennt die Herkunft aus „Linux Essentials Easy“. Ein Hinweis macht klar, dass das Projekt kein Angebot des LPI ist.
- **Repo:** Dieses Repo wird weitergeführt. Der Neubau entsteht auf dem Branch `relaunch`. Beim Wechsel wird die alte Fassung als `legacy-2020` getaggt und aus dem Hauptzweig entfernt.
- **Beiträge:** über Pull Requests und Issues, auf jeder Seite ein Link „Seite bearbeiten / Fehler melden“, dazu eine Mailadresse für alle ohne Git.
- **Hosting:** vorerst im Homelab des Maintainers. GitHub Actions baut die Seite und lädt sie nach S3 (RustFS); ein Puller-Container im Homelab zieht neue Releases selbst (siehe `deploy/README.md`) — die CI braucht keinen Zugriff auf den Server und das Homelab keine eingehenden Ports. Weil kein externer Hoster beteiligt ist, braucht es keinen Vertrag zur Auftragsverarbeitung, und die Server-Logs bleiben in eigener Hand. GitHub Pages höchstens als Vorschau.
- **Statistik:** kein Tracking-Skript, nur eine anonymisierte Auswertung der Server-Logs, ohne Cookie-Banner.
- **Anbieter:** vorerst privat der Maintainer, mit Impressum nach DDG/MStV und einer Datenschutzerklärung. Eine spätere Übernahme durch das HBBK ist denkbar.
- **Vorstellung:** Vor dem Launch wird der Stand den Originalautoren vorgestellt.

## Etappen

1. **Gerüst und Pilot**
   - Starlight, Systemwahl, Terminal-Panel mit v86, Quiz, Fortschritt und Export
   - drei Pilot-Einheiten:
     - „Dateien und Verzeichnisse“ (viel Terminal)
     - „Distributionen/Open Source“ (Theorie)
     - „Netzwerk“ (Pi-spezifisch, zeigt die Grenzen von v86)
   - anschließend Vorstellung als Zwischenstand
2. **Ausbau:** restliche Einheiten und die neuen Einheiten für 4.3 und 5.4, Probeprüfung, Lehrkräfte-Bereich, Offline-Paket und PDFs.
3. **Launch:** Name, Domain, Deployment ins Homelab, Impressum und Datenschutz, Tag `legacy-2020`, Wechsel des Hauptzweigs.

## Offen

Die laufende Aufgabenliste steht in [offene-punkte.md](offene-punkte.md).

- Projektname, und davon abhängig die Domain und die Projekt-Mailadresse
- ~~Weg des Deployments ins Homelab~~ entschieden: Pull-Modell per Docker Compose — GitHub Actions baut und lädt nach S3/RustFS, ein Puller-Sidecar im Homelab versorgt den nginx-Container (siehe `deploy/README.md`)
- ~~LPI-Lernziele gegen die Originalseite prüfen~~ erledigt (12.12.2026): 19 Teilziele statt 18; Migration auf die aktuelle Version 2.0 (010-200) inklusive offizieller Gewichtung in der Probeprüfung. Inhaltliche Lücken (SSH 015.1, Installation 014.1, for-Schleifen, systemctl, IPv6) werden als eigene Abschnitte/Einheiten ergänzt.
- ~~Distribution für das v86-Image (Alpine, Buildroot oder 32-bit Debian), abgewogen nach Größe und Tempo~~ entschieden: Alpine Linux
- Umfang des Fragenpools für die Probeprüfung
