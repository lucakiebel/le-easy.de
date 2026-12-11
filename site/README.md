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
- `seabios.bin` und `vgabios.bin` (BIOS-Dateien, nicht im npm-Paket enthalten)
- ein Linux-Image und eine `config.json`

Fehlt `config.json`, zeigt das Panel einen Hinweis. Das Format der Datei steht als Typ `TermConfig` in
`src/components/TerminalPanel.astro`. Ein Beispiel:

```json
{
  "version": "2026-12-01",
  "memoryMb": 128,
  "bios": "seabios.bin",
  "vgaBios": "vgabios.bin",
  "bzimage": "bzimage.bin",
  "initrd": "rootfs.cpio.gz",
  "cmdline": "console=ttyS0 quiet",
  "readyPattern": "[#$] $"
}
```

Die Konsole läuft über die serielle Schnittstelle (`console=ttyS0`). Ändert sich das Image, muss `version` erhöht werden,
damit alte gespeicherte Stände verworfen werden. Welche Distribution das Image bekommt, ist noch offen
(siehe `../docs/konzept.md`).
