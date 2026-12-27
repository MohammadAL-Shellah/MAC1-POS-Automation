// Opens US-432 bug drafts as UNSAVED new-bug forms in a visible Chrome window, one tab each. It never presses Save.
// RUN ONLY WHEN THE USER ASKS FOR IT. Usage: node Open_US-432_Bug_Drafts.mjs new | <draft id> [<draft id> ...]
// "new" opens the drafts of group new. Drafts of group reopen or hold open only when their ID is given.
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';

const root = 'C:/Users/m.alshellah/MAC1-POS-Automation';
const args = process.argv.slice(2);
if (!args.length) { console.log('Say what to open: new, or draft IDs. Nothing was opened.'); process.exit(1); }
const all = JSON.parse(fs.readFileSync(`${root}/docs/closing-day/bug-drafts/${process.env.DRAFTS_FILE ?? 'US-432_bug_drafts_v2.json'}`, 'utf8'));
const drafts = all.filter((d) => (args.includes('new') && d.group === 'new') || args.includes(d.key));
const missing = drafts.flatMap((d) => d.images.filter((i) => !i.url).map((i) => `${d.key}: ${i.name}`));
if (missing.length) { console.log('These pictures have no DevOps address yet. Nothing was opened:\n' + missing.join('\n')); process.exit(1); }
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const ctx = await chromium.launchPersistentContext(path.resolve(root, 'playwright/.auth', process.env.DEVOPS_PROFILE ?? 'devops-chrome-profile'), {
  channel: 'chrome', headless: false, viewport: null,
  args: ['--auth-server-allowlist=*.minerets.com', '--auth-negotiate-delegate-allowlist=*.minerets.com', '--start-maximized'],
});
let first = ctx.pages()[0];
for (const d of drafts) {
  const repro = d.reproWithoutImages + '<div style="color:#1550a8;font-weight:bold;font-size:15px;">Pictures</div><ol>' + d.images.map((i) => `<li><b>${esc(i.label)}</b><br><img src="${i.url}" alt=Image style="max-width:100%;"><br><br></li>`).join('') + '</ol>' + d.details;
  const qs = Object.entries(d.fields).map(([k, v]) => `[${k}]=${encodeURIComponent(v)}`).join('&');
  const page = first ?? await ctx.newPage(); first = null;
  await page.goto(`https://devops2.minerets.com/DefaultCollection/Shop/_workitems/create/Bug?${qs}`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  const editor = page.locator('[aria-label="Repro Steps"][contenteditable="true"], .work-item-form [aria-label*="Repro Steps"] [contenteditable="true"]').first();
  await editor.waitFor({ timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(3000);
  let filled = false;
  if (await editor.count()) {
    await editor.click();
    filled = await editor.evaluate((el, h) => { el.focus(); if (!document.execCommand('insertHTML', false, h)) el.innerHTML = h; el.dispatchEvent(new Event('input', { bubbles: true })); return el.innerHTML.length > 100; }, repro);
  }
  // Read-only check of the filled form: colours, tables, pictures. Pictures of the form go to SHOT_DIR when it is set.
  await page.waitForTimeout(4000);
  if (filled) console.log('check', JSON.stringify(await editor.evaluate((el) => ({ coloured: [...el.querySelectorAll('div')].filter((x) => getComputedStyle(x).borderLeftWidth === '5px').map((x) => [x.firstElementChild?.textContent, getComputedStyle(x).backgroundColor, getComputedStyle(x).borderLeftColor]), headings: [...el.querySelectorAll('div')].filter((x) => x.style.fontWeight === 'bold').map((x) => x.textContent), lists: el.querySelectorAll('ol,ul').length, tables: el.querySelectorAll('table').length, links: el.querySelectorAll('a').length, images: [...el.querySelectorAll('img')].map((i) => i.naturalWidth) }))));
  if (process.env.SHOT_DIR) { await page.screenshot({ path: `${process.env.SHOT_DIR}/${d.key}_form_1.png` }); for (const n of [2, 3, 4]) { await editor.hover(); await page.mouse.wheel(0, 700); await page.waitForTimeout(900); await page.screenshot({ path: `${process.env.SHOT_DIR}/${d.key}_form_${n}.png` }); } }
  console.log('title:', await page.title(), '| address:', page.url().split('?')[0]);
  console.log(d.key, '| repro filled:', filled, '| parent to add by hand:', d.suggestedParent ?? 'user choice');
}
console.log('Forms are open and NOT saved. The user reviews and saves.');
await new Promise((r) => ctx.on('close', r));
