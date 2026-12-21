// Regression Run 84 (build 1.2.554, Portal 2026.12.2.7): Portal checks in a visible browser.
// Usage: node docs/regression/runs/portal_run84.mjs <step> [args]
// Steps: items (REG-PRT-001), find <ViewId> <text> <shotName> (TC-WO-080 lists), shot <ViewId> <shotName>
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';

process.loadEnvFile(path.resolve('.env'));
const BASE = process.env.QA_BASE_URL.replace(/\/?$/, '/');
const OUT = 'QA-Database-Reference/Screenshots/Regression-Run89-1.2.606';
const STATE = 'playwright/.auth/portal-user.json';
const [step, ...args] = process.argv.slice(2);

const browser = await chromium.launch({ headless: false });
const ctx = await browser.newContext({ viewport: { width: 1600, height: 1000 }, ...(fs.existsSync(STATE) ? { storageState: STATE } : {}) });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));

async function ready() {
  await page.locator('.dxbl-grid, .dxbl-fl').first().waitFor({ timeout: 90_000 });
  await page.waitForTimeout(1500);
}
async function login() {
  await page.goto(BASE);
  const pwd = page.locator('input[type=password]');
  const app = page.locator('.dxbl-grid, .dxbl-fl, .xaf-sidebar, nav').first();
  await pwd.or(app).first().waitFor({ timeout: 90_000 });
  for (let i = 0; i < 3 && (await pwd.isVisible()); i++) {
    await page.waitForTimeout(2000);
    if (!(await pwd.isVisible())) break;
    await page.locator('input[type=text]:not([readonly])').first().fill(process.env.QA_USERNAME);
    await pwd.fill(process.env.QA_PASSWORD);
    await page.getByRole('button', { name: 'Log In', exact: true }).click();
    await pwd.waitFor({ state: 'hidden', timeout: 45_000 }).catch(() => {});
  }
  await ready();
  fs.mkdirSync(path.dirname(STATE), { recursive: true });
  await ctx.storageState({ path: STATE });
}
const shot = (name) => page.screenshot({ path: `${OUT}/${name}.png` });
async function search(text) {
  const box = page.getByPlaceholder('Text to search').first();
  await box.fill(text); await box.press('Enter'); await page.waitForTimeout(3000);
}

try {
  await login();
  const appErr = await page.getByText('Application Error', { exact: false }).filter({ visible: true }).count();
  console.log('login ok, visible Application Error:', appErr);
  if (step === 'items') await shot('REG-PRT-001_ui_0_after_login');
  if (step === 'items') {
    await page.goto(BASE + 'InvItem_ListView'); await ready();
    const rows = await page.locator('table tbody tr').count();
    console.log('InvItem rows on page:', rows);
    await shot('REG-PRT-001_ui_1_item_list');
  } else if (step === 'find') {
    const [view, text, name] = args;
    await page.goto(BASE + view); await ready();
    await search(text);
    console.log(view, 'rows:', await page.locator('table tbody tr').count());
    console.log((await page.locator('table tbody tr').allInnerTexts()).slice(0, 5).join('\n---\n'));
    await shot(name);
  } else if (step === 'open') {
    const [view, text, name] = args;
    await page.goto(BASE + view); await ready();
    await search(text);
    await page.locator('table tbody tr').first().dblclick(); await page.waitForTimeout(4000);
    console.log((await page.locator('body').innerText()).slice(0, 3000));
    await shot(name);
  } else if (step === 'newform') {
    const [view, name] = args;
    await page.goto(BASE + view); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click();
    await page.waitForTimeout(5000);
    if (args[2]) { await page.getByText(args[2], { exact: true }).first().click(); await page.waitForTimeout(2000); }
    if (args[3]) {
      await page.locator('button:has-text("OK")').filter({ visible: true }).first().click().catch(() => {});
      await page.getByText(args[3], { exact: true }).first().locator('xpath=ancestor::*[.//button[normalize-space()="New"]][1]').getByRole('button', { name: 'New', exact: true }).first().click();
      await page.waitForTimeout(4000);
      console.log('dialog:', (await page.locator('[role=dialog]').filter({ visible: true }).last().locator('label, .dxbl-fl-cpt').allInnerTexts()).join(' | '));
    }
    const labels = await page.locator('.dxbl-fl-cpt, label').allInnerTexts();
    console.log('URL:', page.url());
    console.log(labels.filter(Boolean).join(' | '));
    await page.screenshot({ path: `${OUT}/${name}.png`, fullPage: true });
  } else if (step === 'createcust') {
    // REG-INT-001: new customer, then a vehicle linked to it
    const [custName, plate] = args;
    const item = (label) => page.locator('label, .dxbl-fl-cpt').filter({ hasText: label }).filter({ visible: true }).first().locator('xpath=ancestor::*[.//input][1]');
    async function pick(label, text) {
      const it = item(label); const input = it.locator('input').first();
      await input.click(); if (text) { await input.fill(text); }
      await page.waitForTimeout(2000);
      const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
      const n = await opt.count(); console.log(label, 'options:', n, n ? await opt.first().innerText() : '');
      if (text) await opt.filter({ hasText: text }).first().click(); else await opt.first().click();
      await page.waitForTimeout(1000);
    }
    await page.goto(BASE + 'SalCustomer_ListView'); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click(); await page.waitForTimeout(5000);
    await page.getByText('Definition', { exact: true }).first().click(); await page.waitForTimeout(1500);
    await item('Customer Name').locator('input').first().fill(custName);
    await pick('Customer Group');
    await item('Customer Mobile Number').locator('input').last().fill('512898989');
    await page.getByText('Financial', { exact: true }).first().click(); await page.waitForTimeout(1500);
    await pick('Customer Currency', 'Dollar');
    // Address tab: one primary billing address (required by Submit)
    await page.getByText('Address', { exact: true }).first().click(); await page.waitForTimeout(2500);
    await page.locator('button:has-text("OK")').filter({ visible: true }).first().click({ timeout: 3000 }).catch(() => {});
    await page.getByText('Billing Addresss', { exact: true }).first().locator('xpath=ancestor::*[.//button[normalize-space()="New"]][1]').getByRole('button', { name: 'New', exact: true }).first().click();
    await page.waitForTimeout(4000);
    const dlg = page.locator('[role=dialog]').filter({ visible: true }).last();
    const dItem = (label) => dlg.locator('label, .dxbl-fl-cpt').filter({ hasText: label }).first().locator('xpath=ancestor::*[.//input][1]');
    { const c = dItem('Country').locator('input').first(); await c.click(); await page.waitForTimeout(1500);
      const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
      const sa = opt.filter({ hasText: /Saudi/i }); console.log('country options:', await opt.count());
      await ((await sa.count()) ? sa.first() : opt.first()).click(); await page.waitForTimeout(1000); }
    await dItem('City').locator('input').first().fill('Riyadh');
    await dItem('District').locator('input').first().fill('Olaya');
    await dItem('Address Street').locator('input').first().fill('King Fahd Road');
    await dItem('Postal Code').locator('input').first().fill('12211');
    await dItem('Phone').locator('input').last().fill('512898989');
    await dItem('Building number').locator('input').first().fill('8989');
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_1a_billing_address.png` });
    await dlg.getByRole('button', { name: 'OK', exact: true }).click(); await page.waitForTimeout(3000);
    await page.getByText('Definition', { exact: true }).first().click(); await page.waitForTimeout(1000);
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_1_customer_filled.png` });
    await page.getByRole('button', { name: 'Submit' }).first().click(); await page.waitForTimeout(4000);
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_1b_after_submit_click.png` });
    const confirm = page.locator('[role=dialog]').filter({ visible: true }).getByRole('button', { name: /^(Yes|OK|Submit)$/ });
    if (await confirm.count()) { console.log('confirm dialog:', await page.locator('[role=dialog]').filter({ visible: true }).first().innerText()); await confirm.first().click(); await page.waitForTimeout(5000); }
    console.log('after submit:', (await page.locator('.dxbl-toast, [role=alert], .xaf-error, .dxbl-popup').allInnerTexts()).join(' | '));
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_2_customer_submitted.png` });
    // vehicle
    await page.goto(BASE + 'AutVehicle_ListView'); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click(); await page.waitForTimeout(5000);
    await pick('Vehicle Group');
    await pick('FK_AutVehicle_SalCustomer', custName);
    await item('VehiclePlate').locator('input').first().fill(plate);
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_3_vehicle_filled.png` });
    const save = page.getByRole('button', { name: 'Submit' }).or(page.getByRole('button', { name: 'Save', exact: true })).first();
    console.log('vehicle save button:', await save.innerText());
    await save.click(); await page.waitForTimeout(6000);
    console.log('after vehicle save:', (await page.locator('.dxbl-toast, [role=alert], .xaf-error, .dxbl-popup').allInnerTexts()).join(' | '));
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_4_vehicle_saved.png` });
  } else if (step === 'createveh') {
    const [custName, plate] = args;
    const loose = (re) => new RegExp('^\\s*' + re.source.replace(/^\^/, '').replace(/\$$/, '').replace('\\*?', '\\s*\\*?') + '\\s*$');
    const item = (re) => page.locator('label, .dxbl-fl-cpt').filter({ hasText: loose(re) }).filter({ visible: true }).first().locator('xpath=ancestor::*[.//input][1]');
    async function pick(re, text) {
      const input = item(re).locator('input').first(); await input.click(); if (text) await input.fill(text);
      await page.waitForTimeout(2000);
      const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
      const want = text ? opt.filter({ hasText: text }) : opt;
      console.log(String(re), 'options:', await opt.count(), await want.count() ? await want.first().innerText() : '-');
      await want.first().click(); await page.waitForTimeout(1200);
    }
    await page.goto(BASE + 'AutVehicle_ListView'); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click(); await page.waitForTimeout(5000);
    await pick(/^Vehicle Group\*?$/, 'Car').catch(async () => { await page.keyboard.press('Escape'); await pick(/^Vehicle Group\*?$/); });
    await pick(/^FK_AutVehicle_SalCustomer$/, custName);
    await item(/^VehiclePlate\*?$/).locator('input').first().fill(plate);
    await pick(/^FK_AutVehicle_AutVehicleMake$/, 'KIA').catch(() => console.log('make skipped'));
    await pick(/^FK_AutVehicle_AutVehicleModel$/, 'SPORTAGE').catch(() => console.log('model skipped'));
    const d = new Date(); const today = `${String(d.getDate()).padStart(2, '0')}/${String(d.getMonth() + 1).padStart(2, '0')}/${d.getFullYear()}`;
    const co = item(/^Created On\*?$/).locator('input').first(); await co.fill(today); await co.press('Tab');
    await page.waitForTimeout(1000);
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_3_vehicle_filled.png` });
    await page.getByRole('button', { name: 'Submit' }).first().click(); await page.waitForTimeout(6000);
    console.log('after vehicle submit:', (await page.locator('.dxbl-toast, [role=alert], .xaf-error').allInnerTexts()).join(' | '));
    await page.screenshot({ path: `${OUT}/REG-INT-001_ui_4_vehicle_saved.png` });
  } else if (step === 'report') {
    const [view, text, name] = args;
    await page.goto(BASE + view); await ready();
    await search(text);
    await page.locator('table tbody tr').first().dblclick(); await page.waitForTimeout(5000);
    await page.screenshot({ path: `${OUT}/${name}_detail.png`, fullPage: true });
    const popupP = ctx.waitForEvent('page', { timeout: 15000 }).catch(() => null);
    await page.getByRole('button', { name: 'Show in Report' }).first().click();
    const pop = await popupP; const rp = pop ?? page;
    await rp.waitForTimeout(15000);
    // Run 89: the Invoice 3 Inch report asks for From/To first; From is set to the start of the day.
    const submit = rp.getByText(/^\s*submit\s*$/i).filter({ visible: true }).last();
    console.log('submit found:', await submit.count());
    if (await submit.count()) {
      const ins = rp.locator('input[type=text], input:not([type])').filter({ visible: true });
      console.log('visible inputs:', await ins.count());
      const from = ins.nth(1);
      await from.click({ clickCount: 3 }).catch(() => {}); await from.fill('12/21/2026, 12:00 AM').catch(() => {}); await from.press('Tab').catch(() => {});
      await submit.click(); await rp.waitForTimeout(20000);
    }
    const txt = await rp.locator('body').innerText().catch(() => '');
    const m = txt.match(/(\d+)\s*(of|\/)\s*(\d+)/); console.log('page indicator:', m ? m[0] : '-');
    console.log(txt.slice(0, 1500));
    await rp.screenshot({ path: `${OUT}/${name}_report.png`, fullPage: false });
  } else if (step === 'renameitem') {
    const [text, newName, name] = args;
    await page.goto(BASE + 'InvItem_ListView'); await ready();
    await search(text);
    await page.locator('table tbody tr').first().dblclick(); await page.waitForTimeout(5000);
    const lbl = page.locator('label, .dxbl-fl-cpt').filter({ hasText: /^\s*Name\s*\*?\s*$/ }).filter({ visible: true }).first();
    const input = lbl.locator('xpath=ancestor::*[.//input][1]').locator('input').first();
    console.log('before:', await input.inputValue());
    await input.fill(newName); await input.press('Tab'); await page.waitForTimeout(1000);
    await page.getByRole('button', { name: 'Save', exact: true }).first().click(); await page.waitForTimeout(5000);
    console.log('after save title:', (await page.locator('body').innerText()).split('\n').slice(0, 25).join(' | '));
    await page.screenshot({ path: `${OUT}/${name}.png` });
  } else if (step === 'nav') {
    if (args[0]) { await page.getByText(args[0], { exact: true }).filter({ visible: true }).first().click({ force: true }); await page.waitForTimeout(2500); }
    console.log((await page.locator('body').innerText()).slice(0, 2500));
    await shot('portal_nav');
  }
  if (errors.length) console.log('page errors:', errors.slice(0, 3));
} finally {
  await page.waitForTimeout(1500);
  await browser.close();
}
