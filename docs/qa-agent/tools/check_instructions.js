#!/usr/bin/env node
'use strict';
// Read-only check of the QA Agent instruction files. Usage: node docs/qa-agent/tools/check_instructions.js
// Checks: links and paths exist, no loops between files, every file is in the index and reachable from CLAUDE.md, main rules are present.
const fs = require('fs');
const path = require('path');
const ROOT = path.resolve(__dirname, '../../..');
const DIRS = ['docs/qa-agent', 'docs/qa-templates', 'docs/workflows'];
const ARCHIVE = ['docs/qa-agent/UPGRADE-BASELINE.md', 'docs/qa-agent/UPGRADE-VALIDATION-REPORT.md'];
const INDEX = 'docs/qa-agent/INSTRUCTION-INDEX.md';
const PATH_START = /^(docs|dashboard|QA-Database-Reference|scripts|tests)\/|^CLAUDE\.md$/;
const MUST_HAVE = [ // text that must stay in CLAUDE.md
  'MAIN RULE: never save a Bug on Azure DevOps', 'I never create or save a Bug work item on Azure DevOps',
  'Rule 1: log in the same step', 'Never invent or guess an Azure DevOps ID', "without the user's explicit approval",
  'Azure DevOps is the source of truth for status', 'Evidence integrity', 'No Pass without evidence', 'No assumptions',
  '## Executive Summary check', '## Stock quantity check', 'Every story QA tests must join the plan', 'Never | Save or create a Bug',
];
const read = (f) => fs.readFileSync(path.join(ROOT, f), 'utf8');
const errors = [];
const files = ['CLAUDE.md'];
for (const d of DIRS) for (const f of fs.readdirSync(path.join(ROOT, d))) if (f.endsWith('.md')) files.push(`${d}/${f}`);

const graph = {};   // markdown links only
const mentions = {}; // links and paths in backticks
let checked = 0;
for (const f of files) {
  const text = read(f);
  graph[f] = []; mentions[f] = new Set();
  const see = (target, raw) => {
    checked++;
    if (!fs.existsSync(path.join(ROOT, target))) errors.push(`${f}: path not found: ${raw}`);
    mentions[f].add(target.replace(/\/$/, ''));
  };
  for (const m of text.matchAll(/\]\(([^)\s]+)\)/g)) {
    if (/^(https?:|#|mailto:)/.test(m[1])) continue;
    const t = path.posix.normalize(path.posix.join(path.posix.dirname(f), decodeURI(m[1].split('#')[0])));
    see(t, m[1]);
    if (files.includes(t)) graph[f].push(t);
  }
  for (const m of text.matchAll(/`([^`\n]+)`/g)) {
    for (const w of m[1].split(/\s+/)) if (PATH_START.test(w) && !/[<>*]|YYYY|NN|\.\.\./.test(w)) see(w, w);
  }
}

// Loops
const state = {};
const walk = (f, trail) => {
  if (state[f] === 2) return;
  if (state[f] === 1) { errors.push(`loop: ${[...trail.slice(trail.indexOf(f)), f].join(' > ')}`); return; }
  state[f] = 1;
  for (const t of graph[f]) walk(t, [...trail, f]);
  state[f] = 2;
};
files.forEach((f) => walk(f, []));

// Index and reachability (from CLAUDE.md, directly or through another file)
const covered = (set, f) => set.has(f) || set.has(path.posix.dirname(f));
const reached = new Set(['CLAUDE.md']);
for (let grew = true; grew;) {
  grew = false;
  for (const f of files) if (!reached.has(f) && [...reached].some((r) => r !== INDEX && covered(mentions[r], f))) { reached.add(f); grew = true; }
}
for (const f of files) {
  if (f !== INDEX && f !== 'CLAUDE.md' && !covered(mentions[INDEX], f)) errors.push(`${f}: not in the index`);
  if (f !== 'CLAUDE.md' && !ARCHIVE.includes(f) && !reached.has(f)) errors.push(`${f}: no trigger leads to it`);
}

const main = read('CLAUDE.md');
for (const s of MUST_HAVE) if (!main.includes(s)) errors.push(`CLAUDE.md: main rule text missing: "${s}"`);
const lines = main.split('\n').length - 1;
if (lines > 200) errors.push(`CLAUDE.md has ${lines} lines, the limit is 200`);

console.log(`${files.length} files, ${checked} paths and links checked, CLAUDE.md ${lines} lines, ${main.length} characters.`);
for (const e of errors) console.log('  !', e);
console.log(errors.length ? `${errors.length} problem(s).` : 'No problems found.');
process.exitCode = errors.length ? 1 : 0;
