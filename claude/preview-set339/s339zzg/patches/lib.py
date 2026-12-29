# set 339zzg: helpers of the patch scripts (keeps each file's own line endings)
import io, re, json, collections
G = 'D:/GitHub/automon-scratch/s339zzf/g/'
_crlf = {}

def rd(p):
    s = io.open(G + p, encoding='utf-8', newline='').read()
    _crlf[p] = '\r\n' in s
    return s.replace('\r\n', '\n')

def wr(p, s):
    if _crlf.get(p):
        s = s.replace('\n', '\r\n')
    io.open(G + p, 'w', encoding='utf-8', newline='').write(s)

def tabs(s):
    return re.sub(r'(?m)^( {4})+', lambda m: '\t' * (len(m.group(0)) // 4), s)

def sub(s, a, b, n=1):
    a = tabs(a); b = tabs(b)
    assert s.count(a) == n, (s.count(a), a[:110])
    return s.replace(a, b)

def func(s, name, body):  # replace a whole function (up to the next line that starts in column 0)
    m = re.search(r'(?ms)^(static )?func ' + name + r'\([^\n]*\n.*?(?=^\S|\Z)', s)
    assert m, name
    return s[:m.start()] + tabs(body).strip('\n') + '\n\n' + s[m.end():]

def js(p):
    return json.loads(rd(p), object_pairs_hook=collections.OrderedDict)

def save_js(p, d):
    wr(p, '{\n' + ',\n'.join('%s: %s' % (json.dumps(k, ensure_ascii=False), json.dumps(v, ensure_ascii=False)) for k, v in d.items()) + '\n}\n')

def texts(t):  # key: (thai or None = keep, english)
    th = js('data/ui_th.json'); en = js('data/ui_en.json')
    for k, (a, b) in t.items():
        assert a is not None or k in th, k
        if a is not None:
            th[k] = a
        en[k] = b
    save_js('data/ui_th.json', th); save_js('data/ui_en.json', en)
