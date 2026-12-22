// Regression Run 84 (build 1.2.554, Portal 2026.12.2.7): Portal checks in a visible browser.
// Usage: node docs/regression/runs/portal_run84.mjs <step> [args]
// Steps: items (REG-PRT-001), find <ViewId> <text> <shotName> (TC-WO-080 lists), shot <ViewId> <shotName>
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';

process.loadEnvFile(path.resolve('.env'));
const BASE = process.env.QA_BASE_URL.replace(/\/?$/, '/');
const OUT = 'QA-Database-Reference/Screenshots/Regression-Run91-1.2.606';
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
    await item('Customer Mobile Number').locator('input').last().fill('512919191');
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
    await dItem('Phone').locator('input').last().fill('512919191');
    await dItem('Building number').locator('input').first().fill('9191');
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
  } else if (step === 'createbay') {
    // Run 91, TC-BAY-005 / TC-BAY-007: a bay with Maximum Vehicle Capacity 1 or 0 (user approved, restore after)
    const [bayName, cap, name] = args;
    const field = (re) => page.locator('label, .dxbl-fl-cpt').filter({ hasText: re }).filter({ visible: true }).first().locator('xpath=ancestor::*[.//input][1]').locator('input').first();
    await page.goto(BASE + 'AutBay_ListView'); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click(); await page.waitForTimeout(5000);
    await field(/^\s*BayName\*?\s*$/).fill(bayName);
    const bt = field(/^\s*Bay Type\*?\s*$/); await bt.click(); await page.waitForTimeout(2000);
    const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
    console.log('bay types:', (await opt.allInnerTexts()).join(' | ')); await opt.first().click(); await page.waitForTimeout(1000);
    const mc = field(/^\s*Maximum Vehicle Capacity\*?\s*$/); await mc.fill(cap); await mc.press('Tab'); await page.waitForTimeout(1000);
    await page.screenshot({ path: `${OUT}/${name}_filled.png` });
    await page.getByRole('button', { name: 'Submit' }).first().click(); await page.waitForTimeout(2500);
    await page.screenshot({ path: `${OUT}/${name}_after_submit.png` });
    const dlg = page.locator('[role=dialog], .dxbl-modal, .dxbl-popup').filter({ visible: true });
    console.log('dialogs:', await dlg.count(), (await dlg.allInnerTexts()).join(' || ').slice(0, 600));
    const yes = page.getByRole('button', { name: /^(Yes|OK|Ok|Confirm)$/ }).filter({ visible: true });
    if (await yes.count()) { console.log('pressing', await yes.first().innerText()); await yes.first().click(); await page.waitForTimeout(5000); }
    console.log('after submit:', (await page.locator('.dxbl-toast, [role=alert], .xaf-error').allInnerTexts()).join(' | '));
    await page.screenshot({ path: `${OUT}/${name}_saved.png` });
    await page.goto(BASE + 'AutBay_ListView'); await ready(); await search(bayName);
    console.log('list rows:', (await page.locator('table tbody tr').allInnerTexts()).slice(0, 3).join(' / '));
  } else if (step === 'createitem') {
    // Run 91, TC-WO-082: a new service item made in the Portal, Is Apply To All Business Category checked
    const [num, itemName, typeText, groupText, name] = args;
    const field = (re) => page.locator('label, .dxbl-fl-cpt').filter({ hasText: re }).filter({ visible: true }).first().locator('xpath=ancestor::*[.//input][1]').locator('input').first();
    async function pick(re, text) {
      const input = field(re); await input.click(); await input.fill(text); await page.waitForTimeout(2000);
      const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
      console.log(String(re), 'options:', (await opt.allInnerTexts()).slice(0, 8).join(' | '));
      await opt.filter({ hasText: text }).first().click(); await page.waitForTimeout(1200);
    }
    await page.goto(BASE + 'InvItem_ListView'); await ready();
    await page.getByRole('button', { name: 'New', exact: true }).first().click(); await page.waitForTimeout(5000);
    await field(/^\s*Item Number\*?\s*$/).fill(num);
    await pick(/^\s*Type\*?\s*$/, typeText);
    await field(/^\s*Name\*?\s*$/).fill(itemName);
    await pick(/^\s*Group\*?\s*$/, groupText);
    await pick(/^\s*Tax Procedure\s*$/, '15% Tax Procedure').catch((e) => console.log('tax skipped', String(e).slice(0, 80)));
    const cb = page.locator('label, .dxbl-fl-cpt').filter({ hasText: /Is Apply To All Business Category/ }).first().locator('xpath=ancestor::*[.//input[@type="checkbox"]][1]').locator('input[type=checkbox]').first();
    await cb.check({ force: true }).catch(async () => { await cb.click({ force: true }); });
    await page.waitForTimeout(1000);
    await page.screenshot({ path: `${OUT}/${name}_filled.png` });
    // Units tab: one unit row (Each)
    await page.getByText('Units', { exact: true }).filter({ visible: true }).first().click(); await page.waitForTimeout(2500);
    const tabNew = page.getByRole('button', { name: 'New', exact: true }).filter({ visible: true });
    console.log('New buttons visible:', await tabNew.count());
    await tabNew.last().click(); await page.waitForTimeout(3500);
    const dlgTxt = await page.locator('[role=dialog], .dxbl-modal, .dxbl-popup').filter({ visible: true }).last().innerText().catch(() => '');
    console.log('unit dialog:', dlgTxt.replace(/\n+/g, ' | ').slice(0, 600));
    await page.screenshot({ path: `${OUT}/${name}_unit_dialog.png` });
    {
      const dlg = page.locator('[role=dialog], .dxbl-modal, .dxbl-popup').filter({ visible: true }).last();
      await dlg.locator('tr').filter({ hasText: /^\s*Each\s+Each\s*$/ }).first().locator('input[type=checkbox], .dxbl-checkbox, td').first().click(); await page.waitForTimeout(1000);
      await page.screenshot({ path: `${OUT}/${name}_unit_selected.png` });
      await dlg.getByRole('button', { name: 'OK', exact: true }).first().click(); await page.waitForTimeout(3000);
      await page.screenshot({ path: `${OUT}/${name}_units_tab.png` });
    }
    await page.getByRole('button', { name: 'Submit' }).first().click(); await page.waitForTimeout(1500);
    await page.screenshot({ path: `${OUT}/${name}_after_submit.png` });
    console.log('after submit:', (await page.locator('body').innerText()).split('\n').filter((l) => /must|required|error|invalid|empty|saved|success/i.test(l)).join(' | '));
    await page.waitForTimeout(4000);
    await page.screenshot({ path: `${OUT}/${name}_saved.png` });
    await page.goto(BASE + 'InvItem_ListView'); await ready(); await search(num);
    console.log('list rows:', (await page.locator('table tbody tr').allInnerTexts()).slice(0, 3).join(' / '));
    await page.screenshot({ path: `${OUT}/${name}_list.png` });
  } else if (step === 'setwf') {
    // Run 91, TC-WF-002/004: EnableWorkflow (setting 52) of branch Alshellah; user approved the change and the restore
    const [value, name] = args;
    await page.goto(BASE + 'GenSettingValueBranch_ListView'); await ready(); await search('Workflow');
    const row = page.locator('table tbody tr').filter({ hasText: '12/11/2026' }).first();
    const row2 = (await row.count()) ? row : page.locator('table tbody tr').filter({ hasText: /\/2026/ }).first();
    await row2.dblclick(); await page.waitForTimeout(4000);
    const body = await page.locator('body').innerText();
    console.log('detail:', body.split('\n').filter((l) => l.trim()).slice(0, 40).join(' | '));
    await page.screenshot({ path: `${OUT}/${name}_before.png` });
    const fin = (re) => page.locator('label, .dxbl-fl-cpt').filter({ hasText: re }).filter({ visible: true }).first().locator('xpath=ancestor::*[.//input][1]').locator('input').first();
    const br = await fin(/^\s*Branch\*?\s*$/).inputValue(); const input = fin(/^\s*Setting Value\*?\s*$/);
    console.log('branch:', br, '| value before:', await input.inputValue());
    if (br.trim() !== 'Alshellah') { console.log('NOT branch Alshellah, stop'); throw new Error('stop'); }
    await input.click(); await page.waitForTimeout(1500);
    const opt = page.locator('.dxbl-listbox-item, [role=option]').filter({ visible: true });
    console.log('options:', (await opt.allInnerTexts()).join(' | '));
    await opt.filter({ hasText: new RegExp('^\\s*' + value + '\\s*$') }).first().click(); await page.waitForTimeout(1200);
    await page.getByRole('button', { name: /^(Save|Save and Close)$/ }).first().click(); await page.waitForTimeout(4000);
    console.log('toasts:', (await page.locator('body').innerText()).split('\n').filter((l) => /must|error|invalid|saved|success/i.test(l)).join(' | '));
    console.log('value after:', await input.inputValue().catch(() => '?'));
    await page.screenshot({ path: `${OUT}/${name}_after.png` });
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
