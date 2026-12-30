// Gera Farol/Media/Icons.png (atlas 256x128, células de 32 px, ícones de linha brancos); make_media.py converte em TGA.
// Generates the line-icon atlas (white strokes on transparent) that make_media.py turns into Farol/Media/Icons.tga.
const ICONS = [
[
"home",
"<path d=\"M3 10 10 4l7 6\"/><path d=\"M5 9v7h4v-4h2v4h4V9\"/>"
],
[
"start",
"<circle cx=\"10\" cy=\"10\" r=\"7\"/><path d=\"m13 7-2 4-4 2 2-4z\"/>"
],
[
"chars",
"<circle cx=\"7.5\" cy=\"7\" r=\"2.6\"/><path d=\"M2.5 16c.6-3 2.5-4.5 5-4.5s4.4 1.5 5 4.5\"/><circle cx=\"13.5\" cy=\"6.5\" r=\"2.1\"/><path d=\"M14 11c2 .2 3.3 1.6 3.6 4\"/>"
],
[
"profs",
"<path d=\"m4 16 6-6\"/><path d=\"M9 5.5 12.5 3l4.5 4.5-2.5 3.5z\"/><path d=\"M11.5 8.5 7 4\"/>"
],
[
"recipes",
"<path d=\"M4 4h5a2 2 0 0 1 2 2v10a2 2 0 0 0-2-2H4z\"/><path d=\"M16 4h-3a2 2 0 0 0-2 2v10a2 2 0 0 1 2-2h3z\"/>"
],
[
"reps",
"<circle cx=\"10\" cy=\"8\" r=\"4\"/><path d=\"m7.5 11.5-1.5 5 4-2 4 2-1.5-5\"/>"
],
[
"timeline",
"<path d=\"M3 16h14\"/><path d=\"m4 13 4-4 3 3 5-6\"/>"
],
[
"goals",
"<circle cx=\"10\" cy=\"10\" r=\"7\"/><circle cx=\"10\" cy=\"10\" r=\"3.5\"/><circle cx=\"10\" cy=\"10\" r=\".6\" fill=\"currentColor\"/>"
],
[
"quests",
"<path d=\"M6 3h8v14l-4-3-4 3z\"/><path d=\"M8.5 7h3\"/>"
],
[
"dungeons",
"<circle cx=\"7\" cy=\"10\" r=\"3.2\"/><path d=\"M10.2 10H17v3\"/><path d=\"M14 10v2.5\"/>"
],
[
"combat",
"<path d=\"m4 4 9 9\"/><path d=\"m16 4-9 9\"/><path d=\"m4 16 2-2\"/><path d=\"m16 16-2-2\"/>"
],
[
"where",
"<circle cx=\"9\" cy=\"9\" r=\"5\"/><path d=\"m13 13 4 4\"/>"
],
[
"kept",
"<path d=\"M3.5 7 10 4l6.5 3v7L10 17l-6.5-3z\"/><path d=\"M3.5 7 10 10l6.5-3\"/><path d=\"M10 10v7\"/>"
],
[
"loot",
"<path d=\"M5 8h10l-1 8H6z\"/><path d=\"M7.5 8V6.5a2.5 2.5 0 0 1 5 0V8\"/>"
],
[
"mail",
"<rect x=\"3\" y=\"5\" width=\"14\" height=\"10\" rx=\"1.5\"/><path d=\"m3.5 6 6.5 5 6.5-5\"/>"
],
[
"tasks",
"<path d=\"m4 6 1.5 1.5L8 5\"/><path d=\"M10.5 6.5H16\"/><path d=\"m4 12 1.5 1.5L8 11\"/><path d=\"M10.5 12.5H16\"/>"
],
[
"notes",
"<path d=\"M5 3h7l3 3v11H5z\"/><path d=\"M8 9h5M8 12h5\"/>"
],
[
"alarms",
"<circle cx=\"10\" cy=\"11\" r=\"5.5\"/><path d=\"M10 8.5V11l2 1.5\"/><path d=\"m4 5 2-2M16 5l-2-2\"/>"
],
[
"warnings",
"<path d=\"M6 13V9a4 4 0 0 1 8 0v4l1.5 2h-11z\"/><path d=\"M8.5 17h3\"/>"
],
[
"settings",
"<circle cx=\"10\" cy=\"10\" r=\"2.5\"/><path d=\"M10 3v2M10 15v2M3 10h2M15 10h2M5 5l1.4 1.4M13.6 13.6 15 15M5 15l1.4-1.4M13.6 6.4 15 5\"/>"
],
[
"clock",
"<circle cx=\"10\" cy=\"10\" r=\"7\"/><path d=\"M10 6v4l3 2\"/>"
],
[
"coin",
"<circle cx=\"10\" cy=\"10\" r=\"6.5\"/><path d=\"M10 6.5v7M8 8.3c0-1 4-1 4 .2s-4 1-4 2.6 4 1.3 4 .3\"/>"
],
[
"spark",
"<path d=\"M10 3v4M10 13v4M3 10h4M13 10h4\"/>"
],
[
"perf",
"<path d=\"M4.5 15a7 7 0 1 1 11 0\"/><path d=\"m10 11 3.5-3.5\"/><circle cx=\"10\" cy=\"11\" r=\"1\"/>"
]
];
const { chromium } = require('playwright'); const path = require('path');
(async () => {
  const cells = ICONS.map(([k, p], i) => `<svg style="position:absolute;left:${(i % 8) * 32 + 2}px;top:${Math.floor(i / 8) * 32 + 2}px" width="28" height="28" viewBox="0 0 20 20" fill="none" stroke="#fff" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" color="#fff">${p}</svg>`).join('');
  const b = await chromium.launch(); const pg = await b.newPage({ viewport: { width: 256, height: 128 }, deviceScaleFactor: 1 });
  await pg.setContent(`<html><body style="margin:0;background:transparent">${cells}</body></html>`);
  await pg.screenshot({ path: path.join(__dirname, 'Icons.png'), omitBackground: true, clip: { x: 0, y: 0, width: 256, height: 128 } });
  await b.close(); console.log(ICONS.map(i => i[0]).join(' '));
})();
