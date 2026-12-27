// Opens bug draft e-20261227-005 as an UNSAVED new-bug form in a visible Chrome window. It never presses Save. The only upload is the video, as an attachment of the form. The pictures are links, uploaded before by upload_pictures.ps1.
import { chromium } from 'playwright';
import fs from 'node:fs';
const root = 'C:/Users/m.alshellah/MAC1-POS-Automation';
const d = JSON.parse(fs.readFileSync(`${root}/docs/item-details/bug-drafts/US-497_bug_draft_form.json`, 'utf8'));
const fields = { 'System.Title': d.title, 'System.AreaPath': 'Shop\\myShop', 'System.IterationPath': 'Shop', 'Microsoft.VSTS.Common.Severity': '2 - High', 'Custom.IssueType': 'Incorrect Functionality', 'Custom.QABugType': 'Other', 'System.AssignedTo': 'Haitham Tarakhan', 'Custom.ScreenName': 'Item Details', 'Microsoft.VSTS.Build.FoundIn': '1.2.615' };
const urls = JSON.parse(fs.readFileSync(`${root}/docs/item-details/bug-drafts/picture_urls.json`, 'utf8').replace(/^\uFEFF/, ''));
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
const repro = d.body + '<div style="color:#1550a8;font-weight:bold;font-size:15px;">Pictures</div><ol>' + d.pics.map((i) => `<li><b>${esc(i.label)}</b><br><img src="${urls[i.file]}" alt=Image style="max-width:100%;"><br><br></li>`).join('') + '</ol>' + d.tech;
const ctx = await chromium.launchPersistentContext(`${root}/playwright/.auth/${process.env.DEVOPS_PROFILE || 'devops-chrome-profile'}`, { channel: 'chrome', headless: false, viewport: null, args: ['--auth-server-allowlist=*.minerets.com', '--auth-negotiate-delegate-allowlist=*.minerets.com', '--start-maximized'] });
// While the script fills the form, every save or upload request is stopped. The guard is removed at the end, so the user can save.
const writes = /updateWorkItems|_apis\/wit\/attachments|_apis\/wit\/workitems|_apis\/wit\/\$batch|UploadAttachment/i;
const guard = (r) => (r.request().method() !== 'GET' && writes.test(r.request().url())) ? (console.log('BLOCKED', r.request().method(), r.request().url().split('?')[0]), r.abort()) : r.fallback();
await ctx.route('**/*', guard);
const page = ctx.pages()[0] ?? await ctx.newPage();
await page.goto('https://devops2.minerets.com/DefaultCollection/Shop/_workitems/create/Bug?' + Object.entries(fields).map(([k, v]) => `[${k}]=${encodeURIComponent(v)}`).join('&'), { waitUntil: 'domcontentloaded', timeout: 60000 });
const editor = page.locator('[aria-label="Repro Steps"][contenteditable="true"], .work-item-form [aria-label*="Repro Steps"] [contenteditable="true"]').first();
await editor.waitFor({ timeout: 40000 }); await page.waitForTimeout(3000); await editor.click();
await editor.evaluate((el, h) => { el.focus(); if (!document.execCommand('insertHTML', false, h)) el.innerHTML = h; el.dispatchEvent(new Event('input', { bubbles: true })); }, repro);
await page.waitForTimeout(4000);
console.log(JSON.stringify(await editor.evaluate((el) => ({ headings: [...el.querySelectorAll('div')].filter((x) => x.style.fontWeight === 'bold').map((x) => x.textContent), tables: el.querySelectorAll('table').length, images: [...el.querySelectorAll('img')].map((i) => i.naturalWidth) }))));
console.log('text length:', repro.length, '| fields:', JSON.stringify(await page.evaluate(() => [...document.querySelectorAll('input[aria-label]')].filter((e) => e.value).map((e) => [e.getAttribute('aria-label'), e.value]))), '| header:', (await page.locator('.work-item-form-header, .work-item-form').first().innerText()).slice(0, 250).replace(/\n/g, ' '));
const S = process.env.SHOT_DIR;
await page.screenshot({ path: `${S}/form1.png` });
await editor.hover(); await page.mouse.wheel(0, 1500); await page.waitForTimeout(800); await page.screenshot({ path: `${S}/form2.png` });
await page.mouse.wheel(0, -9000);
// Video: only the attachment upload is let through, saving stays blocked.
const video = `${root}/docs/item-details/bug-drafts/videos/${d.key}.webm`;
await ctx.route(/_apis\/wit\/attachments|UploadAttachment/i, (r) => { console.log('upload', r.request().method(), r.request().url().split('?')[0]); return r.continue(); });
try {
  await page.locator('[role="tab"][aria-label*="Attachments"], [role="tab"][data-content*="Attachments"], li[title*="Attachments"], [aria-label^="Attachments"]').first().click({ timeout: 8000 });
  await page.waitForTimeout(1000);
  const chooser = page.waitForEvent('filechooser', { timeout: 8000 });
  await page.getByText(/add attachment/i).first().click({ timeout: 6000 });
  await (await chooser).setFiles(video); await page.waitForTimeout(5000);
  console.log('video listed in the form:', await page.getByText(`${d.key}.webm`).count() > 0);
} catch (e) { console.log('VIDEO NOT ADDED', e.message.split('\n')[0], JSON.stringify(await page.locator('[role="tab"]').evaluateAll((a) => a.map((x) => x.outerHTML.slice(0, 200))))); }
await page.screenshot({ path: `${S}/form_video.png` });
await page.keyboard.press('Escape'); await page.waitForTimeout(1000); // closes the preview of the video
await page.getByText('Details', { exact: true }).first().click({ timeout: 5000 }).catch((e) => console.log('details tab:', e.message.split('\n')[0]));
await page.waitForTimeout(1000); console.log('text visible again:', await editor.isVisible()); await page.screenshot({ path: `${S}/form3.png` });
console.log('address:', page.url().split('?')[0], '| title:', await page.title());
await ctx.unroute('**/*', guard);
console.log('READY, not saved');
await new Promise((r) => ctx.on('close', r));
