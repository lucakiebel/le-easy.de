/**
 * Build-time helper: turns a plain string with `inline code` into safe HTML.
 * Everything is escaped first, only backtick spans become <code>.
 */
export function formatInline(text: string): string {
  const escaped = text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
  return escaped.replace(/`([^`]+)`/g, '<code>$1</code>');
}
