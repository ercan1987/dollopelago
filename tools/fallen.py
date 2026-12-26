"""Sucht die GDScript-Falle: in einer Zeile hängt alles nach einem inneren „if x: a; b“ oder „for“ mit an diesem if.
python3 tools/fallen.py [Dateien]   zeigt Zeilen, in denen nach einem inneren if/for/while noch weitere Anweisungen folgen"""
import sys, re, glob, subprocess
F = sys.argv[1:] or glob.glob('scripts/*.gd')
neu = subprocess.run(['git', 'diff', '-U0', 'HEAD', '--'] + F, capture_output=True, text=True).stdout if not sys.argv[1:] else ''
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
                if not sys.argv[1:] and ('+' + z.rstrip('\n')) not in neu and subprocess.run(['git', 'ls-files', '--error-unmatch', f], capture_output=True).returncode == 0: break
                print(f'{f}:{nr}: ... {x[:90]} ;; {" ; ".join(L[i + 1:])[:150]}'); break
    # Zweite Falle: ein else in der nächsten Zeile gehört zum inneren if der Zeile darüber
    Z = open(f).read().split('\n')
    for i in range(len(Z) - 1):
        ein = lambda q: len(q) - len(q.lstrip('\t'))
        if ein(Z[i]) != ein(Z[i + 1]) or not re.match(r'\s*(else|elif)\b', Z[i + 1]): continue
        L = teile(Z[i].strip()); k = re.match(r'(if|elif|for|while)\b', Z[i].strip())
        if k and (any(re.match(r'if ', x) for x in L[1:]) or re.search(r': if ', re.sub(r'"[^"]*"', '""', L[0]))): print(f'{f}:{i + 2}: else gehört zum inneren if von Zeile {i + 1}: {Z[i].strip()[:110]}')
