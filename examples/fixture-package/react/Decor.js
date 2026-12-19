import { svgMarkup } from '../index.js';

export function Decor({ name = 'dot' }) {
  return { __html: svgMarkup(name) };
}
