// Draw a before and after bar chart as a PNG, and print its alt text.
// Usage and the data format: ../references/visuals.md
import { readFileSync } from "node:fs";
import { chromium } from "playwright";

const [dataPath, outPath] = process.argv.slice(2);
if (!dataPath || !outPath) {
  console.error("Usage: chart.mjs <data.json> <out.png>");
  process.exit(1);
}
const data = JSON.parse(readFileSync(dataPath, "utf8"));
const names = { before: "Before", after: "After", ...data.names };

const fail = (message) => {
  console.error(`chart.mjs: ${message}`);
  process.exit(1);
};
if (!data.title) fail("title is missing");
if (!data.rows?.length) fail("rows is empty");
for (const row of data.rows) {
  if (!row.label || !row.unit) fail("each row needs a label and a unit");
  for (const range of [row.beforeRange, row.afterRange])
    if (range && !(Array.isArray(range) && range.length === 2 && range[0] <= range[1]))
      fail(`"${row.label}" needs each range as [lowest, highest]`);
  for (const value of [row.before, row.after, ...(row.beforeRange ?? []), ...(row.afterRange ?? [])])
    if (!Number.isFinite(value) || value < 0) fail(`"${row.label}" needs numbers of 0 or more`);
}

const escape = (text) =>
  String(text).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const isTime = (unit) => ["ns", "\u00b5s", "\u03bcs", "us", "ms", "s", "min", "h"].includes(unit);

// Compute the change from the data, so that the label cannot disagree with the bars.
function change({ before, after, unit, higherIsBetter }) {
  if (before === after) return { text: "Same", tone: "flat" };
  const tone = after > before === Boolean(higherIsBetter) ? "better" : "worse";
  if (before === 0) return { text: "Was 0", tone };
  const ratio = after === 0 ? Infinity : Math.max(before, after) / Math.min(before, after);
  if (isTime(unit) && !higherIsBetter && ratio >= 1.1 && ratio < Infinity)
    return { text: `${Number(ratio.toPrecision(2))}× ${after < before ? "faster" : "slower"}`, tone };
  const percent = (Math.abs(after - before) / before) * 100;
  const rounded = percent < 1 ? "Under 1" : after < before && percent > 99 && percent < 100 ? "Over 99" : Math.round(percent);
  return { text: `${rounded}% ${after < before ? "less" : "more"}`, tone };
}

function bar(row, key, max) {
  const width = (value) => (max === 0 ? 0 : (value / max) * 100);
  const range = row[`${key}Range`];
  const whisker = range
    ? `<i style="left:${width(range[0])}%;width:${width(range[1] - range[0])}%"></i>`
    : "";
  return `<div class="track"><b class="${key}" style="width:${width(row[key])}%;min-width:${row[key] > 0 ? 2 : 0}px"></b>${whisker}</div>
    <span class="value ${key}">${row[key]} ${escape(row.unit)}</span>`;
}

const rows = data.rows.map((row) => {
  const max = Math.max(row.before, row.after, ...(row.beforeRange ?? []), ...(row.afterRange ?? []));
  const { text, tone } = change(row);
  return `<section>
    <div class="label"><strong>${escape(row.label)}</strong><small>${escape(row.note ?? "")}</small></div>
    <div class="change ${tone}">${text}</div>
    <div class="bars">${bar(row, "before", max)}${bar(row, "after", max)}</div>
  </section>`;
});

const notes = [...(data.notes ?? [])];
if (data.rows.length > 1) notes.push("Each pair of bars has its own scale");
if (data.rows.some((row) => row.beforeRange || row.afterRange))
  notes.push("Black lines go from the lowest to the highest run");

const html = `<!doctype html><meta charset="utf-8"><style>
  * { box-sizing: border-box; margin: 0; }
  body { width: 1000px; padding: 40px 44px; background: #fff; color: #18181b;
    font: 16px/1.4 Inter, -apple-system, "Segoe UI", "Helvetica Neue", Arial, sans-serif; }
  h1 { font-size: 32px; line-height: 1.2; letter-spacing: -0.02em; }
  header { display: flex; justify-content: space-between; gap: 24px; margin: 10px 0 30px; color: #5f5f68; }
  .legend { display: flex; gap: 20px; flex: none; color: #18181b; font-weight: 600; }
  .legend b { display: inline-block; width: 14px; height: 14px; margin-right: 8px; vertical-align: -2px; }
  main { display: grid; grid-template-columns: 250px 120px 1fr max-content; gap: 24px 16px; }
  section { display: grid; grid-template-columns: subgrid; grid-column: 1 / -1; }
  .label strong, .label small { display: block; overflow-wrap: anywhere; }
  .label small { font-size: 14px; color: #5f5f68; }
  .change { font-weight: 700; color: #5f5f68; }
  .change.better { color: #005eff; }
  .change.worse { color: #b42318; }
  .bars { display: grid; grid-template-columns: subgrid; grid-column: 3 / -1; row-gap: 3px;
    align-content: start; align-items: center; }
  .track { position: relative; height: 20px; }
  .track b { display: block; height: 100%; }
  b.before { background: #c2c2c4; }
  b.after { background: #005eff; }
  .track i { position: absolute; top: 6px; height: 8px; border: solid #18181b; border-width: 0 2px;
    background: linear-gradient(#18181b, #18181b) center / 100% 2px no-repeat; }
  .value { font-size: 14px; font-variant-numeric: tabular-nums; color: #5f5f68; }
  .value.after { color: #18181b; font-weight: 700; }
  footer { margin-top: 32px; font-size: 14px; color: #5f5f68; }
</style>
<h1>${escape(data.title)}</h1>
<header><span>${escape(data.subtitle ?? "")}</span><span class="legend">
  <span><b class="before"></b>${escape(names.before)}</span>
  <span><b class="after"></b>${escape(names.after)}</span></span></header>
<main>${rows.join("\n")}</main>
<footer>${notes.map((note) => `<div>${escape(note)}</div>`).join("")}</footer>`;

const browser = await chromium.launch();
try {
  const page = await browser.newPage({ viewport: { width: 1000, height: 100 }, deviceScaleFactor: 2 });
  await page.setContent(html);
  await page.screenshot({ path: outPath, fullPage: true });
} finally {
  await browser.close();
}

const values = data.rows.map(
  (row) => `${row.label}: ${row.before} ${row.unit} before, ${row.after} ${row.unit} after`,
);
console.log(`${data.title}. ${values.join(". ")}.`.replace(/[[\]\n]/g, " "));
