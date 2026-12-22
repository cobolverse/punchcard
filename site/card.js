// An 80-column card in the IBM 029 keypunch code.

const ROWS = [12, 11, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
export const CODE = { " ": [] };
for (let d = 0; d <= 9; d++) CODE[d] = [d];
[..."ABCDEFGHI"].forEach((c, i) => { CODE[c] = [12, i + 1]; });
[..."JKLMNOPQR"].forEach((c, i) => { CODE[c] = [11, i + 1]; });
[..."STUVWXYZ"].forEach((c, i) => { CODE[c] = [0, i + 2]; });
Object.assign(CODE, {
  "&": [12], "-": [11], "/": [0, 1],
  "¢": [12, 8, 2], ".": [12, 8, 3], "<": [12, 8, 4], "(": [12, 8, 5], "+": [12, 8, 6], "|": [12, 8, 7],
  "!": [11, 8, 2], "$": [11, 8, 3], "*": [11, 8, 4], ")": [11, 8, 5], ";": [11, 8, 6], "¬": [11, 8, 7],
  ",": [0, 8, 3], "%": [0, 8, 4], "_": [0, 8, 5], ">": [0, 8, 6], "?": [0, 8, 7],
  ":": [8, 2], "#": [8, 3], "@": [8, 4], "'": [8, 5], "=": [8, 6], '"': [8, 7],
});

const X = (c) => 22 + c * 8.7 + 4.35, Y = (r) => 36 + ROWS.indexOf(r) * 23;

/** The card as SVG, and the characters the 029 has no key for. */
export function card(line) {
  const text = line.toUpperCase().padEnd(80).slice(0, 80), odd = [];
  let grid = "", print = "", holes = "";
  for (let c = 0; c < 80; c++) for (let d = 0; d <= 9; d++) grid += `<text x="${X(c)}" y="${Y(d) + 3}">${d}</text>`;
  [...text].forEach((ch, c) => {
    if (!CODE[ch]) { odd.push(ch); return; }
    if (ch !== " ") print += `<text x="${X(c)}" y="17">${ch === "&" ? "&amp;" : ch === "<" ? "&lt;" : ch}</text>`;
    for (const r of CODE[ch]) holes += `<rect x="${(X(c) - 2.6).toFixed(2)}" y="${Y(r) - 7}" width="5.2" height="14"/>`;
  });
  return { odd, svg: `<path class="stock" d="M26 0H740V325H0V26Z"/><g class="grid">${grid}</g><g class="print">${print}</g><g class="holes">${holes}</g>` };
}
