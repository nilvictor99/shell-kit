export const CATALOG = ['dot'];

export function svgMarkup(name = 'dot') {
  if (!CATALOG.includes(name)) return '';
  return '<svg viewBox="0 0 8 8" aria-hidden="true"><circle cx="4" cy="4" r="2"/></svg>';
}
