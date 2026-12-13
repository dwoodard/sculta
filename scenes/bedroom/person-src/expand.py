"""Expand every `def` macro in person.src.sp into plain expressions so person.sp makes zero macro calls
(Sculta allows 2048 macro calls per script and the whole bedroom is one script).
Usage: python3 -I scenes/bedroom/person-src/expand.py  (run from the repo root)"""
import re, math, sys
SRC = 'scenes/bedroom/person-src/person.src.sp'
OUT = 'scenes/bedroom/modules/person.sp'
src = open(SRC).read().split('\n')
defs = {}
body_lines = []
for l in src:
    m = re.match(r'^def (\w+)\(([^)]*)\) = (.*)$', l)
    if m:
        params = []
        for p in m.group(2).split(','):
            p = p.strip()
            if not p: continue
            if '=' in p:
                n, d = p.split('=', 1); params.append((n.strip(), d.strip()))
            else:
                params.append((p, None))
        body = m.group(3)
        # rename comprehension-bound variables so substituted args cannot be captured
        bound = set()
        for fm in re.finditer(r'\bfor\s+(\(?[\w\s,]+\)?)\s+in\b', body):
            for v in re.findall(r'\w+', fm.group(1)): bound.add(v)
        for v in bound:
            body = re.sub(r'\b%s\b(?!\s*=(?!=))' % v, '%s_%s' % (v, m.group(1)), body)
        defs[m.group(1)] = (params, body)
    else:
        body_lines.append(l)

def split_args(t):
    out = []; d = 0; cur = ''; q = False
    for ch in t:
        if ch == '"': q = not q
        if not q:
            if ch in '([': d += 1
            if ch in ')]': d -= 1
            if ch == ',' and d == 0: out.append(cur.strip()); cur = ''; continue
        cur += ch
    if cur.strip(): out.append(cur.strip())
    return out

NS = {'sin': lambda a: math.sin(a), 'cos': math.cos, 'tan': math.tan, 'sqrt': math.sqrt, 'pow': math.pow, 'atan2': math.atan2,
      'atan': math.atan, 'abs': abs, 'min': min, 'max': max, 'pi': math.pi, 'clamp': lambda x, a, b: max(a, min(b, x)),
      'floor': math.floor, 'ceil': math.ceil}
ALLOWED = set(NS)

def num(x):
    if isinstance(x, bool): return None
    if isinstance(x, int): return str(x)
    if isinstance(x, float):
        if x == int(x) and abs(x) < 1e9: return str(int(x)) if False else repr(float(x))
        return repr(round(x, 9))
    return None

def fold(t):
    # repeatedly evaluate innermost purely numeric parenthesised groups and numeric math calls
    for _ in range(40):
        changed = False
        out = []; i = 0; n = len(t)
        # find innermost groups: '(' ... ')' with no inner parens
        res = t
        pat = re.compile(r'(\b(?:sin|cos|tan|sqrt|pow|atan2|atan|abs|min|max|clamp|floor|ceil)\b)?\(([^()\[\]"]*)\)')
        def rep(m):
            nonlocal changed
            fn, inner = m.group(1), m.group(2)
            idents = set(re.findall(r'[A-Za-z_]\w*', re.sub(r'(?<=\d)e[+-]?\d+', '', inner)))
            if not idents <= ALLOWED: return m.group(0)
            if 'for' in idents: return m.group(0)
            expr = (fn or '') + '(' + inner + ')'
            if not fn and ',' in inner: return m.group(0)
            try:
                v = eval(expr.replace('//', '//'), {'__builtins__': {}}, NS)
            except Exception:
                return m.group(0)
            s = num(v)
            if s is None: return m.group(0)
            changed = True
            return '(' + s + ')' if v < 0 or not fn else s if v >= 0 else '(' + s + ')'
        res = pat.sub(rep, t)
        if res == t: break
        t = res
    return t

def atomic(a):
    return re.fullmatch(r'-?[\d.]+(e-?\d+)?|\w+', a) is not None and not a.startswith('-') or re.fullmatch(r'\(-?[\d.]+(e-?\d+)?\)', a) is not None

def wrap(a):
    return a if atomic(a) else '(' + a + ')'

CALL = re.compile(r'(?<![\w.])(' + '|'.join(sorted(defs, key=len, reverse=True)) + r')\(')

def expand(text):
    while True:
        m = CALL.search(text)
        if not m: return text
        name = m.group(1)
        i = m.end(); d = 1; j = i; q = False
        while d:
            ch = text[j]
            if ch == '"': q = not q
            if not q:
                if ch == '(': d += 1
                elif ch == ')': d -= 1
            j += 1
        args = [expand(a) for a in split_args(text[i:j - 1])]
        params, body = defs[name]
        vals = {}
        pos = [a for a in args if not re.match(r'^\w+=(?!=)', a)]
        kw = [a for a in args if re.match(r'^\w+=(?!=)', a)]
        for (pn, dv), a in zip(params, pos): vals[pn] = a
        for a in kw:
            k, v = a.split('=', 1); vals[k] = v
        for pn, dv in params:
            if pn not in vals:
                assert dv is not None, (name, pn)
                vals[pn] = dv
        vals = {k: wrap(fold(v)) for k, v in vals.items()}
        rx = re.compile(r'(?<![\w.])(' + '|'.join(re.escape(p) for p, _ in params) + r')\b(?!\s*=(?!=))') if params else None
        nb = rx.sub(lambda mm: vals[mm.group(1)], body) if rx else body
        nb = fold(expand(nb))
        text = text[:m.start()] + '(' + nb + ')' + text[j:]

out = []
for l in body_lines:
    if l.startswith('#') or not l.strip():
        out.append(l); continue
    out.append(fold(expand(l)))
open(OUT, 'w').write('\n'.join(out))
print('wrote', OUT, sum(len(x) for x in out), 'bytes')
