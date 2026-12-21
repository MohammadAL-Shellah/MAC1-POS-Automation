'use strict';
/* MAC1 Release Regression Runner: guided run of the Release Regression suites, local results only. */

const OUTCOMES = [
  { key: 'Passed', cls: 'pass', tsv: 'Passed' },
  // Mode B only: every screen check passed, some database validations are Not Verified. Never counted as Passed.
  { key: 'Passed on UI, DB Not Verified', cls: 'uiok', tsv: 'Inconclusive' },
  { key: 'Failed', cls: 'fail', tsv: 'Failed' },
  { key: 'Blocked', cls: 'block', tsv: 'Blocked' },
  { key: 'Needs investigation', cls: 'inv', tsv: 'Inconclusive' },
  { key: 'Not run', cls: 'notrun', tsv: 'NotExecuted' },
];
const OC = Object.fromEntries(OUTCOMES.map(o => [o.key, o]));
const LEVEL_SETS = { Smoke: ['Smoke'], Core: ['Smoke', 'Core'], Full: ['Smoke', 'Core', 'Full'] };
const SEVERITIES = ['1 - Critical', '2 - High', '3 - Medium', '4 - Low'];
const UIOK = 'Passed on UI, DB Not Verified';
const MODES = {
  A: { name: 'Mode A: Execute Full Regression', short: 'Mode A', text: 'All cases through MAC1, with the screen checks and the database checks. Needs your SQL login and access to the QA database.' },
  B: { name: 'Mode B: Execute Without DB Checks', short: 'Mode B', text: 'All cases through MAC1 with screen checks only. No database connection is made; database validations are reported as Not Verified.' },
};
function modeOf(run) { return run && (run.mode === 'A' || run.mode === 'B') ? run.mode : ''; }
function modeChip(m) { return h('span', { class: 'mode-chip ' + (m || 'none'), title: m ? MODES[m].name : 'Run made before the execution modes' }, m ? MODES[m].short : 'Mode not recorded'); }
// Database validation coverage of a case (from the automatic run).
function coverageOf(r) { return (r && r.auto && r.auto.coverage) || null; }
// Phase 2: the Execution Intelligence Log of the run (auto\intel.jsonl), loaded from the server.
const INTEL_CLASSES = ['Verified', 'Exploratory Observation', 'Unexpected Behavior', 'Potential Risk', 'Not Verified'];
const INTEL_CLS = { 'Verified': 'pass', 'Exploratory Observation': 'notrun', 'Unexpected Behavior': 'block', 'Potential Risk': 'fail', 'Not Verified': 'inv' };
async function loadIntel() {
  if (!S.run) return;
  try { const r = await api(`/api/auto/intel?id=${encodeURIComponent(S.run.id)}`); S.intel = { runId: S.run.id, records: r.records || [] }; } catch { }
}
function intelFor(code) { return (S.intel && S.run && S.intel.runId === S.run.id) ? S.intel.records.filter(x => !code || x.case === code) : []; }
function intelCounts(list) { const c = {}; for (const k of INTEL_CLASSES) c[k] = 0; for (const x of list) c[x.classification || 'Exploratory Observation'] = (c[x.classification || 'Exploratory Observation'] || 0) + 1; return c; }
function intelTable(list) {
  return h('table', { class: 't' }, h('thead', null, h('tr', null, ['Time', 'Event', 'Observed and analysis', 'Decision and action', 'Result', 'Confidence', 'Class', 'Evidence'].map(x => h('th', null, x)))),
    h('tbody', null, list.map(x => h('tr', null,
      h('td', { class: 'nowrap small' }, (x.at || '').slice(11)), h('td', { class: 'small' }, x.event, x.action ? h('div', { class: 'faint' }, x.action) : null),
      h('td', { class: 'small' }, x.analysis || ''), h('td', { class: 'small' }, x.decision || '', x.actionTaken && x.actionTaken !== 'none' ? h('div', { class: 'faint' }, x.actionTaken) : null),
      h('td', { class: 'small' }, x.result || ''), h('td', { class: 'small' }, x.confidence || ''),
      h('td', null, h('span', { class: 'st ' + (INTEL_CLS[x.classification] || 'notrun') }, x.classification || '')),
      h('td', { class: 'small' }, (x.evidence || []).filter(e => /^auto\//.test(e)).map(e => h('a', { href: `/runs/${encodeURIComponent(S.run.id)}/${e}`, target: '_blank', style: 'display:block' }, e.split('/').pop())))))));
}
// Phase 3: the safe exploration of the run (auto\explore.json).
async function loadExplore() {
  if (!S.run) return;
  try { const r = await api(`/api/explore/result?id=${encodeURIComponent(S.run.id)}`); S.explore = { runId: S.run.id, data: r.explore }; } catch { }
  await loadQuality();
}
function exploreData() { return (S.explore && S.run && S.explore.runId === S.run.id) ? S.explore.data : null; }
// Phase 3.6: quality intelligence of the run (/api/run/quality, the same object as the PDF report section 4d).
async function loadQuality() {
  if (!S.run) return;
  try { const r = await api(`/api/run/quality?id=${encodeURIComponent(S.run.id)}`); S.quality = { runId: S.run.id, data: r.quality }; } catch { }
}
function qualityData() { return (S.quality && S.run && S.quality.runId === S.run.id) ? S.quality.data : null; }
const kv = o => Object.entries(o || {}).filter(([, v]) => v).map(([k, v]) => `${k} ${v}`).join(', ');
// Neutral blocks (title, text, table) rendered both on the Finish tab and in the HTML report.
function qualityBlocks(q) {
  if (!q) return [];
  const B = [], c = q.cases || {}, e = q.exploration;
  B.push({ title: 'Results and their basis', text: 'Counted from the run files; nothing estimated. Test case results and exploration findings are kept apart.',
    head: ['Part', 'Basis', 'Counted result'], rows: [
      ['Automated and manual test cases', c.basis, `${c.withResult} of ${c.total} with a result (${c.automatic} automatic, ${c.manual} manual): ${kv(c.byOutcome)}`],
      e ? ['Autonomous exploration', e.simulated ? 'SIMULATION (not real MAC1)' : e.basis, `${e.executed} action(s) run, ${e.skipped} skipped, ${e.isolated} isolated; findings: ${Object.entries(e.byClass || {}).map(([k, v]) => `${k} ${v}`).join(', ')}`]
        : ['Autonomous exploration', 'none in this run', '']] });
  if (e) B.push({ title: 'Exploration findings', head: ['Findings', 'Count', 'Meaning'], rows: [
    ['Verified defects (Confirmed Defect)', e.byClass['Confirmed Defect'], 'written requirement, reproduced, verified screen; bug drafts only'],
    ['Unexpected Behavior', e.byClass['Unexpected Behavior'], 'no written rule, or not fully sure'],
    ['Potential Risks', e.byClass['Potential Risk'], ''],
    ['Unverified observations (Observation, Not Verified)', (e.byClass['Exploratory Observation'] || 0) + (e.byClass['Not Verified'] || 0), 'not judged as defects'],
    ['Known issues, duplicates, seen before, new', `${e.known}, ${e.duplicates}, ${e.seenBefore}, ${e.new}`, 'known issues and duplicates are not reported again']] });
  if (q.coverage) {
    B.push({ title: 'Exploration coverage', text: q.coverage.text, head: ['Not explored on this build', 'Screen', 'Related cases'], rows: (q.coverage.notExplored || []).slice(0, 30).map(x => [x.id, x.screen, x.testCases]) });
    B.push({ title: 'Areas not explored', head: ['Area', 'Reason'], rows: [...(q.coverage.screensWithoutActions || []), ...(q.coverage.excluded || [])].map(x => [x.area, x.reason]) });
  }
  const r = q.recovery || {};
  B.push({ title: 'Recovery', text: `${r.text}. Outcomes: ${Object.entries(r.byOutcome || {}).map(([k, v]) => `${k} ${v}`).join(', ')}. Repeats refused: ${r.repeatRefused}. Second chances in the cases: ${r.caseSecondChances}; data risks: ${r.caseDataRisks}.`,
    head: ['Context', 'Cause', 'Strategy and action', 'Outcome', 'After'], rows: (r.list || []).slice(0, 40).map(x => [x.context, x.cause, `${x.strategy}: ${x.done}`, x.outcome, x.after]) });
  const ev = q.evidence || {};
  B.push({ title: 'Evidence quality', text: `${ev.text}. Cases passed without a screenshot: ${ev.casesPassedWithoutEvidence}.`, head: ['Item', 'Missing evidence'], rows: (ev.missing || []).slice(0, 30).map(x => [x.item, x.missing]) });
  if (q.knowledge) { const k = q.knowledge, u = k.reused || {}; const j = a => (a && a.length) ? a.join('; ') : 'none';
    B.push({ title: 'Knowledge reuse and learning', head: ['Knowledge', 'Value'], rows: [
      ['Scenarios skipped as already explored on this build', u.skippedAsExplored], ['Known findings recognised (qa-rules.json)', u.knownFindings], ['Findings seen before on this PC', u.seenBeforeOnPc],
      ['New knowledge entries / entries updated', `${k.newEntries} / ${k.updated}`], ['Screen changes since an older build', j(k.changed)], ['Catalog definitions contradicted by MAC1', j(k.contradictions)], ['Earlier findings not reproduced (possibly fixed)', j(k.notReproduced)]] }); }
  const kvw = q.knowledgeView;
  if (kvw && kvw.total) { const sts = ['Verified (real MAC1)', 'Verified (simulation)', 'Inferred (requirement)', 'Historical (revalidate)', 'Unknown'];
    B.push({ title: `Knowledge of this PC (${kvw.total} entries; status for build ${kvw.build})`, head: ['Kind', ...sts], rows: Object.entries(kvw.byKind || {}).map(([k, v]) => [k, ...sts.map(x => v[x])]) }); }
  const hh = q.health || {};
  B.push({ title: 'Execution health', head: ['Indicator', 'Value'], rows: [['Exploration duration', hh.explorationDuration || '-'], ['Exploration stopped', hh.explorationStopped || 'no'], ['Recoveries (recovered)', `${hh.recoveries} (${hh.recovered})`],
    ['MAC1 not responding', hh.notResponding], ['Session checks / pauses', `${hh.sessionChecks} / ${hh.sessionPaused}`], ['Second chances / data risks (cases)', `${hh.secondChances} / ${hh.dataRisks}`], ['Intelligence records by class', Object.entries(hh.intelByClass || {}).map(([k, v]) => `${k} ${v}`).join(', ')]] });
  B.push({ title: 'Confidence levels', head: ['Class or level', 'Meaning'], rows: (q.confidence || []).map(x => [x.class, x.meaning]) });
  B.push({ title: 'Risk-based recommendations', text: (q.recommendations || []).length ? '' : 'No recommendation: nothing counted calls for one.', head: ['Priority', 'Recommendation', 'Based on'], rows: (q.recommendations || []).map(x => [x.priority, x.text, x.from]) });
  if ((q.decisions || []).length) B.push({ title: 'Decision log', head: ['Item', 'Decision', 'Reason', 'After'], rows: q.decisions.slice(0, 60).map(x => [x.what, x.decision, x.reason, x.after + (x.recovery ? ` (recovery: ${x.recovery})` : '')]) });
  return B;
}
function qualityCard() {
  const q = qualityData(); if (!q) return null;
  const B = qualityBlocks(q);
  return h('div', { class: 'card' }, h('h2', null, 'Quality intelligence'),
    h('p', { class: 'muted small', style: 'margin-top:-6px' }, q.exploration && q.exploration.simulated ? 'The exploration of this run is a SIMULATION, not the real MAC1.' : 'Counted from the run files; the same figures as the PDF report.'),
    B.map((b, i) => section('q' + i, b.title, b.rows && b.rows.length ? String(b.rows.length) : '', i < 2, b.text ? h('p', { class: 'small' }, b.text) : null,
      b.rows && b.rows.length ? h('table', { class: 't' }, h('thead', null, h('tr', null, b.head.map(t => h('th', null, t)))), h('tbody', null, b.rows.map(rw => h('tr', null, rw.map(v => h('td', { class: 'small' }, String(v ?? ''))))))) : null)));
}
function qualityReportHtml() {
  const q = qualityData(); if (!q) return '<p class="faint">No quality data.</p>';
  return qualityBlocks(q).map(b => `<h3>${esc(b.title)}</h3>${b.text ? `<p>${esc(b.text)}</p>` : ''}${b.rows && b.rows.length ? `<table class="t"><tr>${b.head.map(t => `<th>${esc(t)}</th>`).join('')}</tr>${b.rows.map(rw => `<tr>${rw.map(v => `<td>${esc(v)}</td>`).join('')}</tr>`).join('')}</table>` : ''}`).join('');
}
const FIND_CLS = { 'Confirmed Defect': 'fail', 'Unexpected Behavior': 'block', 'Potential Risk': 'fail', 'Exploratory Observation': 'notrun', 'Not Verified': 'inv', 'Verified': 'pass' };
async function startExplore() {
  if (S.auto.alive) return;
  if (!modeOf(S.run)) { toast('Choose the execution mode of this run first (Run automatic cases asks for it).', true); return; }
  const ok = confirm('Safe exploration of MAC1\n\nThe tool clicks only the dashboard tabs, the Inventory and Sales filters, the search fields and the menu, and reads the screen after each action. ' +
    'It never pays, invoices, returns, voids, opens or closes the day, syncs, saves or deletes, and it makes no database connection.\n\n' +
    'MAC1 must be open on the dashboard of your branch. At most 50 actions, 10 minutes. Scenarios already explored on this build are skipped.\n\nDo not use the mouse or keyboard until it finishes. Continue?');
  if (!ok) return;
  try {
    await api(`/api/explore/start?id=${encodeURIComponent(S.run.id)}`, { build: S.run.build });
    S.auto.alive = true; S.auto.wasAlive = true;
    toast('Exploration started. Keep your hands off the mouse and keyboard.');
    drawAutoPanel(); S.auto.timer = setTimeout(pollAuto, 1500);
  } catch (e) { toast('Could not start the exploration: ' + e.message, true); }
}
function exploreCard() {
  const x = exploreData();
  if (!x) return null;
  const s = x.summary || {};
  const fl = (x.findings || []);
  const rows = fl.map(f => h('tr', null, h('td', null, h('span', { class: 'st ' + (FIND_CLS[f.class] || 'notrun') }, f.class)), h('td', { class: 'small' }, f.ruleId), h('td', { class: 'small' }, f.screen),
    h('td', { class: 'small' }, f.detail, h('div', { class: 'faint' }, `expected ${f.expected}; actual ${f.actual}`)), h('td', { class: 'small' }, f.known || f.earlier || (f.report ? 'new' : '')), h('td', { class: 'small' }, f.source)));
  const sc = (x.scenarios || []).map(c => h('tr', null, h('td', { class: 'small' }, c.label, c.input ? h('div', { class: 'faint' }, String(c.input).slice(0, 40)) : null), h('td', { class: 'small' }, c.decision), h('td', { class: 'small' }, c.reason),
    h('td', { class: 'small' }, (c.checks || []).length ? `${(c.checks || []).filter(k => k.ok).length}/${(c.checks || []).length} OK` : ''), h('td', { class: 'small' }, (c.testCases || []).join(', ') + (c.beyond ? ' (beyond the cases)' : ''))));
  const tours = (x.tours || []).map(t => h('div', { style: 'margin:6px 0' }, h('b', { class: 'small' }, `Tour ${t.name} (${t.at})`),
    h('table', { class: 't' }, h('thead', null, h('tr', null, ['Tab', 'Reached', 'Screen', 'Figures'].map(c => h('th', null, c)))),
      h('tbody', null, Object.entries(t.tabs || {}).map(([tab, v]) => h('tr', null, h('td', null, tab), h('td', null, v.reached ? (v.verified ? 'yes, verified' : 'yes, not verified') : 'no'),
        h('td', { class: 'small' }, v.screenId || v.reason || ''), h('td', { class: 'small' }, Object.entries(v.figures || {}).map(([k, n]) => `${k}=${n === null ? '?' : n}`).join(', '))))))));
  return h('div', { class: 'card' }, h('h2', null, 'Safe exploration'),
    h('p', { class: 'muted small', style: 'margin-top:-6px' }, `${x.startedAt} to ${x.finishedAt || '...'}: ${s.executed || 0} action(s) run, ${s.skipped || 0} skipped, ${s.findings || 0} finding(s), ${s.newFindings || 0} new.${x.stoppedReason ? ' Stopped: ' + x.stoppedReason : ''} A Confirmed Defect needs a written requirement and stays a bug draft.`),
    h('div', { class: 'chips' }, Object.entries(s.byClass || {}).map(([k, v]) => h('span', { class: 'st ' + (FIND_CLS[k] || 'notrun'), style: 'margin-right:6px' }, `${k}: ${v}`))),
    fl.length ? section('exFind', 'Findings', String(fl.length), true, h('table', { class: 't' }, h('thead', null, h('tr', null, ['Class', 'Rule', 'Screen', 'Detail', 'Known or new', 'Source'].map(t => h('th', null, t)))), h('tbody', null, rows))) : h('p', { class: 'small muted' }, 'No finding.'),
    tours.length ? section('exTour', 'Cross-tab tours (Overview, Sales, WO info, Cash, Inventory)', String(tours.length), true, ...tours) : null,
    section('exSc', 'Scenarios', String((x.scenarios || []).length), false, h('table', { class: 't' }, h('thead', null, h('tr', null, ['Scenario', 'Decision', 'Reason', 'Checks', 'Related cases'].map(t => h('th', null, t)))), h('tbody', null, sc))));
}
function coverageTotals() {
  const t = { cases: 0, dbQueries: 0, dbChecks: 0, notVerified: 0, uiChecks: 0, withNotVerified: 0 };
  for (const c of S.run.cases) { const v = coverageOf(S.run.results[c.id]); if (!v) continue; t.cases++; t.dbQueries += v.dbQueries || 0; t.dbChecks += v.dbChecks || 0; t.uiChecks += v.uiChecks || 0; const n = (v.notVerified || []).length; t.notVerified += n; if (n) t.withNotVerified++; }
  return t;
}

const S = { boot: null, run: null, view: 'home', tab: 'execute', caseId: null, filterText: '', filterStatus: 'all',
            activeCheck: {}, dirty: false, saveTimer: null, saving: false, busy: false,
            auto: { timer: null, alive: false, wasAlive: false, status: null }, secOpen: {} };

/* ------------------------------------------------------------------ helpers */
function h(tag, attrs, ...kids) {
  const el = document.createElement(tag);
  if (attrs) for (const [k, v] of Object.entries(attrs)) {
    if (v === null || v === undefined || v === false) continue;
    if (k === 'class') el.className = v;
    else if (k === 'style') el.style.cssText = v;
    else if (k.startsWith('on') && typeof v === 'function') el.addEventListener(k.slice(2), v);
    else if (k === 'value') el.value = v;
    else if (k === 'checked') el.checked = !!v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const k of kids.flat(Infinity)) {
    if (k === null || k === undefined || k === false) continue;
    el.append(k instanceof Node ? k : document.createTextNode(String(k)));
  }
  return el;
}
function esc(s) { return String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])); }
function pad(n) { return String(n).padStart(2, '0'); }
function today() { const d = new Date(); return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`; }
function nowText() { const d = new Date(); return `${today()} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`; }
function byCode(a, b) { return a.code.localeCompare(b.code, undefined, { numeric: true }); }
function matchPat(code, pat) { if (pat === '*') return true; if (pat.endsWith('*')) return code.startsWith(pat.slice(0, -1)); return code === pat; }
function toast(msg, err) {
  const t = h('div', { class: 'toast' + (err ? ' err' : '') }, msg);
  document.getElementById('toasts').append(t);
  setTimeout(() => t.remove(), err ? 7000 : 3500);
}
async function api(path, body) {
  const opt = body === undefined ? { headers: {} } : { method: 'POST', headers: { 'X-RR': '1', 'Content-Type': 'application/json' }, body: typeof body === 'string' ? body : JSON.stringify(body) };
  const r = await fetch(path, opt);
  let j = null;
  try { j = await r.json(); } catch { throw new Error(`The tool did not answer (${r.status}). Is the black Regression Runner window still open?`); }
  if (!r.ok || (j && j.ok === false)) throw new Error((j && j.error) || r.statusText);
  return j;
}
function modal(content) {
  const m = document.getElementById('modal');
  const body = document.getElementById('modalBody');
  body.replaceChildren(content);
  m.hidden = false;
}
function closeModal() { document.getElementById('modal').hidden = true; if (S.modalCleanup) { S.modalCleanup(); S.modalCleanup = null; } }
function devopsLink(id) { return `${(S.boot.settings.devopsUrl || '').replace(/\/$/, '')}/_workitems/edit/${id}`; }
function num(v) { if (v === null || v === undefined) return NaN; const s = String(v).replace(/[,\s%]/g, ''); return s === '' ? NaN : Number(s); }
function fmt2(n) { return n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }); }

/* ------------------------------------------------------------------ cases and groups */
function groupOf(code) {
  const groups = S.boot.flow.groups;
  return groups.find(g => g.match.includes(code)) || groups.find(g => g.match.some(p => p.includes('*') && matchPat(code, p))) || groups[groups.length - 1];
}
function buildRunCases(level) {
  const levels = LEVEL_SETS[level];
  const order = Object.fromEntries(S.boot.flow.groups.map((g, i) => [g.key, i]));
  const list = S.boot.cases.cases.filter(c => levels.includes(c.level)).map(c => {
    const g = groupOf(c.code);
    return { ...c, group: g.key, groupName: g.name };
  });
  list.sort((a, b) => levels.indexOf(a.level) - levels.indexOf(b.level) || order[a.group] - order[b.group] || byCode(a, b));
  return list;
}
function caseById(id) { return S.run.cases.find(c => c.id === id); }
function res(id) { if (!S.run.results[id]) S.run.results[id] = { outcome: '', comment: '', steps: {}, evidence: [], db: [], bug: { title: '', severity: '' } }; return S.run.results[id]; }
const EMPTY_RES = Object.freeze({ outcome: '', comment: '', steps: {}, evidence: [], db: [], bug: {} });
function rget(id) { return S.run.results[id] || EMPTY_RES; }
function outcomeOf(id) { return (S.run.results[id] && S.run.results[id].outcome) || ''; }
function checksFor(code) { return S.boot.checks.checks.filter(c => !c.helper && c.cases.some(p => matchPat(code, p))); }

function stats(levelKey) {
  const cases = S.run.cases.filter(c => !levelKey || c.level === levelKey);
  const st = { total: cases.length, done: 0, open: 0, noEvidence: [] };
  for (const o of OUTCOMES) st[o.key] = 0;
  for (const c of cases) {
    const r = S.run.results[c.id];
    const o = r && r.outcome;
    if (o) { st[o]++; st.done++; } else st.open++;
    if (o === 'Passed' && !(r.evidence.length || r.db.length)) st.noEvidence.push(c);
  }
  return st;
}
function suggestion() {
  const sm = stats('Smoke');
  const levels = LEVEL_SETS[S.run.level];
  const reasons = [];
  if (sm.Failed > 0) {
    return { cls: 'nogo', text: 'No-Go: build rejected', reasons: [`${sm.Failed} Smoke case(s) failed. Plan rule: one failed Smoke case rejects the build.`] };
  }
  let open = 0;
  for (const l of levels) {
    const s = stats(l);
    open += s.open;
    if (s.open) reasons.push(`${l}: ${s.open} case(s) have no result yet.`);
    if (l !== 'Smoke' && s.Failed) reasons.push(`${l}: ${s.Failed} case(s) failed. The release decision is the manager's.`);
    if (s.Blocked) reasons.push(`${l}: ${s.Blocked} case(s) blocked.`);
    if (s['Needs investigation']) reasons.push(`${l}: ${s['Needs investigation']} case(s) need investigation.`);
    if (s[UIOK]) reasons.push(`${l}: ${s[UIOK]} case(s) passed on the screen only; their database validations are Not Verified (mode B). The QA lead accepts them in the release decision.`);
    if (s['Not run']) reasons.push(`${l}: ${s['Not run']} case(s) not run.`);
    if (s.noEvidence.length) reasons.push(`${l}: ${s.noEvidence.length} passed case(s) have no evidence attached.`);
  }
  if (open) return { cls: 'open', text: 'Run not complete', reasons };
  if (!reasons.length) return { cls: 'go', text: 'Go', reasons: ['Every case passed with evidence.'] };
  return { cls: 'cond', text: 'Go with conditions', reasons };
}

/* ------------------------------------------------------------------ saving */
function summaryOf() {
  const all = stats(null);
  const sm = stats('Smoke');
  return {
    id: S.run.id, createdAt: S.run.createdAt, updatedAt: S.run.updatedAt, tester: S.run.tester, build: S.run.build, portal: S.run.portal,
    level: S.run.level, total: all.total, done: all.done, passed: all.Passed, failed: all.Failed, blocked: all.Blocked,
    smokeFailed: sm.Failed, decision: S.run.decision.final || '', company: S.run.company,
    mode: modeOf(S.run), uiPassed: all[UIOK], branch: S.run.branch, environment: S.run.environment,
  };
}
function markDirty() {
  if (!S.run) return;
  S.dirty = true;
  S.run.updatedAt = nowText();
  setSaveState('Not saved yet');
  clearTimeout(S.saveTimer);
  S.saveTimer = setTimeout(saveRun, 700);
}
async function saveRun() {
  if (!S.run || !S.dirty) return;
  if (S.saving) { clearTimeout(S.saveTimer); S.saveTimer = setTimeout(saveRun, 400); return; }
  S.saving = true; S.dirty = false;
  try {
    const r = await api(`/api/run/save?id=${encodeURIComponent(S.run.id)}`, JSON.stringify(summaryOf()) + '\n' + JSON.stringify(S.run));
    setSaveState(`Saved ${r.savedAt}`);
  } catch (e) { S.dirty = true; setSaveState('Save failed'); toast('Could not save: ' + e.message, true); }
  finally { S.saving = false; }
}
function setSaveState(t) { document.getElementById('saveState').textContent = t; }
window.addEventListener('beforeunload', e => { if (S.dirty) { saveRun(); e.preventDefault(); e.returnValue = ''; } });

/* ------------------------------------------------------------------ top bar */
function renderTop() {
  const top = document.getElementById('topRun');
  top.replaceChildren();
  if (!S.run || S.view !== 'run') return;
  const st = stats(null);
  const pct = st.total ? Math.round(st.done * 100 / st.total) : 0;
  const bar = h('span', { class: 'progress' });
  for (const o of OUTCOMES) if (st[o.key]) bar.append(h('span', { style: `width:${st[o.key] * 100 / st.total}%;background:var(--${o.cls})` }));
  top.append(
    h('span', null, 'Build ', h('b', null, S.run.build)),
    h('span', null, h('b', null, S.boot.flow.levels.find(l => l.key === S.run.level).name)),
    h('span', null, `${S.run.company}, ${S.run.branch}`),
    modeChip(modeOf(S.run)),
    bar, h('span', null, `${st.done} of ${st.total} (${pct}%)`),
  );
}

/* ------------------------------------------------------------------ home */
// Phase 4.3: one command. The tool finds the build, the company, the tester and the mode by itself, makes the
// run (all levels), starts every automatic case of it and shows the run while it works.
async function startRegression() {
  if (S.startingRegression) return;
  S.startingRegression = true;
  try {
    toast('Looking at this PC and MAC1...');
    const p = await api('/api/regression/plan', {});
    if (!p.mac1.found) { toast('MAC1 is not installed on this PC.', true); return; }
    if (p.environment && p.envWanted && p.environment !== p.envWanted) { toast(`MAC1 points to the ${p.environment} environment, not ${p.envWanted}: the automatic run works only on ${p.envWanted}.`, true); return; }
    const ok = confirm(`Start regression on ${p.computer}:\n\nMAC1 ${p.build || '(build read from About)'}, environment ${p.environment || '?'}, company ${p.company || p.companyGuess || '?'} (the run takes the company and branch MAC1 shows).\nMode ${p.mode}: ${p.modeWhy}\nTester ${p.tester}.\n\n` +
      'The tool runs every automatic case by itself on its own customer and vehicle. Do not use the mouse or keyboard until it finishes. Continue?');
    if (!ok) return;
    const r = await api('/api/regression/start', { level: 'Full' });
    toast(`Regression started: ${r.codes.length} automatic case(s) of ${r.cases}. Keep your hands off the mouse and keyboard.`);
    await openRun(r.id);
  } catch (e) { toast('Start regression failed: ' + e.message, true); }
  finally { S.startingRegression = false; }
}

function renderHome() {
  S.view = 'home';
  clearTimeout(S.auto.timer);
  renderTop();
  const set = S.boot.settings;
  const cs = S.boot.cases;
  const app = document.getElementById('app');
  const lv = { value: 'Smoke' };
  const levelBox = h('div', { class: 'level-tiles' });
  const drawLevels = () => {
    levelBox.replaceChildren(...S.boot.flow.levels.map(l => {
      const count = cs.cases.filter(c => LEVEL_SETS[l.key].includes(c.level)).length;
      return h('label', { class: 'level-tile' + (lv.value === l.key ? ' sel' : ''), title: l.when },
        h('input', { type: 'radio', name: 'lvl', checked: lv.value === l.key, onchange: () => { lv.value = l.key; drawLevels(); } }),
        h('div', { class: 'lt-name' }, l.name),
        h('div', { class: 'lt-count' }, String(count), h('span', null, ' cases')),
        h('div', { class: 'lt-time' }, `About ${l.time}`),
        h('div', { class: 'lt-when' }, l.when));
    }));
  };
  drawLevels();
  // The execution mode: nothing preselected, the tester chooses for every run.
  const md = { value: '' };
  const modeBox = h('div', { class: 'mode-tiles' });
  const drawModes = () => {
    const ck = (set._check || {});
    modeBox.replaceChildren(...['A', 'B'].map(m => {
      const c = ck[m];
      return h('label', { class: 'mode-tile' + (md.value === m ? ' sel' : '') },
        h('div', { class: 'mt-name' }, h('input', { type: 'radio', name: 'mode', checked: md.value === m, onchange: () => { md.value = m; drawModes(); } }), MODES[m].name),
        h('div', { class: 'mt-text' }, MODES[m].text),
        c && !c.ok ? h('div', { class: 'mt-text', style: 'color:var(--fail)' }, `Settings missing: ${c.errors.length}. Open Settings to see them.`) : null);
    }));
  };
  drawModes();
  const f = {
    tester: h('input', { value: set.testerName || '', placeholder: 'Your name' }),
    build: h('input', { class: 'big-input', placeholder: 'For example 1.2.602' }),
    portal: h('input', { placeholder: 'For example 2026.12.17.1' }),
    vehicles: h('input', { value: [set.autoPlate, set.autoPlate2].filter(Boolean).join(', ') }),
    notes: h('textarea', { placeholder: 'Optional: why this run, what changed in the build' }),
  };
  const start = async () => {
    const build = f.build.value.trim();
    if (!build) { toast('Enter the MAC1 build from System & Devices > About.', true); f.build.focus(); return; }
    if (!f.tester.value.trim()) { toast('Enter the tester name.', true); f.tester.focus(); return; }
    if (!md.value) { toast('Choose the execution mode: A (with database checks) or B (without database checks).', true); return; }
    const ck = (set._check || {})[md.value];
    if (ck && !ck.ok) { settingsProblem(md.value, ck); return; }
    const d = new Date();
    const id = `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}-${pad(d.getHours())}${pad(d.getMinutes())}_${build.replace(/[^A-Za-z0-9.]/g, '')}_${lv.value}_${md.value}`;
    S.run = {
      schema: 1, id, mode: md.value, createdAt: nowText(), updatedAt: nowText(), tester: f.tester.value.trim(), build, portal: f.portal.value.trim(),
      level: lv.value, vehicles: f.vehicles.value.trim(), notes: f.notes.value.trim(),
      company: set.companyLabel, branch: set.branchLabel, environment: set.environmentLabel, database: md.value === 'B' ? '' : set.sqlDatabase, server: md.value === 'B' ? '' : set.sqlServer,
      computer: S.boot.computer, windowsUser: S.boot.windowsUser,
      casesSource: { generatedAt: cs.generatedAt, source: cs.source, planVersion: (S.boot.planInfo || {}).planVersion || '' },
      cases: buildRunCases(lv.value), results: {}, prep: {}, figures: [], figureChecks: [], lastParams: {},
      decision: { final: '', reason: '', by: '' },
    };
    if (set.testerName !== S.run.tester) { api('/api/settings', { testerName: S.run.tester }).then(r => { S.boot.settings = r.settings; }).catch(() => {}); }
    S.auto = { timer: null, alive: false, wasAlive: false, status: null };
    S.dirty = true; await saveRun();
    S.caseId = S.run.cases[0] && S.run.cases[0].id;
    S.tab = 'prepare';
    renderRun();
  };

  const MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  const when = s => { const m = /^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})/.exec(s || ''); return m ? `${+m[3]} ${MON[+m[2] - 1]}, ${m[4]}:${m[5]}` : (s || ''); };
  const decisionCls = d => /no-go/i.test(d) ? 'fail' : /condition/i.test(d) ? 'block' : 'pass';
  const runs = S.boot.runs || [];
  const showAll = S.homeAllRuns;
  const runRows = (showAll ? runs : runs.slice(0, 6)).map(r => {
    const pct = r.total ? Math.round(r.done * 100 / r.total) : 0;
    return h('tr', { title: `Tester: ${r.tester || ''}` },
      h('td', { class: 'nowrap' }, when(r.createdAt)),
      h('td', { class: 'nowrap' }, h('b', null, r.build)),
      h('td', null, h('span', { class: 'badge ' + r.level }, r.level)),
      h('td', null, modeChip(r.mode)),
      h('td', { class: 'nowrap' }, h('span', { class: 'mini-bar' }, h('span', { style: `width:${pct}%` })), h('span', { class: 'small muted' }, ` ${r.done}/${r.total}`)),
      h('td', { class: 'num' }, r.failed ? h('span', { class: 'st fail' }, r.smokeFailed ? `${r.failed} (Smoke ${r.smokeFailed})` : String(r.failed)) : h('span', { class: 'faint' }, '0')),
      h('td', null, r.decision ? h('span', { class: 'st ' + decisionCls(r.decision) }, r.decision) : h('span', { class: 'faint' }, 'open')),
      h('td', { class: 'num' }, h('button', { class: 'btn small', onclick: () => openRun(r.id) }, 'Open')));
  });
  const runsCard = h('div', { class: 'card' },
    h('div', { class: 'card-head' }, h('h2', null, 'Runs on this PC'), h('span', { class: 'sec-badge' }, String(runs.length)), h('span', { class: 'spacer' }),
      h('button', { class: 'btn small', onclick: () => api('/api/open-folder', {}).catch(e => toast(e.message, true)) }, 'Open runs folder')),
    runs.length ? h('table', { class: 't runs' },
      h('thead', null, h('tr', null, ['Started', 'Build', 'Level', 'Mode', 'Progress', 'Failed', 'Decision', ''].map(x => h('th', null, x)))),
      h('tbody', null, runRows)) : h('div', { class: 'empty small' }, 'No runs on this PC yet. Start one on the left.'),
    runs.length > 6 ? h('div', { class: 'row', style: 'justify-content:center;margin-top:8px' },
      h('button', { class: 'btn link', onclick: () => { S.homeAllRuns = !showAll; renderHome(); } }, showAll ? 'Show the last 6 only' : `Show all ${runs.length} runs`)) : null);

  // The latest run that is not finished: the first thing to come back to.
  const open = runs.filter(r => r.done < r.total && !r.decision).sort((a, b) => String(b.updatedAt || b.createdAt).localeCompare(String(a.updatedAt || a.createdAt)))[0];
  const cont = open ? h('div', { class: 'continue' },
    h('div', { class: 'cont-main' },
      h('div', { class: 'cont-label' }, 'Continue where you stopped'),
      h('div', { class: 'cont-title' }, `Build ${open.build}`, h('span', { class: 'badge ' + open.level }, open.level), h('span', { class: 'muted cont-when' }, `last work ${when(open.updatedAt || open.createdAt)}${open.tester ? ', ' + open.tester : ''}`)),
      h('div', { class: 'cont-progress' }, h('span', { class: 'mini-bar wide' }, h('span', { style: `width:${open.total ? Math.round(open.done * 100 / open.total) : 0}%` })),
        h('span', null, h('b', null, `${open.done} of ${open.total}`), ' cases done'), open.failed ? h('span', { class: 'st fail' }, `${open.failed} failed`) : null)),
    h('button', { class: 'btn primary big', onclick: () => openRun(open.id) }, 'Continue')) : null;

  // Is this PC ready: MAC1 found, database reachable, case list fresh.
  const age = cs ? Math.floor((Date.now() - new Date(cs.generatedAt.replace(' ', 'T')).getTime()) / 86400000) : 0;
  const readyBox = h('div', { class: 'ready-list' });
  const drawReady = () => {
    const rd = S.ready;
    const item = (state, title, text, action) => h('div', { class: 'ready-item ' + state },
      h('span', { class: 'ready-icon' }, state === 'ok' ? '✓' : state === 'wait' ? '…' : '!'),
      h('div', { class: 'ready-text' }, h('b', null, title), h('div', { class: 'small muted' }, text)), action || null);
    const mac1 = !rd ? item('wait', 'MAC1', 'Looking for MAC1 on this PC...')
      : rd.error ? item('warn', 'MAC1', 'Not checked: ' + rd.error)
      : rd.mac1.found ? item('ok', 'MAC1', `${rd.mac1.running ? 'Open' : 'Installed'}: ${rd.mac1.path || ''}`)
      : item('bad', 'MAC1', 'Not installed on this PC. Automatic cases cannot run; guided cases can.', h('button', { class: 'btn small', onclick: openSettings }, 'Settings'));
    const db = !rd ? item('wait', 'QA database', 'Testing the connection...')
      : rd.error ? item('warn', 'QA database', 'Not checked.')
      : rd.db.ok ? item('ok', 'QA database', `Connected: ${rd.db.database}. Mode A and mode B can run.`)
      : rd.db.skipped ? item('warn', 'QA database', `${rd.db.message}`, h('button', { class: 'btn small', onclick: openSettings }, 'Settings'))
      : item('warn', 'QA database', `Not reachable: ${rd.db.message}. Only mode B (Execute Without DB Checks) can run.`, h('button', { class: 'btn small', onclick: openSettings }, 'Settings'));
    const cfgItem = !rd || rd.error || !rd.config ? null : (() => {
      const a = rd.config.A, b = rd.config.B;
      const txt = `Mode A: ${a.ok ? 'ready' : a.errors.length + ' setting(s) missing'}. Mode B: ${b.ok ? 'ready' : b.errors.length + ' setting(s) missing'}.` + ((b.warnings || []).length ? ` ${b.warnings.length} warning(s).` : '');
      return item(b.ok ? (a.ok ? 'ok' : 'warn') : 'bad', 'Settings', txt, h('button', { class: 'btn small', onclick: openSettings }, 'Settings'));
    })();
    const cases = !cs ? item('bad', 'Test cases', 'No case list found.')
      : item(age > 7 ? 'warn' : 'ok', 'Test cases', `Smoke ${cs.counts.Smoke}, Core ${cs.counts.Core}, Full ${cs.counts.Full}, from Azure DevOps on ${when(cs.generatedAt)}${age > 7 ? ` (${age} days old: update before a release run)` : ''}.`,
        h('button', { class: 'btn small', title: 'Read only. Needs access to Azure DevOps with your Windows account.', onclick: refreshCases }, 'Update'));
    const screen = !rd || rd.error || !rd.screen ? null : rd.screen.ok ? item(rd.screen.tried ? 'ok' : 'warn', 'Screen', rd.screen.text) : item('bad', 'Screen', rd.screen.text);
    readyBox.replaceChildren(...[mac1, screen, cfgItem, db, cases].filter(Boolean));
  };
  drawReady();
  const recheck = async () => {
    S.ready = null; drawReady();
    try { const r = await api('/api/auto/precheck', {}); S.ready = { at: Date.now(), mac1: r.mac1, db: r.db, screen: r.screen, config: r.config }; }
    catch (e) { S.ready = { at: Date.now(), error: e.message }; }
    if (S.view === 'home') drawReady();
  };
  if (!S.ready || Date.now() - S.ready.at > 5 * 60000) setTimeout(recheck, 50);
  const readyCard = h('div', { class: 'card' },
    h('div', { class: 'card-head' }, h('h2', null, 'Ready to run?'), h('span', { class: 'spacer' }), h('button', { class: 'btn small', onclick: recheck }, 'Check again')),
    readyBox);

  const more = h('details', { class: 'more' }, h('summary', null, 'More details (optional): Portal version, vehicles, notes'),
    h('div', { class: 'fields2', style: 'margin-top:10px' },
      h('div', { class: 'field' }, h('label', null, 'Portal version'), f.portal),
      h('div', { class: 'field' }, h('label', null, 'Test vehicles'), f.vehicles)),
    h('div', { class: 'field' }, h('label', null, 'Notes'), f.notes));
  const oneClick = h('div', { class: 'card', style: 'border:2px solid var(--accent, #2459C7)' },
    h('h2', null, 'Start regression'),
    h('p', { class: 'small muted', style: 'margin-top:0' }, 'One click: the tool finds the MAC1 build, the company and branch, its own customer and vehicle, the test data and the mode (A with the database when it is reachable, otherwise B), runs every automatic case and keeps going by itself.'),
    h('button', { class: 'btn primary big', onclick: startRegression }, 'Start regression'));
  const newRun = h('div', { class: 'card' },
    h('h2', null, 'Start a new run (by hand)'),
    h('div', { class: 'field' }, h('label', null, '1. MAC1 build'), f.build, h('div', { class: 'hint' }, 'In MAC1: Menu > System & Devices > About, Application version. The automatic run reads it too and warns when it differs.')),
    h('div', { class: 'field' }, h('label', null, '2. Tester'), f.tester),
    h('div', { class: 'field', style: 'margin-bottom:4px' }, h('label', null, '3. Level')), levelBox,
    h('div', { class: 'field', style: 'margin:12px 0 4px' }, h('label', null, '4. Execution mode (choose one)')), modeBox,
    more,
    h('div', { class: 'row', style: 'margin-top:16px' }, h('button', { class: 'btn primary big', onclick: start }, 'Start run'),
      h('span', { class: 'small muted' }, 'Results stay on this PC. Nothing is written to Azure DevOps.')));

  app.replaceChildren(h('div', { class: 'page home' },
    h('div', { class: 'home-head' },
      h('div', null, h('h1', null, 'Release regression'), h('div', { class: 'muted' }, 'Run the regression cases of a MAC1 build and send the report.')),
      h('span', { class: 'spacer' }),
      h('div', { class: 'env-chips' },
        h('span', { class: 'env-chip strong', title: 'Environment' }, set.environmentLabel || 'QA'), h('span', { class: 'env-chip', title: 'Company' }, set.companyLabel), h('span', { class: 'env-chip', title: `Database ${set.sqlDatabase}` }, `Branch ${set.branchLabel || 'not set'}`))),
    cont,
    h('div', { class: 'grid2' }, h('div', null, oneClick, newRun), h('div', null, readyCard, runsCard))));
}

async function refreshCases(ev) {
  const b = ev.currentTarget; b.disabled = true; b.textContent = 'Reading DevOps...';
  try {
    const r = await api('/api/cases/refresh', {});
    S.boot.cases = r.cases;
    toast(`Updated: Smoke ${r.cases.counts.Smoke}, Core ${r.cases.counts.Core}, Full ${r.cases.counts.Full}.`);
    renderHome();
  } catch (e) { toast('DevOps could not be read: ' + e.message + ' The saved case list is kept.', true); b.disabled = false; b.textContent = 'Update cases from DevOps'; }
}

async function openRun(id) {
  try {
    S.run = await api(`/api/run?id=${encodeURIComponent(id)}`);
    S.run.lastParams = S.run.lastParams || {}; S.run.figureChecks = S.run.figureChecks || [];
    const firstOpen = S.run.cases.find(c => !outcomeOf(c.id));
    S.caseId = (firstOpen || S.run.cases[0]).id;
    S.tab = 'execute';
    clearTimeout(S.auto.timer);
    S.auto = { timer: null, alive: false, wasAlive: false, status: null };
    await loadIntel(); await loadExplore();
    renderRun();
    pollAuto();
  } catch (e) { toast(e.message, true); }
}

/* ------------------------------------------------------------------ settings */
// The settings a mode still needs, shown before a run starts.
function settingsProblem(mode, ck) {
  modal(h('div', null, h('h2', null, `Settings missing for ${MODES[mode].name}`),
    h('ul', null, ck.errors.map(e => h('li', null, e))),
    (ck.warnings || []).length ? h('div', { class: 'box warn small' }, h('b', null, 'Warnings: '), ck.warnings.join(' ')) : null,
    h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }),
      h('button', { class: 'btn', onclick: closeModal }, 'Close'), h('button', { class: 'btn primary', onclick: () => { closeModal(); openSettings(); } }, 'Open Settings'))));
}

// Settings in layers: My settings (this Windows user), This PC, Team (shipped with the tool, read only),
// Application (read only). Team and Application values are changed in app\data by the QA lead.
function openSettings() {
  const s = S.boot.settings;
  const layers = s._layers || {};
  const inp = (k, ph) => h('input', { value: s[k] || '', placeholder: ph || '', 'data-k': k });
  const fields = {};
  const F = (label, k, ph, hint) => { fields[k] = inp(k, ph); return h('div', { class: 'field' }, h('label', null, label), fields[k], hint ? h('div', { class: 'hint' }, hint) : null); };
  const pwState = st => st === 'saved' ? 'Saved (leave empty to keep it)' : st === 'unreadable' ? 'Saved by another Windows user or PC: enter it again' : '';
  const pw = h('input', { type: 'password', placeholder: pwState(s.sqlPasswordState) || 'Only for mode A: the database password', autocomplete: 'new-password' });
  const mpw = h('input', { type: 'password', placeholder: pwState(s.mac1PasswordState) || 'Only needed if MAC1 asks to sign in', autocomplete: 'new-password' });
  const clear = { sql: false, mac1: false };
  const out = h('div');
  const collect = () => {
    const o = {};
    for (const [k, el] of Object.entries(fields)) o[k] = el.value.trim();
    if (pw.value) o.sqlPassword = pw.value; if (mpw.value) o.mac1Password = mpw.value;
    if (clear.sql) o.clearPassword = true; if (clear.mac1) o.clearMac1Password = true;
    return o;
  };
  const save = async (quiet) => {
    const r = await api('/api/settings', collect());
    S.boot.settings = r.settings; pw.value = ''; mpw.value = ''; clear.sql = false; clear.mac1 = false;
    if (!quiet) { toast('Settings saved for your Windows user.'); closeModal(); if (S.view === 'home') renderHome(); else renderRun(); }
  };
  const test = async () => {
    out.replaceChildren(h('p', { class: 'muted' }, 'Connecting...'));
    try {
      await save(true);
      const r = await api('/api/db/test', {});
      out.replaceChildren(h('div', { class: 'box', style: 'background:var(--pass-soft);border-color:#bfe3cc' },
        `Connected to ${r.database} on ${r.server} as ${r.login}. Server time ${r.time}.`));
    } catch (e) { out.replaceChildren(h('div', { class: 'box alert' }, 'Connection failed: ' + e.message)); }
  };
  const lookup = async (checkId) => {
    out.replaceChildren(h('p', { class: 'muted' }, 'Reading...'));
    try {
      await save(true);
      const r = await api(`/api/db/check?id=lookups`, { checkId, params: {}, caseCode: 'SETTINGS', meta: { runId: 'lookups', build: '', tester: s.testerName || '' } });
      out.replaceChildren(...r.queries.map(q => dbTable(q, 200)));
    } catch (e) { out.replaceChildren(h('div', { class: 'box alert' }, e.message)); }
  };
  const myStores = async () => {
    out.replaceChildren(h('p', { class: 'muted' }, 'Reading the stores of your branch...'));
    try {
      await save(true);
      const r = await api('/api/config/branch-stores', {});
      const ids = (r.info.stores || []).map(x => x.id);
      out.replaceChildren(h('div', { class: 'box small' },
        h('div', null, h('b', null, `Branch ${r.info.branchName || '(not found)'}: `), `${ids.length} store(s) linked in the database (InvStoreBranch).`),
        h('ul', null, (r.info.stores || []).map(x => h('li', null, `${x.name}${x.isDefault ? ' (default)' : ''}: ${x.id}`))),
        r.errors.length ? h('div', { style: 'color:var(--fail)' }, r.errors.join(' ')) : null,
        r.warnings.length ? h('div', { class: 'muted' }, r.warnings.join(' ')) : null,
        ids.length ? h('button', { class: 'btn small', onclick: () => { fields.storeIds.value = ids.join(', '); toast('Store IDs filled. Press Save.'); } }, 'Use these stores') : null));
    } catch (e) { out.replaceChildren(h('div', { class: 'box alert' }, e.message)); }
  };
  const fromMac1 = async () => {
    out.replaceChildren(h('p', { class: 'muted' }, 'Reading what MAC1 knows on this PC...'));
    try {
      const body = {}; ['branchLabel', 'branchId', 'storeIds', 'autoBay', 'mac1User', 'testerName'].forEach(k => { if (fields[k]) body[k] = fields[k].value; });
      const r = await api('/api/config/from-mac1', body);
      if (!r.ok) {
        out.replaceChildren(h('div', { class: 'box warn small' }, r.message,
          (r.choices || []).length ? h('div', { class: 'row', style: 'gap:6px;margin-top:6px' }, ...(r.choices || []).map(c => h('button', { class: 'btn small', onclick: () => { fields.branchLabel.value = c; fromMac1(); } }, c))) : null));
        return;
      }
      const ch = r.changes || {}; const keys = Object.keys(ch);
      keys.forEach(k => { if (fields[k]) fields[k].value = ch[k]; });
      const i = r.info || {};
      out.replaceChildren(h('div', { class: 'box small', style: 'background:var(--pass-soft);border-color:#bfe3cc' },
        h('div', null, h('b', null, `MAC1 on this PC: ${i.company}, branch ${i.branchName}`), ` (${i.branchId})`),
        h('div', null, `Stores: ${(i.stores || []).map(x => x.name + (x.isDefault ? ' (default)' : '')).join(', ') || 'none'}. Bays: ${(i.bays || []).join(', ') || 'none'}.${i.user ? ' MAC1 user: ' + i.user + '.' : ''}`),
        h('div', { style: 'margin-top:4px' }, keys.length ? h('b', null, `Filled: ${keys.join(', ')}. Press Save.`) : 'Your settings already match MAC1.'),
        (r.notes || []).length ? h('div', { class: 'muted' }, r.notes.join(' ')) : null,
        (i.stores || []).length && !keys.includes('storeIds') ? h('button', { class: 'btn small', style: 'margin-top:6px', onclick: () => { fields.storeIds.value = i.stores.map(x => x.id).join(', '); toast('All stores of the branch filled. Press Save.'); } }, 'Use all stores of the branch') : null));
    } catch (e) { out.replaceChildren(h('div', { class: 'box alert' }, e.message)); }
  };
  const ro = keys => h('ul', { class: 'team-list' }, keys.map(k => h('li', null, h('span', { class: 'muted' }, `${k}: `), h('b', null, s[k] || '(empty)'))));
  const teamKeys = Object.keys(layers).filter(k => layers[k] === 'team');
  const appKeys = Object.keys(layers).filter(k => layers[k] === 'app');
  const ck = s._check || {};
  const checkBox = m => { const c = ck[m]; if (!c) return null; return h('div', { class: 'box small ' + (c.ok ? '' : 'warn'), style: 'margin:4px 0' }, h('b', null, `${MODES[m].name}: `), c.ok ? 'ready.' : c.errors.join(' ')); };
  const notes = [...(s._notes || [])];
  modal(h('div', null,
    h('h2', null, 'Settings'),
    s._importNote ? h('div', { class: 'box small' }, h('b', null, 'Earlier settings: '), s._importNote) : null,
    notes.length ? h('div', { class: 'box warn small' }, h('b', null, 'Notes: '), notes.join(' ')) : null,
    checkBox('A'), checkBox('B'),
    h('h4', { style: 'margin:10px 0 8px' }, '1. My settings', h('span', { class: 'layer-tag' }, 'this Windows user only')),
    h('div', { class: 'small muted', style: 'margin-top:-4px;margin-bottom:6px' }, `Saved in ${s._userDir}. Another Windows user does not see or use them.`),
    h('div', { class: 'fields2' },
      F('Tester name', 'testerName', 'Your name'),
      F('Branch name (as MAC1 shows it in its header)', 'branchLabel', 'Your branch, as MAC1 shows it', 'Each QA engineer works on their own branch. Do not share a branch during a run.'),
      F('Branch ID', 'branchId', 'GUID of your branch', 'Mode A only: the DB checks read this branch. List branches shows them.'),
      F('Store IDs of my branch (comma separated)', 'storeIds', 'GUID, GUID', 'Mode A only. Stores of my branch fills them from the database.'),
      F('Bay', 'autoBay', 'Bay - 01', 'A bay of your branch; the first free bay is used when it is busy.'),
      F('MAC1 user (for sign-in)', 'mac1User', 'QA user', 'Used only when MAC1 shows the sign-in screen during an automatic run.'),
      h('div', { class: 'field' }, h('label', null, 'MAC1 password'), mpw, h('div', { class: 'hint' }, 'Encrypted for your Windows user on this PC only. ',
        s.mac1PasswordState !== 'none' ? h('button', { class: 'btn link danger', onclick: e => { clear.mac1 = true; mpw.placeholder = 'Will be removed when you press Save'; e.currentTarget.disabled = true; } }, 'Remove the saved MAC1 password') : null)),
      F('SQL login (mode A)', 'sqlUser', 'Read only SQL login'),
      h('div', { class: 'field' }, h('label', null, 'SQL password (mode A)'), pw, h('div', { class: 'hint' }, 'Encrypted for your Windows user on this PC only. ',
        s.sqlPasswordState !== 'none' ? h('button', { class: 'btn link danger', onclick: e => { clear.sql = true; pw.placeholder = 'Will be removed when you press Save'; e.currentTarget.disabled = true; } }, 'Remove the saved SQL password') : null))),
    h('div', { class: 'row', style: 'margin-bottom:12px;gap:6px' },
      h('button', { class: 'btn primary', onclick: fromMac1, title: 'Fills branch, Branch ID, stores, bay and MAC1 user from the data MAC1 keeps on this PC' }, 'Read from MAC1'),
      h('button', { class: 'btn', onclick: test }, 'Test connection'),
      h('button', { class: 'btn small', onclick: () => lookup('branches') }, 'List branches'),
      h('button', { class: 'btn small', onclick: myStores }, 'Stores of my branch'),
      h('span', { class: 'small muted' }, 'Read from MAC1 uses the data MAC1 keeps on this PC (no database). The other three use the database (mode A).')),
    out,
    h('h4', { style: 'margin:10px 0 8px' }, '2. This PC', h('span', { class: 'layer-tag' }, 'this PC')),
    h('div', { class: 'fields2' },
      F('MAC1 program file', 'mac1Exe', 'C:\\...\\Minerets.Shop.MacOne.exe', `Filled by itself when MAC1 is found. Saved in ${s._machineDir}.`)),
    h('h4', { style: 'margin:10px 0 8px' }, '3. Team settings', h('span', { class: 'layer-tag' }, 'shipped with the tool, read only')),
    h('div', { class: 'small muted', style: 'margin-top:-4px;margin-bottom:6px' }, 'The same for every QA engineer. The QA lead changes them in app\\data\\team.json and rebuilds the ZIP. The vehicles are shared by everyone.'),
    ro(teamKeys),
    h('h4', { style: 'margin:10px 0 8px' }, '4. Application', h('span', { class: 'layer-tag' }, 'read only')),
    ro(appKeys),
    h('div', { class: 'row', style: 'margin-top:14px' }, h('span', { class: 'spacer' }),
      h('button', { class: 'btn', onclick: closeModal }, 'Cancel'),
      h('button', { class: 'btn primary', onclick: () => save(false).catch(e => toast(e.message, true)) }, 'Save'))));
}

/* ------------------------------------------------------------------ run view */
function renderRun() {
  S.view = 'run';
  renderTop();
  const st = stats(null);
  const tabs = [
    ['prepare', '1. Prepare', ''], ['execute', '2. Execute', `${st.done}/${st.total}`],
    ['figures', '3. Dashboard figures', S.run.figures.length ? String(S.run.figures.length) : ''], ['finish', '4. Finish and report', ''],
  ];
  const bar = h('nav', { class: 'tabs' }, tabs.map(([k, label, count]) =>
    h('button', { class: 'tab' + (S.tab === k ? ' sel' : ''), onclick: () => { S.tab = k; renderRun(); } }, label, count ? h('span', { class: 'count' }, count) : null)));
  const body = S.tab === 'prepare' ? renderPrepare() : S.tab === 'figures' ? renderFigures() : S.tab === 'finish' ? renderFinish() : renderExecute();
  document.getElementById('app').replaceChildren(bar, body);
  if (S.tab === 'execute') { const sel = document.querySelector('.case-row.sel'); if (sel) sel.scrollIntoView({ block: 'nearest' }); }
}

/* ---------------------------------------------- prepare */
function renderPrepare() {
  const pi = S.boot.planInfo || {};
  const items = S.boot.flow.preparation.map(p => {
    const v = S.run.prep[p.key] || { done: false, note: '' };
    return h('div', { class: 'prep-item' },
      h('input', { type: 'checkbox', checked: v.done, onchange: e => { S.run.prep[p.key] = { ...v, done: e.target.checked }; v.done = e.target.checked; markDirty(); } }),
      h('div', { class: 'txt' }, p.text),
      h('input', { class: 'input', placeholder: 'Note (optional)', value: v.note, oninput: e => { v.note = e.target.value; S.run.prep[p.key] = v; markDirty(); } }));
  });
  return h('div', { class: 'page' },
    h('div', { class: 'grid2' },
      h('div', null,
        h('div', { class: 'card' }, h('h2', null, '1. Before you start'), items,
          h('div', { class: 'row', style: 'margin-top:14px' }, h('button', { class: 'btn primary', onclick: () => { S.tab = 'execute'; renderRun(); } }, 'Go to the cases'))),
        h('div', { class: 'card' }, h('h2', null, '2. Rules of the run'),
          h('ol', { style: 'margin:0;padding-left:20px' }, S.boot.flow.rules.map(r => h('li', { style: 'margin-bottom:6px' }, r))))),
      h('div', null,
        h('div', { class: 'card' }, h('h2', null, '3. Test data the plan needs'),
          pi.testData && pi.testData.length ? h('table', { class: 't' }, h('tbody', null, pi.testData.map(t => h('tr', null, h('td', null, t.text), h('td', { class: 'muted' }, t.where)))))
            : h('p', { class: 'muted' }, 'Not available.'),
          h('p', { class: 'small muted', style: 'margin:10px 0 0' }, `Test vehicles for this run: ${S.run.vehicles || 'not set'}. The steps of some cases name another plate; use the run vehicles.`)),
        h('div', { class: 'card' }, h('h2', null, '4. Known issues and excluded cases'),
          h('p', { class: 'small muted', style: 'margin-top:0' }, 'Not part of this run. A failure that matches one of these is a known issue, not a new finding.'),
          pi.excluded && pi.excluded.length ? h('table', { class: 't' }, h('thead', null, h('tr', null, h('th', null, 'Area'), h('th', null, 'Cases'), h('th', null, 'Reason'))),
            h('tbody', null, pi.excluded.map(x => h('tr', null, h('td', null, x.area), h('td', null, x.cases), h('td', null, x.reason))))) : h('p', { class: 'muted' }, 'None listed.')))));
}

/* ---------------------------------------------- execute */
// A section that opens and closes; its state is kept while you move between cases.
function section(key, title, badge, defOpen, ...body) {
  const open = key in S.secOpen ? S.secOpen[key] : defOpen;
  return h('details', { class: 'sec', open: open || null, ontoggle: e => { S.secOpen[key] = e.target.open; } },
    h('summary', null, h('span', { class: 'sec-title' }, title), badge !== null && badge !== undefined && badge !== '' ? h('span', { class: 'sec-badge' }, String(badge)) : null),
    h('div', { class: 'sec-body' }, ...body));
}

function renderExecute() {
  if (!S.caseId || !caseById(S.caseId)) S.caseId = S.run.cases[0] && S.run.cases[0].id;
  const sideList = h('div', { class: 'side-list' });
  const drawList = () => {
    const ft = S.filterText.toLowerCase();
    const shown = S.run.cases.filter(c => {
      const o = outcomeOf(c.id);
      if (S.filterStatus === 'open' && o) return false;
      if (S.filterStatus === 'auto' && !autoDef(c.code)) return false;
      if (!['all', 'open', 'auto'].includes(S.filterStatus) && o !== S.filterStatus) return false;
      return !ft || c.code.toLowerCase().includes(ft) || c.title.toLowerCase().includes(ft) || String(c.id).includes(ft);
    });
    const nodes = [];
    let lvl = null, grp = null;
    for (const c of shown) {
      if (c.level !== lvl) {
        lvl = c.level; grp = null;
        const s = stats(lvl);
        nodes.push(h('div', { class: 'lvl-head' }, h('span', null, lvl), h('span', { class: 'small muted' }, `${s.done} of ${s.total} done`, s.Failed ? h('span', { class: 'st fail', style: 'margin-left:6px' }, `${s.Failed} failed`) : null)));
      }
      if (c.group !== grp) { grp = c.group; nodes.push(h('div', { class: 'grp-head' }, c.groupName)); }
      const o = outcomeOf(c.id);
      const d = autoDef(c.code);
      nodes.push(h('button', { class: 'case-row' + (c.id === S.caseId ? ' sel' : ''), title: `${c.code} ${c.title}${o ? ' - ' + o : ''}`, onclick: () => { S.caseId = c.id; renderRun(); } },
        h('span', { class: 'dot ' + (o ? OC[o].cls : '') }), h('span', { class: 'code' }, c.code), h('span', { class: 'ttl' }, c.title),
        d ? h('span', { class: 'auto-tag' + (d.verified ? '' : ' new'), title: d.verified ? 'Automatic case, tried on MAC1' : 'Automatic case, not tried on MAC1 yet' }, d.verified ? 'A' : 'A?') : null));
    }
    sideList.replaceChildren(...(nodes.length ? nodes : [h('div', { class: 'empty' }, 'No case matches the filter.')]));
  };
  drawList();
  const search = h('input', { class: 'input', type: 'search', placeholder: 'Search code, title or DevOps ID', value: S.filterText, oninput: e => { S.filterText = e.target.value; drawList(); } });
  return h('div', { class: 'exec' },
    renderSumBar(),
    h('aside', { class: 'side' }, h('div', { class: 'side-tools' }, search), sideList),
    h('section', { class: 'main', id: 'caseMain' }, renderCase(caseById(S.caseId))));
}

// The bar above the cases: counts per result (click to filter the list) and the automatic run.
function renderSumBar() {
  const st = stats(null);
  const items = [['all', 'All', st.total, ''], ['open', 'No result', st.open, 'open'], ...OUTCOMES.map(o => [o.key, o.key, st[o.key], o.cls]), ['auto', 'Automatic', autoCodesInRun().length, 'auto']];
  const bar = h('span', { class: 'progress light big' });
  for (const o of OUTCOMES) if (st[o.key]) bar.append(h('span', { style: `width:${st[o.key] * 100 / st.total}%;background:var(--${o.cls})` }));
  return h('div', { class: 'sumbar' },
    h('div', { class: 'sum-progress' }, h('div', { class: 'sum-big' }, `${st.done}`, h('span', null, ` of ${st.total} done`)), bar),
    h('div', { class: 'filters' }, items.map(([k, label, n, cls]) => h('button', { class: `fchip ${cls}` + (S.filterStatus === k ? ' sel' : ''), onclick: () => { S.filterStatus = S.filterStatus === k && k !== 'all' ? 'all' : k; renderRun(); } },
      h('span', { class: 'fchip-n' }, String(n)), label))),
    autoPanel());
}

function renderCase(c) {
  if (!c) return h('div', { class: 'empty' }, 'No case selected.');
  const r = res(c.id);
  const idx = S.run.cases.indexOf(c);
  const last = S.boot.planInfo && S.boot.planInfo.lastResults ? S.boot.planInfo.lastResults[String(c.id)] : null;
  const lr = S.boot.planInfo && S.boot.planInfo.lastRun;
  const lastCls = last ? ((OUTCOMES.find(o => o.tsv === last.outcome || o.key === last.outcome) || {}).cls || 'none') : '';
  const smokeFail = stats('Smoke').Failed;
  const d = autoDef(c.code);
  const go = n => { const x = S.run.cases[idx + n]; if (x) { S.caseId = x.id; renderRun(); document.getElementById('caseMain').scrollTop = 0; } };
  const stepsDone = Object.values(r.steps || {}).filter(Boolean).length;
  return h('div', { class: 'case' },
    smokeFail && c.level !== 'Smoke' ? h('div', { class: 'box alert small' }, h('b', null, 'A Smoke case failed. '), 'Plan rule: the build is rejected. Results here are for information only.') : null,
    h('div', { class: 'case-head' },
      h('div', { style: 'min-width:0' },
        h('div', { class: 'case-code' }, c.code),
        h('h2', null, c.title),
        h('div', { class: 'case-meta' },
          h('span', { class: 'badge ' + c.level }, c.level), h('span', null, c.groupName),
          c.priority ? h('span', null, `Priority ${c.priority}`) : null,
          h('a', { href: devopsLink(c.id), target: '_blank', rel: 'noopener' }, `DevOps ${c.id}`),
          last && lr ? h('span', { title: last.comment || '' }, `Run ${lr.run}: `, h('span', { class: 'st ' + lastCls }, last.outcome)) : null)),
      h('div', { class: 'row nav-mini' }, h('span', { class: 'small muted' }, `${idx + 1} / ${S.run.cases.length}`),
        h('button', { class: 'btn small', disabled: idx === 0, onclick: () => go(-1) }, 'Previous'), h('button', { class: 'btn small', disabled: idx === S.run.cases.length - 1, onclick: () => go(1) }, 'Next'))),
    renderOutcome(c, r),
    intelFor(c.code).length ? section('intel', 'Execution intelligence (recovery and decisions)', String(intelFor(c.code).length), intelFor(c.code).some(x => ['Potential Risk', 'Unexpected Behavior'].includes(x.classification)), intelTable(intelFor(c.code))) : null,
    renderEvidence(c, r),
    renderDb(c, r),
    c.steps && c.steps.length ? section('steps', 'Steps', stepsDone ? `${stepsDone} of ${c.steps.length} marked` : `${c.steps.length}`, !r.outcome && !d, renderSteps(c, r)) : null,
    c.description || (last && lr) ? section('info', 'Preconditions and last run', '', false,
      c.description ? h('div', { class: 'pre small' }, c.description) : null,
      last && lr ? h('div', { class: 'small', style: 'margin-top:10px' }, h('b', null, `Last regression run ${lr.run} (${lr.date}, build ${lr.build}): `), h('span', { class: 'st ' + lastCls }, last.outcome), ' ', last.comment) : null) : null,
    h('div', { class: 'navbar' }, h('button', { class: 'btn', disabled: idx === 0, onclick: () => go(-1) }, 'Previous case'),
      h('button', { class: 'btn primary', disabled: idx === S.run.cases.length - 1, onclick: () => go(1) }, 'Next case')));
}
/* ---------------------------------------------- automatic run */
function autoDef(code) { return (S.boot.auto || []).find(a => a.code === code); }
function autoCodesInRun() { const inRun = new Set(S.run.cases.map(c => c.code)); return (S.boot.auto || []).filter(a => inRun.has(a.code)).map(a => a.code); }
function autoFlowUpTo(code) {
  const d = autoDef(code); if (!d) return [];
  const list = (S.boot.auto || []).filter(a => a.flow === d.flow);
  return list.slice(0, list.findIndex(a => a.code === code) + 1).map(a => a.code);
}
// A run made before the execution modes gets its mode once, before its first automatic run.
function askRunMode() {
  return new Promise(resolve => {
    let done = false;
    const finish = v => { if (done) return; done = true; S.modalCleanup = null; closeModal(); resolve(v); };
    S.modalCleanup = () => finish('');
    modal(h('div', null, h('h2', null, 'Choose the execution mode of this run'),
      h('p', { class: 'small muted' }, 'This run was made before the execution modes. The mode is saved with the run and cannot change later.'),
      ['A', 'B'].map(m => h('div', { class: 'mode-tile', style: 'margin:6px 0' }, h('div', { class: 'mt-name' }, MODES[m].name), h('div', { class: 'mt-text' }, MODES[m].text),
        h('button', { class: 'btn small primary', style: 'margin-top:6px', onclick: () => finish(m) }, `Use ${MODES[m].short}`))),
      h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn', onclick: () => finish('') }, 'Cancel'))));
  });
}
async function startAuto(codes) {
  if (!codes.length || S.auto.alive) return;
  if (!modeOf(S.run)) {
    const m = await askRunMode();
    if (!m) return;
    S.run.mode = m; if (m === 'B') { S.run.database = ''; S.run.server = ''; }
    S.dirty = true; await saveRun(); renderRun();
  }
  const mode = modeOf(S.run);
  const plate = S.boot.settings.autoPlate || '';
  // First: is MAC1 installed on this PC (and where), and can the QA database be reached?
  let pre;
  toast(mode === 'B' ? 'Looking for MAC1 on this PC (mode B: no database)...' : 'Looking for MAC1 on this PC and testing the database...');
  try { pre = await api(`/api/auto/precheck?id=${encodeURIComponent(S.run.id)}`, {}); }
  catch (e) { toast('The check before the automatic run failed: ' + e.message, true); return; }
  if (!pre.mac1.found) {
    modal(h('div', null, h('h2', null, 'MAC1 is not installed on this PC'),
      h('p', null, 'The tool did not find the MAC1 application on this computer, so the automatic cases cannot run.'),
      h('p', { class: 'small muted' }, 'Looked in: ' + (pre.mac1.searched || []).join(', ') + '.'),
      h('p', null, 'Install MAC1, or open Settings and enter its program file (Minerets.Shop.MacOne.exe), then try again. The guided cases can still be done by hand.'),
      h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn', onclick: () => { closeModal(); openSettings(); } }, 'Open Settings'), h('button', { class: 'btn primary', onclick: closeModal }, 'OK'))));
    return;
  }
  const ck = (pre.config || {})[mode];
  if (ck && !ck.ok) { settingsProblem(mode, ck); return; }
  if (mode === 'A' && !pre.db.ok) {
    modal(h('div', null, h('h2', null, 'Mode A needs the QA database'),
      h('p', null, `The database cannot be used from this PC: ${pre.db.message}`),
      h('p', null, 'This run is in mode A (Execute Full Regression), so it cannot start. Fix the database settings, or start a new run in mode B (Execute Without DB Checks).'),
      h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn', onclick: () => { closeModal(); openSettings(); } }, 'Open Settings'), h('button', { class: 'btn primary', onclick: closeModal }, 'OK'))));
    return;
  }
  // The MAC1 user, used when MAC1 asks to sign in during the run.
  const cred = await askMac1Login();
  if (!cred) return;
  const screenLine = pre.screen && !pre.screen.tried ? `\n${pre.screen.text}\n` : '';
  if (pre.screen && !pre.screen.ok) {
    modal(h('div', null, h('h2', null, 'The screen is too small for the automatic cases'), h('p', null, pre.screen.text),
      h('p', { class: 'small muted' }, 'The guided cases can still be done by hand.'),
      h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn primary', onclick: closeModal }, 'OK'))));
    return;
  }
  const pcWarn = ((pre.pc || {}).items || []).filter(x => !x.ok).map(x => `WARNING, ${x.name}: ${x.text}`);
  const pcLine = pcWarn.length ? `\n${pcWarn.join('\n')}\n` : '';
  const appLine = `MAC1: ${pre.mac1.path || 'found'} (${pre.mac1.running ? 'open' : 'the tool opens it'}).`;
  const dbLine = mode === 'B' ? 'Mode B, Execute Without DB Checks: no database connection is made. Every case runs through MAC1; database validations are reported as Not Verified.'
    : `Mode A, Execute Full Regression. Database: ${pre.db.database}, DB checks on.`;
  const ok = confirm(`The tool will now drive MAC1 by itself for ${codes.length} case(s):\n${codes.join(', ')}\n\n${appLine}\n${dbLine}\n${screenLine}${pcLine}\n` +
    `It works on the QA vehicle ${plate} (work orders, invoices and returns in the QA environment) and checks the screen${mode === 'A' ? ' and the database' : ''}.\n\n` +
    'Do not use the mouse or keyboard until it finishes: using them stops the run. Continue?');
  if (!ok) return;
  S.dirty = true; await saveRun();
  try {
    const r = await api(`/api/auto/start?id=${encodeURIComponent(S.run.id)}`, { codes, build: S.run.build, tester: S.run.tester, mac1User: cred.user, mac1Password: cred.password, remember: cred.remember });
    cred.password = '';
    if (r.settings) S.boot.settings = r.settings;
    S.auto.alive = true; S.auto.wasAlive = true;
    toast('Automatic run started. Keep your hands off the mouse and keyboard.');
    drawAutoPanel();
    S.auto.timer = setTimeout(pollAuto, 1500);
  } catch (e) { toast('Could not start the automatic run: ' + e.message, true); }
}
// Asks for the MAC1 user name and password before an automatic run. Resolves to
// { user, password, remember } or null (Cancel). An empty password keeps the saved one.
function askMac1Login() {
  return new Promise(resolve => {
    const s = S.boot.settings;
    const user = h('input', { value: s.mac1User || '', placeholder: 'MAC1 user name', autocomplete: 'off' });
    const pass = h('input', { type: 'password', placeholder: s.mac1PasswordSaved ? 'Saved on this PC (leave empty to use it)' : 'MAC1 password', autocomplete: 'new-password' });
    const remember = h('input', { type: 'checkbox', checked: s.mac1PasswordSaved || !s.mac1User });
    const err = h('div', { class: 'small', style: 'color:var(--fail);min-height:18px' });
    let done = false;
    const finish = v => { if (done) return; done = true; S.modalCleanup = null; closeModal(); resolve(v); };
    const ok = () => {
      const u = user.value.trim(); const p = pass.value;
      if (!u) { err.textContent = 'Enter the MAC1 user name.'; user.focus(); return; }
      if (!p && !(s.mac1PasswordSaved && u === (s.mac1User || ''))) { err.textContent = 'Enter the MAC1 password.'; pass.focus(); return; }
      finish({ user: u, password: p, remember: remember.checked });
    };
    pass.addEventListener('keydown', e => { if (e.key === 'Enter') ok(); });
    S.modalCleanup = () => finish(null);
    modal(h('div', null,
      h('h2', null, 'Sign in to MAC1 for the automatic run'),
      h('p', { class: 'small muted', style: 'margin-top:0' }, 'The tool signs in with this user when MAC1 shows the sign-in screen during the run. Use the QA user of the QA company.'),
      h('div', { class: 'field' }, h('label', null, 'MAC1 user name'), user),
      h('div', { class: 'field' }, h('label', null, 'MAC1 password'), pass),
      h('label', { class: 'row small', style: 'gap:8px;margin:6px 0 4px' }, remember, 'Remember on this PC (saved encrypted for your Windows user only)'),
      h('div', { class: 'small muted' }, 'Not remembered: the password is used for this run only and then removed. It is never written in the run, the log or the report.'),
      err,
      h('div', { class: 'row', style: 'margin-top:12px' }, h('span', { class: 'spacer' }),
        h('button', { class: 'btn', onclick: () => finish(null) }, 'Cancel'),
        h('button', { class: 'btn primary', onclick: ok }, 'Continue'))));
    setTimeout(() => (user.value ? pass : user).focus(), 50);
  });
}

async function stopAuto() {
  try { await api(`/api/auto/stop?id=${encodeURIComponent(S.run.id)}`, {}); toast('Stopping after the current step...'); } catch (e) { toast(e.message, true); }
}
async function pollAuto() {
  clearTimeout(S.auto.timer);
  if (!S.run) return;
  const runId = S.run.id;
  let j;
  try { j = await api(`/api/auto/status?id=${encodeURIComponent(runId)}`); }
  catch { S.auto.timer = setTimeout(pollAuto, 4000); return; }
  if (!S.run || S.run.id !== runId) return;
  S.auto.status = j.status; S.auto.alive = j.alive;
  const changed = mergeAuto(j.results);
  if (S.view === 'run') { if (changed) rerenderCase(); else drawAutoPanel(); }
  S.auto.polls = (S.auto.polls || 0) + 1;
  if (j.alive && S.auto.polls % 10 === 0) loadIntel();
  if (j.alive) { S.auto.wasAlive = true; S.auto.timer = setTimeout(pollAuto, 2000); }
  else if (S.auto.wasAlive) {
    S.auto.wasAlive = false;
    const st = j.status || {};
    if (st.state === 'noapp') modal(h('div', null, h('h2', null, 'MAC1 is not installed on this PC'), h('p', null, st.message),
      h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn primary', onclick: closeModal }, 'OK'))));
    else if (st.state === 'starting') toast('The automatic run could not start. Close the tool, start it again and retry.', true);
    else { await loadIntel(); await loadExplore(); offerWordReport(st); }
    if (S.view === 'run') rerenderCase();
  }
}
// Copies the automatic results into the run: outcome, comment, steps, screenshots, DB results, bug draft.
function mergeAuto(results) {
  let changed = false;
  for (const [code, x] of Object.entries(results || {})) {
    const c = S.run.cases.find(k => k.code === code);
    if (!c || !x || !x.finishedAt) continue;
    const r = res(c.id);
    if (r.auto && r.auto.finishedAt === x.finishedAt) continue;
    r.outcome = x.outcome || ''; r.comment = x.comment || '';
    r.steps = { ...(x.steps || {}) };
    const have = new Set(r.evidence.map(e => e.file));
    for (const e of x.evidence || []) if (!have.has(e.file)) r.evidence.push(e);
    const haveDb = new Set(r.db.map(d => d.sql));
    for (const d of (x.db || []).slice().reverse()) {
      if (haveDb.has(d.sql)) continue;
      for (const q of d.queries || []) q.rows = (q.rows || []).slice(0, 50);
      r.db.unshift(d);
    }
    if (x.outcome === 'Failed' && x.bug) r.bug = { title: x.bug.title, severity: x.bug.severity };
    r.auto = { finishedAt: x.finishedAt, startedAt: x.startedAt, checks: x.checks || [], coverage: x.coverage || null };
    r.updatedAt = nowText();
    changed = true;
  }
  if (changed) markDirty();
  return changed;
}
function autoPanel() { const box = h('div', { id: 'autoPanel', class: 'auto-panel' }); fillAutoPanel(box); return box; }
function drawAutoPanel() { const b = document.getElementById('autoPanel'); if (b) fillAutoPanel(b); }
function fillAutoPanel(box) {
  const codes = autoCodesInRun();
  const st = S.auto.status;
  const notTried = codes.filter(k => !autoDef(k).verified).length;
  if (S.auto.alive && st && st.paused) {
    // Phase 2 step 2.3: wrong company or branch. The run waits for the user and checks again on Resume.
    const p = st.paused;
    box.className = 'auto-panel live paused';
    box.replaceChildren(
      h('div', { class: 'ap-main' },
        h('div', { class: 'ap-title' }, h('span', { class: 'pulse' }), 'Automatic run paused: wrong company or branch'),
        h('div', { class: 'small' }, h('b', null, 'Expected: '), `${p.expectedCompany}, branch ${p.expectedBranch}`, '   ', h('b', null, 'MAC1 shows: '), `${p.actualCompany || '?'}, branch ${p.actualBranch || '?'}`),
        h('div', { class: 'small muted' }, p.reason), h('div', { class: 'small muted' }, p.explain)),
      h('div', { class: 'row' },
        h('button', { class: 'btn small primary', onclick: async () => { try { await api(`/api/auto/resume?id=${encodeURIComponent(S.run.id)}`, {}); toast('Checking the session again...'); } catch (e) { toast(e.message, true); } } }, 'Resume'),
        h('button', { class: 'btn small danger', onclick: stopAuto }, 'Stop')));
    return;
  }
  if (S.auto.alive) {
    const last = st && st.log ? (st.log[st.log.length - 1] || '').replace(/^\d\d:\d\d:\d\d\s+/, '') : '';
    const paused = /^Paused/.test(last);
    box.className = 'auto-panel live' + (paused ? ' paused' : '');
    box.replaceChildren(
      h('div', { class: 'ap-main' },
        h('div', { class: 'ap-title' }, h('span', { class: 'pulse' }), paused ? 'Automatic run paused' : 'Automatic run working', st ? h('span', { class: 'muted' }, ` ${st.finished} of ${st.total}`) : null),
        h('div', { class: 'ap-line', title: last }, st && st.current ? `${st.current}  ${last}` : 'Starting MAC1...')),
      h('div', { class: 'row' }, h('button', { class: 'btn small danger', onclick: stopAuto }, 'Stop'), h('button', { class: 'btn small', onclick: showAutoLog }, 'Log')));
  } else {
    box.className = 'auto-panel';
    const lastTxt = st ? `Last run: ${st.state}${st.message ? ', ' + st.message : ''}` : 'Cases marked A run by themselves on MAC1.';
    box.replaceChildren(
      h('div', { class: 'ap-main' },
        h('div', { class: 'ap-title' }, `Automatic: ${codes.length} cases`, notTried ? h('span', { class: 'auto-tag new', style: 'margin-left:6px', title: 'Not tried on MAC1 yet: a mismatch there gives Needs investigation' }, `${notTried} A?`) : null),
        h('div', { class: 'ap-line muted', title: lastTxt }, lastTxt)),
      h('div', { class: 'row' },
        st ? h('button', { class: 'btn small', onclick: showAutoLog }, 'Log') : null,
        h('button', { class: 'btn small', title: 'Phase 3: tabs, filters, search and menu only; no business action, no database', onclick: startExplore }, 'Explore MAC1 (safe)'),
        h('button', { class: 'btn primary', disabled: !codes.length, onclick: () => startAuto(codes) }, 'Run automatic cases')));
  }
}function showAutoLog() {
  const st = S.auto.status || { log: [] };
  modal(h('div', null, h('h2', null, 'Automatic run log'), h('div', { class: 'small muted' }, `${st.state || ''}. ${st.message || ''}`),
    h('pre', { class: 'log' }, (st.log || []).join('\n')),
    h('div', { class: 'row', style: 'margin-top:10px' }, h('span', { class: 'spacer' }), h('button', { class: 'btn', onclick: closeModal }, 'Close'))));
}
function rerenderCase() { const m = document.getElementById('caseMain'); if (!m) return; const top = m.scrollTop; renderRun(); const m2 = document.getElementById('caseMain'); if (m2) m2.scrollTop = top; }

function renderSteps(c, r) {
  const rows = [];
  let shared = null;
  c.steps.forEach((s, i) => {
    if ((s.shared || null) !== shared) { shared = s.shared || null; if (shared) rows.push(h('tr', { class: 'shared' }, h('td', { colspan: 4 }, `Shared steps: ${shared}`))); }
    const m = r.steps[i] || '';
    const mk = (val, label) => h('button', { class: `mk ${val}` + (m === val ? ' on' : ''), title: label, onclick: () => { r.steps[i] = m === val ? '' : val; markDirty(); rerenderCase(); } }, label);
    rows.push(h('tr', { class: m ? 'marked ' + m : '' }, h('td', { class: 'n' }, String(i + 1)), h('td', { class: 'pre' }, s.action), h('td', { class: 'pre' }, s.expected),
      h('td', { class: 'mark' }, mk('pass', 'OK'), ' ', mk('fail', 'Fail'))));
  });
  return h('table', { class: 't steps' }, h('thead', null, h('tr', null, h('th', null, '#'), h('th', null, 'Action'), h('th', null, 'Expected result'), h('th', null, ''))), h('tbody', null, rows));
}

// The result card at the top of a case: the result, what the automatic run found, the notes and the bug draft.
function renderOutcome(c, r) {
  const o = r.outcome;
  const cls = o ? OC[o].cls : 'open';
  const d = autoDef(c.code);
  const checks = (r.auto && r.auto.checks) || [];
  const bad = checks.filter(k => !k.ok);
  const upTo = d ? autoFlowUpTo(c.code) : [];
  const needsReason = ['Failed', 'Blocked', 'Needs investigation', 'Not run'].includes(o);
  const comment = h('textarea', { rows: Math.min(8, Math.max(3, String(r.comment || '').split('\n').length + 1)), placeholder: 'Actual result: values seen, document numbers (WO, invoice, return), messages.', value: r.comment || '',
    oninput: e => { r.comment = e.target.value; r.updatedAt = nowText(); markDirty(); } });
  const failBox = o === 'Failed' ? h('div', { class: 'bugdraft' },
    h('div', { class: 'small', style: 'font-weight:600;margin-bottom:6px' }, 'Bug draft (stays in the report, never opened on DevOps)'),
    h('div', { class: 'fields2' },
      h('div', { class: 'field' }, h('label', null, 'Draft title'), h('input', { value: r.bug.title || `MAC1 - ${c.groupName} | `, oninput: e => { r.bug.title = e.target.value; markDirty(); } })),
      h('div', { class: 'field' }, h('label', null, 'Severity'), h('select', { onchange: e => { r.bug.severity = e.target.value; markDirty(); } },
        h('option', { value: '' }, 'Choose'), SEVERITIES.map(s => h('option', { value: s, selected: r.bug.severity === s }, s)))))) : null;
  const checkTable = checks.length ? h('table', { class: 't' },
    h('thead', null, h('tr', null, h('th', null, 'Check'), h('th', { class: 'num' }, 'Expected'), h('th', { class: 'num' }, 'Actual'), h('th', null, ''))),
    h('tbody', null, checks.map(k => h('tr', { class: k.ok ? '' : 'bad' }, h('td', null, k.what), h('td', { class: 'num' }, k.expected), h('td', { class: 'num' }, k.actual),
      h('td', null, h('span', { class: 'st ' + (k.ok ? 'pass' : 'fail') }, k.ok ? 'OK' : 'Mismatch')))))) : null;
  return h('div', { class: `result-card ${cls}` },
    h('div', { class: 'rc-top' },
      h('span', { class: `pill ${cls}` }, o || 'No result yet'),
      checks.length ? h('span', { class: 'st ' + (bad.length ? 'fail' : 'pass') }, bad.length ? `${bad.length} of ${checks.length} checks differ` : `${checks.length} checks OK`) : null,
      r.auto ? h('span', { class: 'small muted' }, `automatic run ${r.auto.finishedAt}`) : null,
      h('span', { class: 'spacer' }),
      d ? h('span', { class: 'auto-tag' + (d.verified ? '' : ' new'), title: d.verified ? 'Tried on MAC1' : 'Not tried on MAC1 yet' }, d.partial ? 'Partly automatic' : d.verified ? 'Automatic' : 'Automatic, not tried yet') : null,
      d ? h('button', { class: 'btn small primary', disabled: S.auto.alive, title: upTo.length > 1 ? `Runs ${upTo.join(', ')}: the cases of its flow up to this one` : 'Runs this case on MAC1', onclick: () => startAuto(upTo) },
        upTo.length > 1 ? `Run automatically (${upTo.length})` : 'Run automatically') : null),
    bad.length ? h('ul', { class: 'mismatch' }, bad.map(k => h('li', null, h('b', null, k.what), ` expected ${k.expected}, actual ${k.actual}`))) : null,
    coverageLine(r),
    d && d.partial ? h('div', { class: 'small muted' }, 'The tool does the automatic part; finish the remaining step by hand and set the result.') : null,
    h('div', { class: 'outcomes' }, OUTCOMES.map(x => h('button', { class: `oc ${x.cls}` + (o === x.key ? ' on' : ''),
      onclick: () => {
        r.outcome = r.outcome === x.key ? '' : x.key; r.updatedAt = nowText();
        if (r.outcome === 'Failed' && !r.bug.title) r.bug.title = `MAC1 - ${c.groupName} | `;
        markDirty();
        if (r.outcome === 'Failed' && c.level === 'Smoke') toast('A Smoke case failed: the build is rejected by the plan rule. Stop and report.', true);
        if (r.outcome === 'Passed' && !(r.evidence.length || r.db.length)) toast('Passed without evidence: add a screenshot, and a DB check for figures.', true);
        rerenderCase();
      } }, x.key))),
    h('div', { class: 'field', style: 'margin-bottom:0' }, h('label', null, needsReason ? 'Actual result and reason (required)' : 'Actual result and notes'), comment),
    failBox,
    checkTable ? section('checks', 'All checks of the automatic run', String(checks.length), bad.length > 0, checkTable) : null);
}
// UI result and database coverage side by side, never merged into one Pass.
function coverageLine(r) {
  const v = coverageOf(r);
  if (!v) return null;
  const nv = v.notVerified || [];
  return h('div', { class: 'cov-line' }, h('b', null, 'Database validation coverage: '),
    v.mode === 'B' ? 'mode B, no database connection. ' : '',
    `${v.uiChecks} screen check(s), ${v.dbChecks} database check(s) made (${v.dbQueries} quer${v.dbQueries === 1 ? 'y' : 'ies'})`,
    nv.length ? h('span', null, ', ', h('b', { style: 'color:var(--uiok)' }, `${nv.length} Not Verified`), `: ${nv.join(', ')}.`) : '.');
}
function renderEvidence(c, r) {
  const cap = h('input', { class: 'input', placeholder: 'Caption: what the next screenshot shows or what to check', value: S.captionDraft || '', oninput: e => { S.captionDraft = e.target.value; } });
  const body = (extra) => ({ caseCode: c.code, devopsId: c.id, caseTitle: c.title, caption: cap.value.trim(), build: S.run.build, tester: S.run.tester, runId: S.run.id, ...extra });
  const added = (x, source) => {
    r.evidence.push({ file: x.file, raw: x.raw, caption: cap.value.trim(), at: x.at, source });
    S.captionDraft = ''; markDirty(); toast(`Saved ${x.file.split('/').pop()}`); rerenderCase();
  };
  const capture = async (mode, btn) => {
    if (S.busy) return;
    S.busy = true; const t = btn.textContent; btn.disabled = true;
    btn.textContent = mode === 'mac1' ? 'Capturing MAC1...' : 'Switch to the window now...';
    try { added(await api(`/api/evidence/capture?id=${encodeURIComponent(S.run.id)}`, body({ mode, delay: mode === 'screen' ? 3 : 0 })), mode); }
    catch (e) { toast(e.message, true); }
    finally { S.busy = false; btn.disabled = false; btn.textContent = t; }
  };
  S.pasteTarget = async (dataUrl) => {
    try { added(await api(`/api/evidence/paste?id=${encodeURIComponent(S.run.id)}`, body({ dataUrl })), 'paste'); } catch (e) { toast(e.message, true); }
  };
  const thumbs = r.evidence.map((e, i) => h('div', { class: 'thumb' },
    h('img', { src: `/runs/${encodeURIComponent(S.run.id)}/${e.file}?v=${encodeURIComponent(e.edited || e.at)}`, alt: e.caption || e.file, loading: 'lazy', onclick: () => window.open(`/runs/${encodeURIComponent(S.run.id)}/${e.file}`, '_blank') }),
    h('div', { class: 'cap' }, e.caption ? h('div', { class: 'cap-text' }, e.caption) : null, h('div', { class: 'faint' }, e.file.split('/').pop(), e.source === 'auto' ? ' (automatic)' : ''),
      h('div', { class: 'row faint', style: 'margin-top:4px;gap:6px' }, (e.at || '').slice(11, 16), h('span', { class: 'spacer' }),
        h('button', { class: 'btn link', onclick: () => openHighlight(c, r, e) }, 'Highlight'),
        h('a', { href: `/runs/${encodeURIComponent(S.run.id)}/${e.raw}`, target: '_blank' }, 'Original'),
        h('button', { class: 'btn link danger', onclick: async () => {
          if (!confirm('Remove this screenshot from the case? The files are moved to evidence\\removed.')) return;
          try { await api(`/api/evidence/remove?id=${encodeURIComponent(S.run.id)}`, { files: [e.file, e.raw] }); r.evidence.splice(i, 1); markDirty(); rerenderCase(); } catch (er) { toast(er.message, true); }
        } }, 'Remove')))));
  let b1, b2;
  return section('evidence', 'Screenshots', r.evidence.length ? String(r.evidence.length) : '0', true,
    h('div', { class: 'ev-tools' }, cap,
      b1 = h('button', { class: 'btn small', onclick: () => capture('mac1', b1) }, 'Capture MAC1'),
      b2 = h('button', { class: 'btn small', title: 'Switch to the window you want within 3 seconds', onclick: () => capture('screen', b2) }, 'Capture screen (3 s)')),
    h('div', { class: 'small faint', style: 'margin-top:6px' }, 'Or press Ctrl+V to paste a screenshot. A caption band is added below the image; the original is kept.'),
    thumbs.length ? h('div', { class: 'thumbs' }, thumbs) : null);
}

function openHighlight(c, r, e) {
  const rects = (e.rects || []).map(x => ({ ...x }));
  const img = h('img', { src: `/runs/${encodeURIComponent(S.run.id)}/${e.raw}`, draggable: 'false', style: 'display:block;max-width:100%;max-height:60vh;user-select:none' });
  const layer = h('div', { style: 'position:relative;display:inline-block;cursor:crosshair;border:1px solid var(--line2)' }, img);
  const capIn = h('input', { class: 'input', value: e.caption || '', placeholder: 'What this screenshot shows or what to check' });
  const info = h('span', { class: 'small muted' });
  const draw = () => {
    layer.querySelectorAll('.hl').forEach(n => n.remove());
    const k = img.clientWidth / (img.naturalWidth || 1);
    for (const x of rects) layer.append(h('div', { class: 'hl', style: `position:absolute;left:${x.x * k}px;top:${x.y * k}px;width:${x.w * k}px;height:${x.h * k}px;border:3px solid #dc2626;pointer-events:none` }));
    info.textContent = rects.length ? `${rects.length} box(es)` : 'Drag on the image to draw a box around the value to check.';
  };
  img.onload = draw;
  let start = null, live = null;
  const pos = ev => { const b = img.getBoundingClientRect(); return { x: Math.min(Math.max(ev.clientX - b.left, 0), b.width), y: Math.min(Math.max(ev.clientY - b.top, 0), b.height) }; };
  layer.addEventListener('mousedown', ev => { ev.preventDefault(); start = pos(ev); live = h('div', { class: 'hl', style: 'position:absolute;border:3px dashed #dc2626;pointer-events:none' }); layer.append(live); });
  const move = ev => { if (!start) return; const p = pos(ev); Object.assign(live.style, { left: Math.min(p.x, start.x) + 'px', top: Math.min(p.y, start.y) + 'px', width: Math.abs(p.x - start.x) + 'px', height: Math.abs(p.y - start.y) + 'px' }); };
  const up = ev => {
    if (!start) return;
    const p = pos(ev); const k = (img.naturalWidth || 1) / img.clientWidth;
    const box = { x: Math.round(Math.min(p.x, start.x) * k), y: Math.round(Math.min(p.y, start.y) * k), w: Math.round(Math.abs(p.x - start.x) * k), h: Math.round(Math.abs(p.y - start.y) * k) };
    start = null;
    if (box.w > 6 && box.h > 6) rects.push(box);
    draw();
  };
  document.addEventListener('mousemove', move); document.addEventListener('mouseup', up);
  S.modalCleanup = () => { document.removeEventListener('mousemove', move); document.removeEventListener('mouseup', up); };
  const save = async () => {
    try {
      const x = await api(`/api/evidence/annotate?id=${encodeURIComponent(S.run.id)}`, { file: e.file, raw: e.raw, rects, caseCode: c.code, devopsId: c.id, caseTitle: c.title,
        caption: capIn.value.trim(), build: S.run.build, tester: S.run.tester, runId: S.run.id, capturedAt: (e.at || '').slice(0, 16) });
      e.rects = rects; e.caption = capIn.value.trim(); e.edited = x.at;
      markDirty(); closeModal(); toast('Highlight saved. The original image is unchanged.'); rerenderCase();
    } catch (er) { toast(er.message, true); }
  };
  modal(h('div', null,
    h('h2', null, `Highlight: ${e.file.split('/').pop()}`),
    h('p', { class: 'small muted', style: 'margin-top:0' }, 'Draw a box around the field or value being checked. The boxes and the caption are drawn on the copy; the original (_raw) file is never changed.'),
    h('div', { style: 'text-align:center;margin-bottom:12px' }, layer),
    h('div', { class: 'field' }, h('label', null, 'Caption: what it shows and what to check'), capIn),
    h('div', { class: 'row' }, info, h('span', { class: 'spacer' }),
      h('button', { class: 'btn', onclick: () => { rects.pop(); draw(); } }, 'Undo last box'),
      h('button', { class: 'btn', onclick: () => { rects.length = 0; draw(); } }, 'Clear'),
      h('button', { class: 'btn', onclick: closeModal }, 'Cancel'),
      h('button', { class: 'btn primary', onclick: save }, 'Save'))));
  if (img.complete) draw();
}

function dbTable(q, limit) {
  const rows = q.rows.slice(0, limit || 50);
  return h('div', { class: 'dbq' },
    h('div', { class: 'row small' }, h('b', null, q.title), h('span', { class: 'muted' }, `${q.total} row(s)` + (q.total > rows.length ? `, first ${rows.length} shown` : '')), h('span', { class: 'spacer' }),
      q.csv && S.run ? h('a', { href: `/runs/${encodeURIComponent(S.run.id)}/${q.csv}`, target: '_blank' }, 'CSV') : null),
    q.total ? h('div', { class: 'tbl-wrap' }, h('table', { class: 't' }, h('thead', null, h('tr', null, q.columns.map(x => h('th', null, x)))),
      h('tbody', null, rows.map(rw => h('tr', null, rw.map(v => h('td', { title: v ?? '' }, v === null ? h('span', { class: 'faint' }, 'NULL') : v))))))) : h('div', { class: 'faint small' }, 'No rows.'));
}

function checkForm(check, onDone, caseCode) {
  const inputs = {};
  const form = h('div', { class: 'row', style: 'align-items:flex-end;margin-top:10px' });
  for (const p of check.params) {
    const def = S.run.lastParams[p.name] ?? (p.default === 'today' ? today() : '');
    inputs[p.name] = h('input', { class: 'input', type: p.type === 'date' ? 'date' : 'text', placeholder: p.placeholder || '', value: p.type === 'date' && !def ? today() : def, style: 'width:220px' });
    form.append(h('div', { class: 'field', style: 'margin:0' }, h('label', null, p.label + (p.required ? '' : ' (optional)')), inputs[p.name]));
  }
  const btn = h('button', { class: 'btn primary' }, 'Run check');
  btn.onclick = async () => {
    const params = {};
    for (const [k, el] of Object.entries(inputs)) params[k] = el.value.trim();
    btn.disabled = true; btn.textContent = 'Running...';
    try {
      const r = await api(`/api/db/check?id=${encodeURIComponent(S.run.id)}`, { checkId: check.id, params, caseCode, meta: { runId: S.run.id, build: S.run.build, tester: S.run.tester } });
      for (const [k, v] of Object.entries(params)) if (v) S.run.lastParams[k] = v;
      r.title = check.title;
      for (const q of r.queries) q.rows = q.rows.slice(0, 50);
      onDone(r);
    } catch (e) { toast('DB check failed: ' + e.message, true); btn.disabled = false; btn.textContent = 'Run check'; }
  };
  form.append(btn);
  return h('div', null,
    h('div', { class: 'small muted', style: 'margin-top:8px' }, check.purpose, check.compare ? h('span', null, ' ', h('b', null, 'Compare: '), check.compare) : null),
    form);
}

function renderDbResult(x, onRemove) {
  const params = Object.entries(x.params || {}).filter(([, v]) => v).map(([k, v]) => `${k} ${v}`).join(', ');
  const rows = (x.queries || []).map(q => `${q.total}`).join(' / ');
  return h('details', { class: 'dbres' },
    h('summary', { class: 'dbres-head' }, h('b', null, x.title), h('span', { class: 'muted' }, `${(x.at || '').slice(11, 16)}${params ? ', ' + params : ''}`), h('span', { class: 'spacer' }),
      h('span', { class: 'sec-badge', title: 'Rows per query' }, `rows ${rows}`)),
    h('div', { class: 'row small', style: 'padding:6px 12px;gap:12px' }, h('a', { href: `/runs/${encodeURIComponent(S.run.id)}/${x.sql}`, target: '_blank' }, 'Exact SQL (open in SSMS)'),
      onRemove ? h('button', { class: 'btn link danger', onclick: onRemove }, 'Remove') : null),
    (x.queries || []).map(q => dbTable(q)));
}

function renderDb(c, r) {
  const suggested = checksFor(c.code);
  const others = S.boot.checks.checks.filter(k => !k.helper && !suggested.includes(k));
  const active = S.activeCheck[c.id] || (suggested[0] && suggested[0].id) || '';
  const check = S.boot.checks.checks.find(k => k.id === active);
  const pick = id => { S.activeCheck[c.id] = id; rerenderCase(); };
  return section('db', 'Database checks (read only)', String(r.db.length), r.db.length > 0 || (!autoDef(c.code) && suggested.length > 0),
    r.db.map((x, i) => renderDbResult(x, () => { if (confirm('Remove this DB result from the case? Its files stay in the db folder.')) { r.db.splice(i, 1); markDirty(); rerenderCase(); } })),
    h('div', { class: 'db-new' },
      h('div', { class: 'small', style: 'font-weight:600;margin-bottom:6px' }, 'Run a check'),
      h('div', { class: 'chips' },
        suggested.map(k => h('button', { class: 'chip' + (k.id === active ? ' sel' : ''), onclick: () => pick(k.id) }, k.title)),
        h('select', { class: 'input', style: 'width:auto', onchange: e => e.target.value && pick(e.target.value) },
          h('option', { value: '' }, suggested.length ? 'Other check...' : 'Choose a check...'),
          others.map(k => h('option', { value: k.id, selected: k.id === active && !suggested.includes(k) }, k.title)))),
      check ? checkForm(check, x => { r.db.unshift(x); markDirty(); rerenderCase(); }, c.code) : null));
}
document.addEventListener('paste', e => {
  if (!S.run || S.view !== 'run' || S.tab !== 'execute' || !S.pasteTarget) return;
  const item = [...(e.clipboardData || {}).items || []].find(i => i.type.startsWith('image/'));
  if (!item) return;
  e.preventDefault();
  const fr = new FileReader();
  fr.onload = () => S.pasteTarget(fr.result);
  fr.readAsDataURL(item.getAsFile());
});

/* ---------------------------------------------- figures */
function renderFigures() {
  const names = S.boot.flow.figures;
  const figs = S.run.figures;
  const label = h('input', { class: 'input', placeholder: figs.length ? 'For example: after INV - TO_11000178' : 'Baseline' });
  const vals = names.map(() => h('input', { placeholder: '0.00' }));
  const add = () => {
    const values = {}; names.forEach((n, i) => { values[n] = vals[i].value.trim(); });
    if (!Object.values(values).some(v => v)) { toast('Enter at least one figure.', true); return; }
    figs.push({ label: label.value.trim() || (figs.length ? `Snapshot ${figs.length + 1}` : 'Baseline'), at: nowText(), values });
    markDirty(); renderRun();
  };
  const rows = [];
  figs.forEach((f, i) => {
    rows.push(h('tr', null, h('td', null, h('b', null, f.label), h('div', { class: 'faint small' }, f.at)),
      names.map(n => h('td', { class: 'num' }, f.values[n] || '')),
      h('td', null, h('button', { class: 'btn link danger', onclick: () => { if (confirm('Delete this row?')) { figs.splice(i, 1); markDirty(); renderRun(); } } }, 'Delete'))));
    if (i > 0) {
      const p = figs[i - 1];
      rows.push(h('tr', null, h('td', { class: 'delta' }, 'Change'), names.map(n => {
        const a = num(p.values[n]), b = num(f.values[n]);
        if (isNaN(a) || isNaN(b)) return h('td', { class: 'delta' }, '');
        const d = b - a;
        return h('td', { class: 'delta ' + (d > 0 ? 'up' : d < 0 ? 'down' : '') }, (d > 0 ? '+' : '') + fmt2(d));
      }), h('td')));
    }
  });
  const checksBox = h('div');
  const dayChecks = ['day-invoices', 'day'].map(id => S.boot.checks.checks.find(k => k.id === id)).filter(Boolean);
  const act = S.figCheck || 'day-invoices';
  const check = dayChecks.find(k => k.id === act);
  return h('div', { class: 'page', style: 'max-width:1400px' },
    h('div', { class: 'card' },
      h('h2', null, '1. Executive Summary before and after'),
      h('p', { class: 'muted small', style: 'margin-top:-6px' }, 'Copy the 8 values of the Executive Summary card before the first transaction (Baseline) and after each transaction you check. The change is calculated; compare it with the DB figures below.'),
      h('div', { class: 'tbl-wrap', style: 'max-height:none' }, h('table', { class: 't fig-table' },
        h('thead', null, h('tr', null, h('th', null, 'Snapshot'), names.map(n => h('th', { class: 'num' }, n)), h('th'))),
        h('tbody', null, rows, h('tr', { class: 'new-row' }, h('td', null, label), vals.map(v => h('td', null, v)), h('td'))))),
      h('div', { class: 'row', style: 'justify-content:flex-end;margin-top:10px' }, h('span', { class: 'small muted' }, figs.length ? `${figs.length} snapshot(s) saved` : 'Start with the Baseline'), h('button', { class: 'btn primary', onclick: add }, 'Add snapshot'))),
    h('div', { class: 'card' },
      h('h2', null, '2. Database figures of the day'),
      h('p', { class: 'muted small', style: 'margin-top:-6px' }, 'What the QA database says for the day, to compare with the card.'),
      h('div', { class: 'chips' }, dayChecks.map(k => h('button', { class: 'chip' + (k.id === act ? ' sel' : ''), onclick: () => { S.figCheck = k.id; renderRun(); } }, k.title))),
      check ? checkForm(check, x => { S.run.figureChecks.unshift(x); markDirty(); renderRun(); }, 'FIGURES') : null,
      checksBox,
      S.run.figureChecks.map((x, i) => renderDbResult(x, () => { if (confirm('Remove this DB result?')) { S.run.figureChecks.splice(i, 1); markDirty(); renderRun(); } }))));
}

/* ---------------------------------------------- finish */
function renderFinish() {
  const levels = LEVEL_SETS[S.run.level];
  const sug = suggestion();
  const all = stats(null);
  const cell = (s, k) => h('td', { class: 'num' }, s[k] ? h('span', { class: 'st ' + OC[k].cls }, String(s[k])) : '0');
  const table = h('table', { class: 't' },
    h('thead', null, h('tr', null, ['Level', 'Cases', ...OUTCOMES.map(o => o.key), 'No result yet'].map((x, i) => h('th', { class: i ? 'num' : '' }, x)))),
    h('tbody', null, [...levels, null].map(l => { const s = stats(l); return h('tr', null, h('td', null, h('b', null, l || 'Total')), h('td', { class: 'num' }, String(s.total)), OUTCOMES.map(o => cell(s, o.key)), h('td', { class: 'num' }, String(s.open))); })));
  const d = S.run.decision;
  const finalSel = h('select', { class: 'input', onchange: e => { d.final = e.target.value; markDirty(); } },
    ['', 'Go', 'Go with conditions', 'No-Go (build rejected)'].map(v => h('option', { value: v, selected: d.final === v }, v || 'Choose the decision')));
  const reason = h('textarea', { class: 'input', style: 'min-height:80px', placeholder: 'Reason and conditions (for example: bugs to fix before release, cases to finish)', value: d.reason, oninput: e => { d.reason = e.target.value; markDirty(); } });
  const by = h('input', { class: 'input', placeholder: 'Decided by', value: d.by || '', oninput: e => { d.by = e.target.value; markDirty(); } });
  const failed = S.run.cases.filter(c => outcomeOf(c.id) === 'Failed');
  const missingReason = S.run.cases.filter(c => ['Failed', 'Blocked', 'Needs investigation', 'Not run'].includes(outcomeOf(c.id)) && !(rget(c.id).comment || '').trim());
  const goto = c => h('button', { class: 'btn link', onclick: () => { S.caseId = c.id; S.tab = 'execute'; renderRun(); } }, c.code);
  const ctf = coverageTotals();
  return h('div', { class: 'page' },
    h('div', { class: 'row', style: 'gap:8px;margin-bottom:6px' }, modeChip(modeOf(S.run)), h('span', { class: 'small muted' },
      `Database validation coverage: ${ctf.dbChecks} database check(s) made, ${ctf.notVerified} Not Verified in ${ctf.withNotVerified} case(s).`)),
    modeOf(S.run) === 'B' ? h('div', { class: 'mode-banner' }, `Mode B: no database connection was made. Cases that passed on the screen are "${UIOK}" and are counted apart from Passed.`) : null,
    h('div', { class: 'stat-row' },
      h('div', { class: 'stat' }, h('div', { class: 'v' }, String(all.total)), h('div', { class: 'l' }, 'Cases in this run')),
      OUTCOMES.map(o => h('div', { class: 'stat', style: `border-top-color:var(--${o.cls})` }, h('div', { class: 'v', style: `color:var(--${o.cls})` }, String(all[o.key])), h('div', { class: 'l' }, o.key)))),
    h('div', { class: 'grid2' },
      h('div', null,
        h('div', { class: 'card' }, h('h2', null, '1. Results per level'), table),
        exploreCard(),
        qualityCard(),
        intelFor(null).length ? h('div', { class: 'card' }, h('h2', null, 'Execution intelligence'),
          h('p', { class: 'muted small', style: 'margin-top:-6px' }, 'Recovery and decision records of the automatic run. The tool never records a Confirmed Defect: that needs a known requirement and a human decision.'),
          h('div', { class: 'chips' }, Object.entries(intelCounts(intelFor(null))).map(([k, v]) => h('span', { class: 'st ' + INTEL_CLS[k], style: 'margin-right:6px' }, `${k}: ${v}`))),
          intelFor(null).filter(x => ['Potential Risk', 'Unexpected Behavior', 'Not Verified'].includes(x.classification)).length
            ? section('intelRisk', 'Risks, unexpected behaviour and not verified', String(intelFor(null).filter(x => ['Potential Risk', 'Unexpected Behavior', 'Not Verified'].includes(x.classification)).length), true, intelTable(intelFor(null).filter(x => ['Potential Risk', 'Unexpected Behavior', 'Not Verified'].includes(x.classification)))) : null) : null,
        h('div', { class: 'card' }, h('h2', null, '2. Check before the report'),
          missingReason.length ? h('div', { class: 'box warn small' }, h('b', null, 'Reason missing: '), missingReason.map(goto)) : null,
          all.noEvidence.length ? h('div', { class: 'box warn small' }, h('b', null, 'Passed without evidence: '), all.noEvidence.map(goto)) : null,
          failed.length ? h('div', { class: 'box small' }, h('b', null, 'Failed (bug drafts in the report): '), failed.map(goto)) : null,
          !missingReason.length && !all.noEvidence.length && !failed.length ? h('p', { class: 'muted' }, 'Nothing to fix.') : null)),
      h('div', null,
        h('div', { class: 'card' }, h('h2', null, '3. Decision'),
          h('div', { class: 'decision ' + sug.cls }, `Suggested by the plan rules: ${sug.text}`, h('ul', null, sug.reasons.map(x => h('li', null, x)))),
          h('div', { class: 'field' }, h('label', null, 'Final decision'), finalSel),
          h('div', { class: 'field' }, h('label', null, 'Reason'), reason),
          h('div', { class: 'field' }, h('label', null, 'Decided by'), by)),
        h('div', { class: 'card' }, h('h2', null, '4. Report'),
          h('p', { class: 'muted', style: 'margin-top:0' }, 'The PDF report, the HTML report, the results file and all evidence are saved in the run folder. Zip the folder to send it.'),
          h('div', { class: 'row' },
            h('button', { class: 'btn primary', onclick: ev => downloadWordReport(ev.currentTarget) }, 'Download PDF report'),
            h('button', { class: 'btn', onclick: createReport }, 'HTML report'),
            h('button', { class: 'btn', onclick: async () => { try { await saveRun(); await createReport(null, true); const r = await api(`/api/run/zip?id=${encodeURIComponent(S.run.id)}`, {}); toast('Zip created: ' + r.zip); } catch (e) { toast(e.message, true); } } }, 'Zip the run folder'),
            h('button', { class: 'btn', onclick: () => api(`/api/open-folder?id=${encodeURIComponent(S.run.id)}`, {}).catch(e => toast(e.message, true)) }, 'Open run folder'))))));
}

/* ------------------------------------------------------------------ report */
function reportHtml() {
  const run = S.run;
  const levels = LEVEL_SETS[run.level];
  const sug = suggestion();
  const all = stats(null);
  const stCls = o => o ? OC[o].cls : 'none';
  const ocSpan = o => `<span class="st ${stCls(o)}">${esc(o || 'No result')}</span>`;
  const levelRows = [...levels, null].map(l => { const s = stats(l); return `<tr><td><b>${esc(l || 'Total')}</b></td><td class="num">${s.total}</td>${OUTCOMES.map(o => `<td class="num">${s[o.key]}</td>`).join('')}<td class="num">${s.open}</td></tr>`; }).join('');
  const flowRows = [];
  for (const l of levels) {
    for (const g of S.boot.flow.groups) {
      const cs = run.cases.filter(c => c.level === l && c.group === g.key);
      if (!cs.length) continue;
      const cnt = k => cs.filter(c => outcomeOf(c.id) === k).length;
      flowRows.push(`<tr><td>${esc(l)}</td><td>${esc(g.name)}</td><td class="num">${cs.length}</td>${OUTCOMES.map(o => `<td class="num">${cnt(o.key)}</td>`).join('')}<td class="num">${cs.filter(c => !outcomeOf(c.id)).length}</td></tr>`);
    }
  }
  const failed = run.cases.filter(c => outcomeOf(c.id) === 'Failed');
  const other = run.cases.filter(c => [UIOK, 'Blocked', 'Needs investigation', 'Not run'].includes(outcomeOf(c.id)));
  const mode = modeOf(run);
  const ct = coverageTotals();
  const covRows = run.cases.filter(c => coverageOf(S.run.results[c.id])).map(c => { const r = rget(c.id); const v = coverageOf(r); const nv = v.notVerified || [];
    return `<tr><td><b>${esc(c.code)}</b> ${esc(c.title)}</td><td>${ocSpan(r.outcome)}</td><td class="num">${v.uiChecks}</td><td class="num">${v.dbChecks}</td><td class="num">${v.dbQueries}</td><td>${nv.length ? '<span class="st uiok">Not Verified</span> ' + esc(nv.join(', ')) : '<span class="faint">none</span>'}</td></tr>`; }).join('');
  const modeText = mode ? MODES[mode].name : 'Not recorded (run made before the execution modes)';
  const banner = mode === 'B' ? `<div class="banner">Mode B, Execute Without DB Checks: the Regression Runner made no database connection and ran no SQL query in this run. ${ct.notVerified} database validation(s) in ${ct.withNotVerified} case(s) are Not Verified; cases that passed on the screen are reported as "${UIOK}", counted apart from Passed.</div>` : '';
  const open = run.cases.filter(c => !outcomeOf(c.id));
  const failedStep = c => { const r = rget(c.id); const i = Object.keys(r.steps).filter(k => r.steps[k] === 'fail').map(k => Number(k) + 1); return i.length ? i.join(', ') : ''; };
  const imgs = (r, max) => r.evidence.slice(0, max || 99).map(e => `<figure><a href="${esc(e.file)}"><img src="${esc(e.file)}" alt=""></a><figcaption>${esc(e.file.split('/').pop())}${e.caption ? ': ' + esc(e.caption) : ''}</figcaption></figure>`).join('');
  const drafts = failed.map((c, n) => {
    const r = rget(c.id);
    const steps = (c.steps || []).map((s, i) => `<li${r.steps[i] === 'fail' ? ' class="failstep"' : ''}>${esc(s.action)}</li>`).join('');
    const exp = (c.steps || []).filter(s => s.expected).map(s => esc(s.expected)).join('<br>');
    return `<div class="draft"><h3>7.${n + 1} ${esc(r.bug.title || c.title)}</h3>
      <table class="t kv"><tr><td>Case</td><td>${esc(c.code)} (DevOps ${c.id}) ${esc(c.title)}</td></tr><tr><td>Level</td><td>${esc(c.level)}</td></tr>
      <tr><td>Severity</td><td>${esc(r.bug.severity || 'Not set')}</td></tr><tr><td>Build</td><td>${esc(run.build)}, ${esc(run.environment)} environment, ${esc(run.company)}, branch ${esc(run.branch)}</td></tr>
      <tr><td>Failed step</td><td>${esc(failedStep(c) || 'Not marked')}</td></tr></table>
      <h4>Steps to reproduce</h4><ol>${steps}</ol><h4>Expected result</h4><p>${exp || 'See the case on DevOps.'}</p>
      <h4>Actual result</h4><p class="pre">${esc(r.comment || 'Not written.')}</p><div class="figs">${imgs(r)}</div></div>`;
  }).join('');
  const allRows = run.cases.map(c => { const r = rget(c.id); return `<tr><td>${esc(c.level)}</td><td>${esc(c.groupName)}</td><td class="code"><b>${esc(c.code)}</b></td><td class="num">${c.id}</td><td>${esc(c.title)}</td><td>${ocSpan(r.outcome)}</td><td class="pre">${esc(r.comment || '')}</td><td class="num">${r.evidence.length}</td><td class="num">${r.db.length}</td></tr>`; }).join('');
  const dbBlock = x => `<div class="db"><div class="dbh"><b>${esc(x.title)}</b>, ${esc(x.at)}${Object.entries(x.params || {}).filter(([, v]) => v).map(([k, v]) => `, ${esc(k)} ${esc(v)}`).join('')}: <a href="${esc(x.sql)}">exact SQL</a></div>${x.queries.map(q =>
    `<div class="dbq"><div><b>${esc(q.title)}</b>, ${q.total} row(s)${q.csv ? `, <a href="${esc(q.csv)}">CSV</a>` : ''}</div>${q.total ? `<div class="tw"><table class="t"><tr>${q.columns.map(x => `<th>${esc(x)}</th>`).join('')}</tr>${q.rows.slice(0, 20).map(rw => `<tr>${rw.map(v => `<td>${v === null ? '<i>NULL</i>' : esc(v)}</td>`).join('')}</tr>`).join('')}</table></div>` : ''}</div>`).join('')}</div>`;
  const evidence = run.cases.filter(c => { const r = S.run.results[c.id]; return r && (r.evidence.length || r.db.length); }).map(c => {
    const r = rget(c.id);
    return `<div class="ev"><h3>${esc(c.code)} ${esc(c.title)} ${ocSpan(r.outcome)}</h3><div class="figs">${imgs(r)}</div>${r.db.map(dbBlock).join('')}</div>`;
  }).join('');
  const names = S.boot.flow.figures;
  const figRows = run.figures.map((f, i) => {
    let row = `<tr><td><b>${esc(f.label)}</b><br><span class="faint">${esc(f.at)}</span></td>${names.map(n => `<td class="num">${esc(f.values[n] || '')}</td>`).join('')}</tr>`;
    if (i > 0) { const p = run.figures[i - 1]; row += `<tr class="delta"><td>Change</td>${names.map(n => { const a = num(p.values[n]), b = num(f.values[n]); return `<td class="num">${isNaN(a) || isNaN(b) ? '' : (b - a > 0 ? '+' : '') + fmt2(b - a)}</td>`; }).join('')}</tr>`; }
    return row;
  }).join('');
  const prep = S.boot.flow.preparation.map(p => { const v = run.prep[p.key] || {}; return `<tr><td>${v.done ? 'Done' : '<span class="st fail">Not done</span>'}</td><td>${esc(p.text)}</td><td>${esc(v.note || '')}</td></tr>`; }).join('');
  const listCases = cs => cs.length ? `<table class="t"><tr><th>Case</th><th>Level</th><th>Result</th><th>Reason</th></tr>${cs.map(c => `<tr><td><b>${esc(c.code)}</b> ${esc(c.title)}</td><td>${esc(c.level)}</td><td>${ocSpan(outcomeOf(c.id))}</td><td class="pre">${esc(rget(c.id).comment || '')}</td></tr>`).join('')}</table>` : '<p class="faint">None.</p>';
  const finalD = run.decision.final ? `${esc(run.decision.final)}${run.decision.by ? `, decided by ${esc(run.decision.by)}` : ''}` : 'Not recorded';
  return `<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Regression report ${esc(run.build)} ${esc(run.level)}</title><style>
body{font:13.5px/1.45 "Segoe UI",system-ui,sans-serif;color:#1d2430;margin:0;background:#fff}main{max-width:1150px;margin:0 auto;padding:28px 26px 60px}
h1{font-size:22px;margin:0 0 4px}h2{font-size:17px;margin:28px 0 10px;padding-bottom:6px;border-bottom:2px solid #e3e6ea}h3{font-size:14.5px;margin:16px 0 8px}h4{font-size:12.5px;margin:12px 0 4px;color:#5d6675;text-transform:uppercase;letter-spacing:.04em}
.faint{color:#8b93a1}.pre{white-space:pre-wrap}table.t{width:100%;border-collapse:collapse;font-size:12.5px;margin:6px 0}table.t th{text-align:left;color:#5d6675;border-bottom:1px solid #cfd4db;padding:5px 7px;white-space:nowrap}
table.t td{border-bottom:1px solid #eceef1;padding:5px 7px;vertical-align:top}td.code{white-space:nowrap}.num{text-align:right;font-variant-numeric:tabular-nums}table.kv td:first-child{width:130px;color:#5d6675}
.st{display:inline-block;padding:0 7px;border-radius:9px;font-size:11.5px;font-weight:600;white-space:nowrap}.st.pass{background:#e3f4ea;color:#1f8a4c}.st.fail{background:#fbe7e7;color:#c62f2f}.st.block{background:#fbf0dd;color:#b7791f}.st.inv{background:#efe9fb;color:#6b46c1}.st.notrun{background:#eceef1;color:#6b7280}.st.uiok{background:#e0f2f7;color:#0e7490}.banner{border:1px solid #f1c27d;background:#fdf6e8;color:#7a4a00;border-radius:8px;padding:10px 14px;margin:12px 0;font-weight:600}.st.none{border:1px dashed #cfd4db;color:#8b93a1}
.dec{padding:12px 14px;border-radius:8px;font-weight:600;margin:8px 0}.dec.go{background:#e3f4ea;color:#1f8a4c}.dec.cond{background:#fbf0dd;color:#8a5a10}.dec.nogo{background:#fbe7e7;color:#c62f2f}.dec.open{background:#eceef1;color:#5d6675}.dec ul{margin:6px 0 0 18px;padding:0;font-weight:400}
.figs{display:flex;flex-wrap:wrap;gap:10px;margin:8px 0}figure{margin:0;width:340px}figure img{width:100%;border:1px solid #d3d7dd;border-radius:4px}figcaption{font-size:11.5px;color:#5d6675}
.draft,.ev{border:1px solid #e3e6ea;border-radius:8px;padding:4px 16px 12px;margin:12px 0;page-break-inside:avoid}.failstep{color:#c62f2f;font-weight:600}
.db{border:1px solid #e3e6ea;border-radius:6px;margin:8px 0}.dbh{background:#f6f7f9;padding:6px 10px;font-size:12.5px}.dbq{padding:6px 10px}.tw{overflow-x:auto}.tw td{white-space:nowrap;max-width:360px;overflow:hidden;text-overflow:ellipsis}
tr.delta td{color:#5d6675;font-size:12px;background:#fafbfc}@media print{main{padding:0}a{color:inherit;text-decoration:none}}
</style></head><body><main>
<h1>Release Regression Report</h1><div class="faint">MAC1 build ${esc(run.build)}, ${esc(S.boot.flow.levels.find(l => l.key === run.level).name)}, ${esc(modeText)}, created ${esc(nowText())} by the Regression Runner ${esc(S.boot.version)}</div>${banner}
<h2>1. Run information</h2><table class="t kv">
<tr><td>Execution mode</td><td><b>${esc(modeText)}</b></td></tr>
<tr><td>MAC1 build</td><td>${esc(run.build)}</td></tr><tr><td>Portal version</td><td>${esc(run.portal || 'Not entered')}</td></tr>
<tr><td>Level</td><td>${esc(S.boot.flow.levels.find(l => l.key === run.level).name)} (${all.total} cases)</td></tr>
<tr><td>Environment</td><td>${esc(run.environment)} environment, ${esc(run.company)}, branch ${esc(run.branch)}</td></tr>
<tr><td>Database</td><td>${mode === 'B' ? 'Not used (mode B)' : `${esc(run.database)} on ${esc(run.server)}`}</td></tr>
<tr><td>Database validation coverage</td><td>${ct.cases} automatic case(s): ${ct.uiChecks} screen checks, ${ct.dbChecks} database checks made (${ct.dbQueries} queries), ${ct.notVerified} database validation(s) Not Verified</td></tr>
<tr><td>Tester</td><td>${esc(run.tester)}, PC ${esc(run.computer)}</td></tr><tr><td>Started and last change</td><td>${esc(run.createdAt)} to ${esc(run.updatedAt)}</td></tr>
<tr><td>Test vehicles</td><td>${esc(run.vehicles)}</td></tr><tr><td>Cases source</td><td>${esc(run.casesSource.source)}, read ${esc(run.casesSource.generatedAt)}; regression plan ${esc(run.casesSource.planVersion)}</td></tr>
${run.notes ? `<tr><td>Notes</td><td class="pre">${esc(run.notes)}</td></tr>` : ''}</table>
<h2>2. Decision</h2><div class="dec ${sug.cls}">Suggested by the plan rules: ${esc(sug.text)}<ul>${sug.reasons.map(x => `<li>${esc(x)}</li>`).join('')}</ul></div>
<table class="t kv"><tr><td>Final decision</td><td><b>${finalD}</b></td></tr><tr><td>Reason</td><td class="pre">${esc(run.decision.reason || '')}</td></tr></table>
<h2>3. Results per level</h2><table class="t"><tr><th>Level</th><th class="num">Cases</th>${OUTCOMES.map(o => `<th class="num">${o.key}</th>`).join('')}<th class="num">No result</th></tr>${levelRows}</table>
<h2>4. Results per flow</h2><table class="t"><tr><th>Level</th><th>Flow</th><th class="num">Cases</th>${OUTCOMES.map(o => `<th class="num">${o.key}</th>`).join('')}<th class="num">No result</th></tr>${flowRows.join('')}</table>
<h2>5. Failed cases</h2>${failed.length ? `<table class="t"><tr><th>Case</th><th>Level</th><th>Failed step</th><th>Actual result</th><th>Severity</th></tr>${failed.map(c => `<tr><td><b>${esc(c.code)}</b> ${esc(c.title)}</td><td>${esc(c.level)}</td><td>${esc(failedStep(c))}</td><td class="pre">${esc(rget(c.id).comment || '')}</td><td>${esc(rget(c.id).bug.severity || '')}</td></tr>`).join('')}</table>` : '<p class="faint">None.</p>'}
<h2>6. Passed on UI only, blocked, needs investigation, not run and no result</h2>${listCases(other.concat(open))}
<h2>7. Bug drafts (not opened on Azure DevOps)</h2>${drafts || '<p class="faint">None.</p>'}
<h2>8. Executive Summary figures</h2>${run.figures.length ? `<table class="t"><tr><th>Snapshot</th>${names.map(n => `<th class="num">${esc(n)}</th>`).join('')}</tr>${figRows}</table>` : '<p class="faint">Not recorded.</p>'}
${run.figureChecks.length ? `<h3>Database figures</h3>${run.figureChecks.map(dbBlock).join('')}` : ''}
<h2>8a. Database validation coverage</h2><p class="faint">Screen results and database coverage are reported apart. Not Verified: the validation was not made (in mode B no database connection is made).</p>${covRows ? `<table class="t"><tr><th>Case</th><th>Result</th><th class="num">Screen checks</th><th class="num">DB checks</th><th class="num">DB queries</th><th>Not Verified</th></tr>${covRows}</table>` : '<p class="faint">No automatic case result.</p>'}
<h2>8b. Execution intelligence</h2>${(() => { const all = intelFor(null); if (!all.length) return '<p class="faint">No automatic run record.</p>';
  const cnt = intelCounts(all); const show = all.filter(x => x.classification !== 'Exploratory Observation' || x.event !== 'session check');
  return `<p class="faint">Recovery and decision records of the automatic run (auto/intel.jsonl). Verified outcomes, unverified observations and risks are kept apart; the tool never records a Confirmed Defect.</p><p>${INTEL_CLASSES.map(k => `<span class="st ${INTEL_CLS[k]}">${esc(k)}: ${cnt[k]}</span>`).join(' ')}</p>
  <table class="t"><tr><th>Time</th><th>Case</th><th>Event</th><th>Analysis</th><th>Decision</th><th>Result</th><th>Confidence</th><th>Class</th></tr>${show.map(x => `<tr><td class="code">${esc((x.at || '').slice(11))}</td><td class="code">${esc(x.case || '')}</td><td>${esc(x.event)}</td><td>${esc(x.analysis || '')}</td><td>${esc(x.decision || '')}</td><td>${esc(x.result || '')}</td><td>${esc(x.confidence || '')}</td><td><span class="st ${INTEL_CLS[x.classification] || 'notrun'}">${esc(x.classification || '')}</span></td></tr>`).join('')}</table>`; })()}
<h2>8c. Safe exploration</h2>${(() => { const x = exploreData(); if (!x) return '<p class="faint">No exploration in this run.</p>'; const s = x.summary || {};
  return `<p>${esc(x.startedAt)} to ${esc(x.finishedAt || '')}: ${s.executed || 0} action(s) run, ${s.skipped || 0} skipped, ${s.findings || 0} finding(s), ${s.newFindings || 0} new.${x.stoppedReason ? ' Stopped: ' + esc(x.stoppedReason) : ''}</p><p class="faint">Only catalog actions (tabs, filters, search, menu); no business action and no database connection. A Confirmed Defect needs a written requirement (the rule source is shown) and stays a bug draft.</p>
  <table class="t"><tr><th>Class</th><th>Rule</th><th>Screen</th><th>Detail</th><th>Known or new</th><th>Source</th></tr>${(x.findings || []).map(f => `<tr><td><span class="st ${FIND_CLS[f.class] || 'notrun'}">${esc(f.class)}</span></td><td>${esc(f.ruleId)}</td><td>${esc(f.screen)}</td><td>${esc(f.detail)}<br><span class="faint">expected ${esc(f.expected)}; actual ${esc(f.actual)}</span></td><td>${esc(f.known || f.earlier || (f.report ? 'new' : ''))}</td><td>${esc(f.source)}</td></tr>`).join('') || '<tr><td colspan="6" class="faint">No finding.</td></tr>'}</table>
  ${(x.tours || []).map(t => `<h3>Cross-tab tour ${esc(t.name)} (${esc(t.at)})</h3><table class="t"><tr><th>Tab</th><th>Reached</th><th>Screen</th><th>Figures</th></tr>${Object.entries(t.tabs || {}).map(([tab, v]) => `<tr><td>${esc(tab)}</td><td>${v.reached ? (v.verified ? 'yes, verified' : 'yes, not verified') : 'no'}</td><td>${esc(v.screenId || v.reason || '')}</td><td>${esc(Object.entries(v.figures || {}).map(([k, n]) => `${k}=${n === null ? '?' : n}`).join(', '))}</td></tr>`).join('')}</table>`).join('')}
  <h3>Scenarios</h3><table class="t"><tr><th>Scenario</th><th>Decision</th><th>Reason</th><th>Checks</th><th>Related cases</th></tr>${(x.scenarios || []).map(c => `<tr><td>${esc(c.label)}${c.input ? '<br><span class="faint">' + esc(String(c.input).slice(0, 40)) + '</span>' : ''}</td><td>${esc(c.decision)}</td><td>${esc(c.reason)}</td><td>${(c.checks || []).length ? (c.checks || []).filter(k => k.ok).length + '/' + (c.checks || []).length + ' OK' : ''}</td><td>${esc((c.testCases || []).join(', '))}${c.beyond ? ' (beyond the cases)' : ''}</td></tr>`).join('')}</table>`; })()}
<h2>8d. Quality intelligence</h2>${qualityReportHtml()}
<h2>9. All cases</h2><table class="t"><tr><th>Level</th><th>Flow</th><th>Case</th><th class="num">DevOps</th><th>Title</th><th>Result</th><th>Actual result and notes</th><th class="num">Shots</th><th class="num">DB</th></tr>${allRows}</table>
<h2>10. Preparation</h2><table class="t"><tr><th>State</th><th>Item</th><th>Note</th></tr>${prep}</table>
<h2>11. Evidence</h2><p class="faint">Screenshots carry a caption band with the case, build and date; the original image is kept next to each one (_raw). Each DB check links to the exact SQL that ran and to the full result (CSV).</p>${evidence || '<p class="faint">None.</p>'}
</main></body></html>`;
}

function resultsTsv() {
  const lines = ['Case\tTCID\tOutcome\tComment'];
  for (const c of S.run.cases) {
    const r = S.run.results[c.id];
    if (!r || !r.outcome) continue;
    const comment = (r.outcome === UIOK ? `[${UIOK}] ` : '') + (r.comment || '').replace(/[\t\r\n]+/g, ' ').trim() + (r.evidence.length ? ` [${r.evidence.length} screenshot(s)]` : '') + (r.db.length ? ` [${r.db.length} DB check(s)]` : '');
    lines.push(`${c.code}\t${c.id}\t${OC[r.outcome].tsv}\t${comment}`);
  }
  return lines.join('\r\n') + '\r\n';
}

/* ------------------------------------------------------------------ PDF report (was the Word report) */
async function flushSave() {
  for (let i = 0; i < 60 && S.run && (S.saving || S.dirty); i++) {
    if (!S.saving) { clearTimeout(S.saveTimer); await saveRun(); } else await new Promise(r => setTimeout(r, 150));
  }
}
// Builds the PDF report on the server from the saved run (Microsoft Edge prints it, no Office needed) and downloads it.
async function downloadWordReport(btn) {
  if (btn) { btn.disabled = true; btn.textContent = 'Creating the PDF...'; }
  try {
    await flushSave();
    const r = await api(`/api/run/pdf?id=${encodeURIComponent(S.run.id)}`, { suggestion: suggestion() });
    const a = h('a', { href: r.url, download: r.file, style: 'display:none' });
    document.body.append(a); a.click(); a.remove();
    toast(`PDF report downloaded: ${r.file}. A copy is in the run folder.`);
    return r;
  } catch (e) { toast('PDF report failed: ' + e.message, true); return null; }
  finally { if (btn) { btn.disabled = false; btn.textContent = 'Download PDF report'; } }
}
// Popup at the end of an automatic run (finished, stopped or ended with an error).
function offerWordReport(st) {
  const state = st.state || '';
  const title = state === 'done' ? 'The automatic run finished' : state === 'stopped' ? 'The automatic run was stopped' : 'The automatic run ended';
  const all = stats(null);
  const yes = h('button', { class: 'btn primary', onclick: async () => { const r = await downloadWordReport(yes); if (r) closeModal(); } }, 'Download PDF report');
  modal(h('div', { class: 'word-offer' },
    h('h2', null, title),
    st.message ? h('p', { class: 'muted' }, st.message) : null,
    h('div', { class: 'stat-row compact' },
      OUTCOMES.map(o => h('div', { class: 'stat', style: `border-top-color:var(--${o.cls})` }, h('div', { class: 'v', style: `color:var(--${o.cls})` }, String(all[o.key])), h('div', { class: 'l' }, o.key))),
      h('div', { class: 'stat' }, h('div', { class: 'v' }, String(all.open)), h('div', { class: 'l' }, 'No result'))),
    h('p', null, 'Download a PDF report of this run? It lists what the automatic run did, every result with its checks, the screenshots and the database checks.'),
    h('p', { class: 'faint small' }, 'You can also create it later from the Finish tab.'),
    h('div', { class: 'row', style: 'margin-top:12px' }, h('span', { class: 'spacer' }),
      h('button', { class: 'btn', onclick: closeModal }, 'Not now'), yes)));
  setTimeout(() => yes.focus(), 50);
}

async function createReport(ev, quiet) {
  try {
    await saveRun();
    const r = await api(`/api/run/report?id=${encodeURIComponent(S.run.id)}`, { html: reportHtml(), tsv: resultsTsv() });
    if (!quiet) { toast('Report saved in the run folder.'); window.open(r.report, '_blank'); }
  } catch (e) { toast('Report failed: ' + e.message, true); }
}

/* ------------------------------------------------------------------ start */
document.getElementById('btnHome').onclick = async () => { await saveRun(); S.run = null; try { S.boot.runs = await api('/api/runs'); } catch { } renderHome(); };
document.getElementById('btnSettings').onclick = openSettings;
document.getElementById('modal').addEventListener('click', e => { if (e.target.id === 'modal') closeModal(); });
document.addEventListener('keydown', e => { if (e.key === 'Escape') closeModal(); });

(async () => {
  try {
    S.boot = await api('/api/bootstrap');
    if (!S.boot.cases) { document.getElementById('app').replaceChildren(h('div', { class: 'page' }, h('div', { class: 'card' }, h('h2', null, 'No case list'), h('p', null, 'The file app\\data\\cases.json is missing. Use Update cases from DevOps.')))); }
    renderHome();
  } catch (e) {
    document.getElementById('app').replaceChildren(h('div', { class: 'page' }, h('div', { class: 'card' }, h('h2', null, 'The tool could not start'), h('p', null, e.message))));
  }
})();
