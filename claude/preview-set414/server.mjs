// Set 414b review page: local only (127.0.0.1). Serves index.html + rows.json, writes the owner's answers to answers.json.
// Start: node D:/GitHub/automon-scratch/set414/server.mjs  → http://localhost:5414
import http from 'node:http';
import fs from 'node:fs';
const DIR = 'D:/GitHub/automon-scratch/set414/', FONT = 'D:/GitHub/automon-scratch/s339zzf/g/data/fonts/', PORT = Number(process.env.PORT) || 5414;
const ANS = process.env.ANSWERS || DIR + 'answers.json';
const FILES = { '/': ['index.html', 'text/html; charset=utf-8'], '/rows.json': ['rows.json', 'application/json; charset=utf-8'] };
const FONTS = new Set(['Mitr-Medium.ttf', 'IBMPlexSansThai-Regular.ttf', 'IBMPlexSansThai-SemiBold.ttf']);
const HOSTS = new Set([`localhost:${PORT}`, `127.0.0.1:${PORT}`]);
const read = () => (fs.existsSync(ANS) ? JSON.parse(fs.readFileSync(ANS, 'utf8')) : {});
const end = (res, code, type, body) => { res.writeHead(code, { 'Content-Type': type, 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff',
  'Content-Security-Policy': "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'" }); res.end(body); };
function valid(a) { // { key: { st: ok|edit|null, text, shown } }
  if (!a || typeof a !== 'object' || Array.isArray(a)) return false;
  return Object.entries(a).every(([k, v]) => /^[\w/-]{1,60}$/.test(k) && k !== '__proto__' && (v === null ||
    (typeof v === 'object' && (v.st === 'ok' || v.st === 'edit') && typeof v.text === 'string' && v.text.length <= 600 && typeof v.shown === 'string' && v.shown.length <= 600)));
}
http.createServer((req, res) => {
  if (!HOSTS.has(req.headers.host)) return end(res, 403, 'text/plain', 'host');
  const url = (req.url || '/').split('?')[0];
  if (req.method === 'GET' && FILES[url]) return end(res, 200, FILES[url][1], fs.readFileSync(DIR + FILES[url][0]));
  if (req.method === 'GET' && url === '/answers') return end(res, 200, 'application/json; charset=utf-8', JSON.stringify(read()));
  if (req.method === 'GET' && url.startsWith('/font/') && FONTS.has(url.slice(6))) return end(res, 200, 'font/ttf', fs.readFileSync(FONT + url.slice(6)));
  if (req.method === 'POST' && url === '/answers') {
    if (req.headers['content-type'] !== 'application/json' || (req.headers.origin && !HOSTS.has(req.headers.origin.replace('http://', '')))) return end(res, 403, 'text/plain', 'origin');
    let b = '', big = false;
    req.setEncoding('utf8');
    req.on('data', d => { b += d; if (b.length > 400000) { big = true; req.destroy(); } });
    req.on('end', () => {
      if (big) return;
      try {
        const ch = JSON.parse(b); if (!valid(ch)) return end(res, 400, 'text/plain', 'bad answer');
        const all = read(), at = new Date().toISOString();
        for (const [k, v] of Object.entries(ch)) { if (v === null) delete all[k]; else all[k] = { st: v.st, text: v.text, shown: v.shown, at }; }
        fs.writeFileSync(ANS + '.tmp', JSON.stringify(all, null, 1)); fs.renameSync(ANS + '.tmp', ANS);
        end(res, 200, 'application/json', JSON.stringify({ n: Object.keys(all).length }));
      } catch (e) { end(res, 500, 'text/plain', String(e.message)); }
    });
    return;
  }
  end(res, 404, 'text/plain', 'not found');
}).listen(PORT, '127.0.0.1', () => console.log('http://localhost:' + PORT));
