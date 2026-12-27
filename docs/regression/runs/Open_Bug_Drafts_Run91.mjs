// Opens the Run 91 bug drafts (Run91_bug_drafts.json) as UNSAVED new-bug forms in a visible Chrome window, one tab each.
// Short fields go in the create URL; the Repro Steps HTML (too long for a URL) is inserted into the editor of the form.
// Nothing is saved: the user reviews each tab and presses Save. The window stays open until the user closes it.
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';

const BASE = 'https://devops2.minerets.com/DefaultCollection/Shop/_workitems/create/Bug';
const drafts = JSON.parse(fs.readFileSync(path.resolve(process.argv[2] || 'docs/regression/runs/Run91_bug_drafts.json'), 'utf8').replace(/^\uFEFF/, ''));
const ctx = await chromium.launchPersistentContext(path.resolve(process.argv[3] || 'playwright/.auth/devops-chrome-profile'), {
  channel: 'chrome', headless: false, viewport: null,
  args: ['--auth-server-allowlist=*.minerets.com', '--auth-negotiate-delegate-allowlist=*.minerets.com', '--start-maximized'],
});
let first = ctx.pages()[0];
for (const d of drafts) {
  const { 'Microsoft.VSTS.TCM.ReproSteps': repro, ...short } = d.fields;
  const qs = Object.entries(short).map(([k, v]) => `[${k}]=${encodeURIComponent(v)}`).join('&');
  const page = first ?? await ctx.newPage(); first = null;
  await page.goto(`${BASE}?${qs}`, { waitUntil: 'domcontentloaded', timeout: 120000 });
  const editor = page.locator('[aria-label="Repro Steps"][contenteditable="true"], .work-item-form [aria-label*="Repro Steps"] [contenteditable="true"]').first();
  await editor.waitFor({ timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(3000);
  let filled = false;
  if (await editor.count()) {
    await editor.click();
    filled = await editor.evaluate((el, html) => { el.focus(); const ok = document.execCommand('insertHTML', false, html); if (!ok) el.innerHTML = html; el.dispatchEvent(new Event('input', { bubbles: true })); return el.innerHTML.length > 100; }, repro);
  }
  const title = await page.locator('input[aria-label="Title field"], input[aria-label*="Title"]').first().inputValue().catch(() => '?');
  console.log(d.key, '| title:', title.slice(0, 70), '| repro filled:', filled);
}
console.log('All drafts open, NOT saved. Close the browser window when done.');
await new Promise((r) => ctx.on('close', r));
