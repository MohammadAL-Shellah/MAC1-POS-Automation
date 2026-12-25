#!/usr/bin/env node
'use strict';
// Read-only check of the dashboard data. It never writes and never contacts Azure DevOps.
//   node dashboard/scripts/check.js               check all days
//   node dashboard/scripts/check.js find <words>  entries whose title or notes hold all the words (before adding a draft, question or blocker)
const store = require('../lib/store');

const days = store.readAll();
const all = [];
for (const [date, day] of Object.entries(days)) for (const e of day.entries) all.push({ date, e });
const show = ({ date, e }) => `${date} ${e.id} ${e.type} ${e.devopsId ? '#' + e.devopsId : '(no id)'}${e.storyId ? ' story #' + e.storyId : ''} (${e.status || '-'}) ${e.title}`;
const norm = (s) => String(s || '').toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim();

const [cmd, ...words] = process.argv.slice(2);
if (cmd === 'find') {
  const want = words.flatMap((w) => norm(w).split(' ')).filter(Boolean);
  if (!want.length) { console.error('Usage: check.js find <words>'); process.exit(1); }
  const hits = all.filter(({ e }) => { const t = norm(`${e.title} ${e.notes}`); return want.every((w) => t.includes(w)); });
  hits.forEach((h) => console.log(show(h)));
  console.log(`${hits.length} found.`);
} else if (cmd) {
  console.error(`Unknown command "${cmd}". Use no argument, or: find <words>`);
  process.exitCode = 1;
} else {
  const problems = [];
  const info = [];
  const group = (list, key) => {
    const m = new Map();
    for (const x of list) { const k = key(x); if (k) m.set(k, [...(m.get(k) || []), x]); }
    return [...m.values()].filter((g) => g.length > 1);
  };
  for (const g of group(all, ({ date, e }) => `${date}|${e.id}`)) problems.push(['Entry ID used twice', g]);
  for (const g of group(all, ({ date, e }) => store.NEEDS_ID.includes(e.type) && e.devopsId && `${date}|${e.type}|${e.devopsId}`)) (g[0].e.type === 'story' ? info : problems).push(['Same item twice on one day', g]); // a story may carry several notes a day
  const isOpen = (e) => (e.type === 'bug_draft' && e.status === 'draft') || (['question', 'blocker'].includes(e.type) && e.status === 'open');
  for (const g of group(all.filter((x) => isOpen(x.e)), ({ e }) => `${e.type}|${e.storyId}|${norm(e.title)}`)) problems.push(['Open entry with the same title', g]);
  for (const x of all) {
    const e = x.e;
    if (!store.TYPES.includes(e.type)) problems.push(['Unknown type', [x]]);
    if (store.NEEDS_ID.includes(e.type) && !e.devopsId) problems.push(['DevOps item without an ID', [x]]);
    if (e.type === 'bug_draft' && e.loggedAs && !all.some((y) => y.e.type === 'bug_opened' && y.e.devopsId === e.loggedAs)) problems.push([`Logged as ${e.loggedAs}, but that bug has no entry`, [x]]);
    if (e.type === 'test_run') {
      const r = e.run || {};
      if (!(r.pass + r.fail + r.blocked + r.notRun)) problems.push(['Test run without counts', [x]]);
      if (!r.build) info.push(['Test run without a build', [x]]);
    }
  }
  for (const [date, day] of Object.entries(days)) if (day.lastSyncError) problems.push([`${date}: last sync failed: ${day.lastSyncError.message}`, []]);
  const print = (title, list) => {
    console.log(`${title}: ${list.length}`);
    for (const [what, xs] of list.slice(0, 25)) { console.log(`  ${what}`); xs.forEach((x) => console.log(`      ${show(x)}`)); }
    if (list.length > 25) console.log(`  ... and ${list.length - 25} more`);
  };
  console.log(`${all.length} entries on ${Object.keys(days).length} days.`);
  print('Problems', problems);
  print('For information', info);
  console.log(`Test cases without a story: ${all.filter(({ e }) => e.type === 'testcase' && !e.storyId).length} (allowed, for example the Work Order plan).`);
  process.exitCode = problems.length ? 1 : 0;
}
