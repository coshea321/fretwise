// Lesson and chord data checks: chord boxes are well formed, and every lesson points
// at chords, strum patterns and tabs that exist. Run by checks.sh; exits 1 on a problem.
const html = require("fs").readFileSync(process.argv[2] || "index.html", "utf8");
// The data block runs from "const CH=" to the audio section.
const a = html.indexOf("const CH="), z = html.indexOf("/* ---------- audio");
if (a < 0 || z < a) { console.log('data block not found (expected "const CH=" ... "/* ---------- audio")'); process.exit(1); }
const { CH, PATS, L } = new Function(html.slice(a, z) + "\nreturn {CH, PATS, L};")();
const views = new Set([...html.matchAll(/data-v="([a-z]+)"/g)].map(m => m[1]));
const bad = [];
for (const [k, c] of Object.entries(CH)) {
  const at = `chord ${k}`;
  if (!c.n) bad.push(`${at} has no name`);
  if (![1, 2, 3].includes(c.lv)) bad.push(`${at}: level ${c.lv} (1, 2 or 3)`);
  if (c.f?.length !== 6 || c.g?.length !== 6) { bad.push(`${at}: f and g need 6 entries, low E to high e`); continue; }
  c.f.forEach((fr, i) => {
    if (!Number.isInteger(fr) || fr < -1 || fr > 12) bad.push(`${at}: string ${6 - i} fret ${fr}`);
    const g = c.g[i];
    if (!Number.isInteger(g) || g < 0 || g > 4) bad.push(`${at}: string ${6 - i} finger ${g} (0-4)`);
    else if (fr > 0 && g === 0) bad.push(`${at}: string ${6 - i} is fretted with no finger`);
    else if (fr <= 0 && g > 0) bad.push(`${at}: string ${6 - i} is open or muted but has finger ${g}`);
  });
}
L.forEach((l, i) => {
  const at = `lesson ${i + 1} "${l.t}"`;
  if (!l.t || !l.s || !l.steps?.length) bad.push(`${at} needs t, s and steps`);
  for (const c of l.chords || []) if (!(c in CH)) bad.push(`${at}: chord ${c} not in CH`);
  for (const p of l.pats || []) if (!PATS[p]) bad.push(`${at}: pattern ${p} not in PATS`);
  if (l.go && !views.has(l.go)) bad.push(`${at}: go "${l.go}" is not a tab (${[...views].join(", ")})`);
});
PATS.forEach((p, i) => { if (!/^[DU-]+$/.test(p.p)) bad.push(`pattern ${i} "${p.n}": p may only hold D, U and -`); });
bad.forEach(b => console.log(b));
if (!bad.length) console.log(`${Object.keys(CH).length} chords, ${PATS.length} patterns, ${L.length} lessons`);
process.exit(bad.length ? 1 : 0);
