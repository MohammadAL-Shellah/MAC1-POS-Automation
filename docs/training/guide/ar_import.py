"""Adds translations to ar.json. Usage: python ar_import.py <units.json> <file with lines: number|Arabic> ...
units.json is a copy of ar_missing.json. A number that is not in the files keeps its English text (screen names).
Short forms: a leading @ is the sentence 'After this chapter you can:', and <b~> copies the colour of the English text."""
import sys, json, re, os
U = json.load(open(sys.argv[1], encoding='utf-8')); D = json.load(open('ar.json', encoding='utf-8')) if os.path.exists('ar.json') else {}
T = {}
for f in sys.argv[2:]:
    for l in open(f, encoding='utf-8'):
        if l.strip(): n, v = l.rstrip('\n').split('|', 1); assert int(n) not in T, n; T[int(n)] = v
for i, k in enumerate(U):
    v = T.get(i, '')
    if v.startswith('@'): v = '<b>بعد هذا الفصل تستطيع أن:</b> ' + v[1:]
    st = re.findall(r'<b( style="[^"]*")>', k); assert v.count('<b~>') in (0, len(st)), (i, k)
    for s in st: v = v.replace('<b~>', f'<b{s}>', 1)
    if v and k.startswith('<i></i>'): v = '<i></i>' + v
    D[k] = v
json.dump(D, open('ar.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print('texts', len(U), 'Arabic', sum(1 for i in range(len(U)) if i in T))
# numbers in the English text that are not in the Arabic text
for i, k in enumerate(U):
    if i in T:
        a = re.findall(r'\d[\d.,]*\d|\d', re.sub('<[^>]*>', '', k)); b = re.sub('<[^>]*>', '', D[k])
        m = [x for x in a if x not in b]
        if m: print('check numbers', i, m, '|', k[:80])
        for x in re.findall(r'<b>([A-Z][^<]*)</b>', k):
            if x not in D[k]: print('check name', i, x)
