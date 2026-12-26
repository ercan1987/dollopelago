"""Sucht zwei GDScript-Fallen. 1: In einer Zeile hängt alles nach einem inneren „if x: a; b“ oder „for“ mit an diesem if. 2: Ein else in der nächsten Zeile gehört zum inneren if.
python3 tools/fallen.py          zeigt nur Stellen, die noch niemand angesehen hat. Jede einzeln prüfen!
python3 tools/fallen.py --gut    merkt sich alle jetzigen Stellen als geprüft (tools/fallen_gut.txt)"""
import sys, re, glob, os, hashlib
F = [a for a in sys.argv[1:] if a[0] != '-'] or sorted(glob.glob('scripts/*.gd') + glob.glob('tools/*.gd') + glob.glob('tests/*.gd'))
G = 'tools/fallen_gut.txt'; gut = set(open(G).read().split()) if os.path.exists(G) else set(); alle = set(); offen = 0
def melde(f, zeile, text):
    global offen
    h = hashlib.sha1((os.path.basename(f) + zeile.strip()).encode()).hexdigest()[:12]; alle.add(h)
    if h not in gut and '--gut' not in sys.argv: offen += 1; print(text)
def teile(z):      # an ; außerhalb von Klammern und Text trennen
    o, t, s, a = [], 0, '', 0
    for i, c in enumerate(z):
        if s:
            if c == s and z[i - 1] != '\\': s = ''
        elif c in '"\'': s = c
        elif c in '([{': t += 1
        elif c in ')]}': t -= 1
        elif c == '#' and t == 0: z = z[:i]; break
        elif c == ';' and t == 0: o.append(z[a:i].strip()); a = i + 1
    o.append(z[a:].strip()); return [x for x in o if x]
for f in F:
    for nr, z in enumerate(open(f), 1):
        L = teile(z.strip())
        for i, x in enumerate(L):
            if i and re.match(r'(if|for|while) ', x) and i < len(L) - 1:
                melde(f, z, f'{f}:{nr}: ... {x[:90]} ;; {" ; ".join(L[i + 1:])[:150]}'); break
    # Zweite Falle: ein else in der nächsten Zeile gehört zum inneren if der Zeile darüber
    Z = open(f).read().split('\n')
    for i in range(len(Z) - 1):
        ein = lambda q: len(q) - len(q.lstrip('\t'))
        if ein(Z[i]) != ein(Z[i + 1]) or not re.match(r'\s*(else|elif)\b', Z[i + 1]): continue
        L = teile(Z[i].strip()); k = re.match(r'(if|elif|for|while)\b', Z[i].strip())
        if k and (any(re.match(r'if ', x) for x in L[1:]) or re.search(r': if ', re.sub(r'"[^"]*"', '""', L[0]))): melde(f, Z[i] + Z[i + 1], f'{f}:{i + 2}: else gehört zum inneren if von Zeile {i + 1}: {Z[i].strip()[:110]}')
if '--gut' in sys.argv: open(G, 'w').write('\n'.join(sorted(alle)) + '\n'); print(len(alle), 'Stellen als geprüft gemerkt')
elif not offen: print('Keine ungeprüften Stellen')
