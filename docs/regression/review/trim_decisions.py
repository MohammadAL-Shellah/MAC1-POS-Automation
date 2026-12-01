# Regression trim of 1 December 2026: target level per case (S, C, F) or R (removed from the regression suites, stays in its story plan).
import csv, sys, os
D = os.path.dirname(os.path.abspath(__file__))
CORE = {1929,1931,2217,2226,2269,2242}          # moved down from Smoke
SMOKE_R = {2199,2236,2266,2322,2324,2235}
CORE_R = {1887,1913,1915,1919,1923,1927,1932,1936,1953,1960,1989,1992,2009,2011,2013,2026,2028,2030,2031,
          2056,2061,2073,2084,2202,2204,2218,2220,2222,2224,2227,2230,2231,2239,2253,2257,2333,2344,2350,2352,2357}
FULL_KEEP = {1894,1924,1942,1948,1949,1972,1985,1986,1996,2000,2005,2019,2047,2053,2065,2075,2200,2209,2210,2232,2246,2359}
lv = {'2181':'S','2182':'C','2183':'F'}
rows = []
for s, i, t in csv.reader(open(os.path.join(D,'Suites_before_trim_2026-12-01.tsv'), encoding='utf-8-sig'), delimiter='\t'):
    i = int(i); old = lv[s]
    if old == 'S': new = 'R' if i in SMOKE_R else ('C' if i in CORE else 'S')
    elif old == 'C': new = 'R' if i in CORE_R else 'C'
    else: new = 'F' if i in FULL_KEEP else 'R'
    rows.append((old, new, i, t))
with open(os.path.join(D,'Trim_2026-12-01.tsv'),'w',encoding='utf-8') as f:
    for r in rows: f.write('\t'.join(map(str,r))+'\n')
from collections import Counter
print(Counter((o,n) for o,n,_,_ in rows)); print('after', Counter(n for _,n,_,_ in rows))
