// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import { fileURLToPath } from 'node:url';

// Working title. The final project name is still open (see docs/konzept.md).
const TITLE = 'Linux Easy';

export default defineConfig({
  // Internal URLs without trailing slash everywhere (links, sitemap, print views).
  trailingSlash: 'never',
  vite: {
    resolve: {
      // lets the MDX content in ../content import components without brittle relative paths
      alias: { '@components': fileURLToPath(new URL('./src/components', import.meta.url)) },
    },
  },
  integrations: [
    starlight({
      title: TITLE,
      logo: {
        light: './src/assets/logo-light.svg',
        dark: './src/assets/logo-dark.svg',
        alt: '',
      },
      favicon: '/images/icon-filled.svg',
      head: [
        // iOS/Home-Bildschirm-Icon: Apple unterstützt dafür kein SVG, daher das PNG.
        { tag: 'link', attrs: { rel: 'apple-touch-icon', href: '/images/apple-touch-icon.png' } },
      ],
      defaultLocale: 'root',
      locales: { root: { label: 'Deutsch', lang: 'de' } },
      description:
        'Linux lernen mit realistischen Szenarien: im Unterricht oder im Selbststudium, mit Terminal im Browser.',
      customCss: [
        // JetBrains Mono (SIL OFL 1.1), self-hosted, only the latin subset (includes German umlauts)
        '@fontsource/jetbrains-mono/latin-400.css',
        '@fontsource/jetbrains-mono/latin-700.css',
        './src/styles/custom.css',
      ],
      components: {
        // Environment switch next to the theme switch in the header
        ThemeSelect: './src/components/overrides/ThemeSelect.astro',
        // ClientRouter (page transitions) and early environment detection
        Head: './src/components/overrides/Head.astro',
        // The terminal panel is mounted here so it survives page navigation
        PageFrame: './src/components/overrides/PageFrame.astro',
        // Unit meta box (objectives, environments, prerequisites) before the content
        PageTitle: './src/components/overrides/PageTitle.astro',
        // Licence note (content CC, code GPL) at the bottom of every page
        Footer: './src/components/overrides/Footer.astro',
      },
      sidebar: [
        { label: 'Start', link: '/' },
        {
          label: 'Lernpfad',
          items: [
            { label: 'Distributionen und Open Source', slug: 'lernen/distributionen' },
            { label: 'Linux-Desktop und Privatsphäre', slug: 'lernen/iuk-kenntnisse' },
            { label: 'Erste Kommandos', slug: 'lernen/erste-kommandos' },
            { label: 'Dateien und Verzeichnisse', slug: 'lernen/dateien-verzeichnisse' },
            { label: 'Archivierung', slug: 'lernen/archivierung' },
            { label: 'Dateien finden', slug: 'lernen/finden' },
            { label: 'Reguläre Ausdrücke', slug: 'lernen/regulaere-ausdruecke' },
            { label: 'Skripting', slug: 'lernen/skripting' },
            { label: 'Mit vim arbeiten', slug: 'lernen/vi-editor' },
            { label: 'Linux installieren', slug: 'lernen/linux-installieren' },
            { label: 'Hardware und Linux', slug: 'lernen/hardware' },
            { label: 'Prozesse, Speicher und Logs', slug: 'lernen/prozesse' },
            { label: 'Netzwerk-Schnittstellen', slug: 'lernen/netzwerk' },
            { label: 'Fernzugriff mit SSH', slug: 'lernen/ssh-fernzugriff' },
            { label: 'Benutzer und Gruppen', slug: 'lernen/benutzer' },
            { label: 'Rechteverwaltung', slug: 'lernen/rechteverwaltung' },
            { label: 'Besondere Verzeichnisse', slug: 'lernen/besondere-verzeichnisse' },
          ],
        },
        { label: 'Mein Stand', link: '/mein-stand' },
        { label: 'Probeprüfung', link: '/probepruefung' },
        { label: 'Für Lehrkräfte', link: '/lehrkraefte' },
        { label: 'Über das Projekt', slug: 'ueber' },
      ],
      editLink: {
        // TODO: check the repo URL once the project name is decided
        baseUrl: 'https://github.com/lucakiebel/le-easy.de/edit/relaunch/content/',
      },
    }),
  ],
});
