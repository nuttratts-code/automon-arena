'use strict';
// set 296 (owner A1+A3, B1 C1 D1 E1): pixel-art checker for the hub — pure functions, no DOM writes.
// Input = RGBA pixels at native pixel size. Output = issues {lvl ok|warn|bad, key, text, pts [[x,y]...], frames?}.
// Thresholds are first guesses (ค่าเสนอ) tuned on the 48×48 PixelLab stills of set 258–283.
const PXC = (() => {
  const MAX = 256; // bigger pictures are not pixel sprites (painted / video stills) unless they are a clean ×N blow-up
  // set 310 step-check thresholds — owner B2: calibrated on 978 PMD reference idles (frame 1, side row; claude/ref-idle-timing-size.md §4b):
  // warn above PMD p90 (thin1: p99, p90 = 0) · merge: warn below PMD p10, the fix helper aims for ≥ mergeFix (plan L1) · legs: info only (PMD p25 = 0 → not a defect signal)
  const T = { thin1: 1.2, jaggy: 4.0, merge: 3.2, mergeFix: 8, pillow: 0.035, band: 6.5, black: 17.4, volume: 0.12, starExtra: 4 };
  const lum = (r, g, b) => (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
  function hsv(r, g, b) {
    const mx = Math.max(r, g, b), mn = Math.min(r, g, b), d = mx - mn;
    let hh = 0;
    if (d) hh = mx === r ? ((g - b) / d) % 6 : mx === g ? (b - r) / d + 2 : (r - g) / d + 4;
    return [(hh * 60 + 360) % 360, mx ? d / mx : 0, mx / 255];
  }
  // CIE Lab distance (ΔE76) — "two colours look the same"
  function lab(r, g, b) {
    const f = (c) => { c /= 255; return c > 0.04045 ? ((c + 0.055) / 1.055) ** 2.4 : c / 12.92; };
    const R = f(r), G = f(g), B = f(b);
    const X = (R * 0.4124 + G * 0.3576 + B * 0.1805) / 0.95047, Y = R * 0.2126 + G * 0.7152 + B * 0.0722, Z = (R * 0.0193 + G * 0.1192 + B * 0.9505) / 1.08883;
    const t = (v) => (v > 0.008856 ? Math.cbrt(v) : 7.787 * v + 16 / 116);
    return [116 * t(Y) - 16, 500 * (t(X) - t(Y)), 200 * (t(Y) - t(Z))];
  }
  const dE = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
  const hex = (c) => '#' + c.slice(0, 3).map((v) => v.toString(16).padStart(2, '0')).join('');

  // a big picture made of N×N blocks → shrink to native pixels; null = not a pixel sprite
  function blockSize(d, W, H) {
    const same = (i, j) => d[i] === d[j] && d[i + 1] === d[j + 1] && d[i + 2] === d[j + 2] && d[i + 3] === d[j + 3];
    let g = 0;
    const gcd = (a, b) => (b ? gcd(b, a % b) : a);
    for (let y = 0; y < H; y += Math.max(1, H >> 5)) { let run = 1; for (let x = 1; x <= W; x++) { if (x < W && same((y * W + x) * 4, (y * W + x - 1) * 4)) run++; else { g = gcd(g, run); run = 1; } } }
    return g;
  }
  function shrink(d, W, H, k) {
    const w = W / k, hgt = H / k, o = new Uint8ClampedArray(w * hgt * 4);
    for (let y = 0; y < hgt; y++) for (let x = 0; x < w; x++) { const s = ((y * k) * W + x * k) * 4, t = (y * w + x) * 4; for (let c = 0; c < 4; c++) o[t + c] = d[s + c]; }
    return o;
  }
  function prepare(d, W, H) {
    if (W <= MAX && H <= MAX) return { d, W, H, k: 1 };
    const k = blockSize(d, W, H);
    if (k > 1 && W % k === 0 && H % k === 0 && W / k <= MAX && H / k <= MAX) return { d: shrink(d, W, H, k), W: W / k, H: H / k, k };
    return null;
  }

  // one picture (still or one frame)
  function analyse(d0, W0, H0) {
    const P = prepare(d0, W0, H0);
    if (!P) return { pixel: false, issues: [['warn', 'big', `ภาพ ${W0}×${H0} ไม่ใช่ภาพพิกเซล (ใหญ่เกิน ${MAX} px และไม่ใช่ภาพขยายเท่าตัว) ตรวจข้อพิกเซลไม่ได้`, []]].map(mk) };
    const { d, W, H, k } = P;
    const A = (x, y) => (x < 0 || y < 0 || x >= W || y >= H ? 0 : d[(y * W + x) * 4 + 3]);
    const key = (x, y) => { const i = (y * W + x) * 4; return (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]; };
    const solid = (x, y) => A(x, y) === 255;
    const issues = [];
    // colours
    const cnt = new Map(), semi = [];
    let body = 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const a = A(x, y);
      if (!a) continue;
      if (a < 255) { semi.push([x, y]); continue; }
      body++; const kk = key(x, y); cnt.set(kk, (cnt.get(kk) || 0) + 1);
    }
    if (!body) return { pixel: true, W, H, k, palette: [], issues: [mk(['bad', 'empty', 'ภาพว่าง ไม่มีเม็ดทึบเลย', []])] };
    const pal = [...cnt].map(([kk, n]) => { const c = [kk >> 16, (kk >> 8) & 255, kk & 255]; return { k: kk, c, n, hex: hex(c), L: lum(...c), lab: lab(...c), hsv: hsv(...c) }; }).sort((a, b) => b.n - a.n);
    const byKey = new Map(pal.map((p) => [p.k, p]));
    const ptsOf = (pred) => { const o = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (solid(x, y) && pred(key(x, y), x, y)) o.push([x, y]); return o; };

    issues.push(semi.length ? ['bad', 'semi', `จุดโปร่งครึ่งๆ ${semi.length} เม็ด (ขอบฟุ้ง) ในเกมจะเห็นเป็นขอบจางหรือขอบสีแปลก`, semi] : ['ok', 'semi', 'ไม่มีจุดโปร่งครึ่งๆ', []]);
    issues.push(pal.length > 32 ? ['bad', 'count', `ใช้ ${pal.length} สี เยอะเกินภาพพิกเซล (ปกติ 8–24) ภาพจะดูเลอะ`, []]
      : pal.length > 24 ? ['warn', 'count', `ใช้ ${pal.length} สี ค่อนข้างเยอะ ลองรวมสีที่ใกล้กัน`, []] : ['ok', 'count', `ใช้ ${pal.length} สี`, []]);

    // near-duplicate colours: the smaller one of each pair is marked
    const near = [];
    for (let i = 0; i < pal.length; i++) for (let j = i + 1; j < pal.length; j++) if (dE(pal[i].lab, pal[j].lab) < 7) near.push([pal[i], pal[j]]);
    if (near.length) {
      const minor = new Set(near.map(([a, b]) => (a.n >= b.n ? b.k : a.k)));
      issues.push(['warn', 'near', `สีเกือบซ้ำ ${near.length} คู่ (${near.slice(0, 4).map(([a, b]) => a.hex + '≈' + b.hex).join(', ')}${near.length > 4 ? ' …' : ''}) ตาแยกไม่ออก ทำให้ภาพเลอะ รวมเป็นสีเดียวได้`, ptsOf((kk) => minor.has(kk))]);
    } else issues.push(['ok', 'near', 'ไม่มีสีเกือบซ้ำ', []]);

    // edge pixels = solid pixels touching see-through (4 sides). Outline colour = the most common edge colour.
    const isEdge = (x, y) => solid(x, y) && (!A(x - 1, y) || !A(x + 1, y) || !A(x, y - 1) || !A(x, y + 1));
    const edgeCnt = new Map(); let edgeN = 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (isEdge(x, y)) { edgeN++; const kk = key(x, y); edgeCnt.set(kk, (edgeCnt.get(kk) || 0) + 1); }
    const olK = [...edgeCnt].sort((a, b) => b[1] - a[1])[0][0], ol = byKey.get(olK);
    const inner = (x, y) => { // mean lightness of the solid pixels one step inside
      let s = 0, n = 0;
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (solid(x + dx, y + dy) && !isEdge(x + dx, y + dy)) { s += byKey.get(key(x + dx, y + dy)).L; n++; }
      return n ? s / n : null;
    };
    const light = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!isEdge(x, y)) continue;
      const L = byKey.get(key(x, y)).L, inL = inner(x, y);
      // sel-out is fine (edge darker than inside); flagged = edge clearly lighter than the outline AND not darker than the inside
      if (L > ol.L + 0.25 && (inL === null || L >= inL - 0.02)) light.push([x, y]);
    }
    const olDark = ol.L < 0.3;
    issues.push(!olDark ? ['warn', 'edge', `เส้นขอบหลักเป็นสี ${ol.hex} ไม่ใช่สีเข้ม ตัวอาจกลืนกับฉาก`, []]
      : light.length > Math.max(3, edgeN * 0.06) ? ['bad', 'edge', `ขอบขาด / ขอบสว่าง ${light.length} เม็ด (จาก ${edgeN}) เส้นขอบเข้มไม่ต่อกัน`, light]
        : light.length ? ['warn', 'edge', `ขอบสว่างบางจุด ${light.length} เม็ด ดูว่าตั้งใจไหม`, light] : ['ok', 'edge', `เส้นขอบเข้ม ${ol.hex} ต่อกันดี`, []]);
    // set 298 (owner B): 99.7 % of the PMD reference use ONE pure black outline; a near-black outline reads as a second dark colour
    if (olDark && ol.hex !== '#000000') issues.push(['warn', 'olblack', `เส้นขอบเป็น ${ol.hex} ไม่ใช่ดำสนิท #000000 (งานต้นแบบเกือบทั้งหมดใช้ดำสนิท)`, []]);

    // L-corners: an outline pixel with two perpendicular outline neighbours whose diagonal is open → extra corner pixel (not pixel-perfect)
    const isOl = (x, y) => solid(x, y) && key(x, y) === olK;
    const lc = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!isOl(x, y) || !isEdge(x, y)) continue;
      const nb = [[1, 0], [-1, 0], [0, 1], [0, -1]].filter(([dx, dy]) => isOl(x + dx, y + dy));
      if (nb.length !== 2 || nb[0][0] === -nb[1][0] && nb[0][1] === -nb[1][1]) continue;
      const [ax, ay] = nb[0], [bx, by] = nb[1];
      // outer corner (both other sides open) with the inside diagonal filled = the corner pixel can go, the line stays joined
      if (!A(x - ax, y - ay) && !A(x - bx, y - by) && solid(x + ax + bx, y + ay + by)) lc.push([x, y]);
    }
    // set 298 (owner A): calibrated on 298 PMD reference idles — warn above their p75 (1.3 L corners per 100 body px)
    issues.push(lc.length > Math.max(3, body * 0.013) ? ['warn', 'corner', `มุมขอบเป็นตัว L ${lc.length} จุด เส้นดูหนาเป็นหยัก ลบเม็ดมุมได้`, lc] : ['ok', 'corner', lc.length ? `มุมตัว L ${lc.length} จุด (น้อย รับได้)` : 'ไม่มีมุมขอบตัว L', lc]);

    // orphans: a solid pixel unlike all 8 neighbours. Floating specks (no solid neighbour) are bad.
    const orph = [], speck = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!solid(x, y)) continue;
      const me = key(x, y), p = byKey.get(me);
      let same = 0, sol = 0, sL = 0;
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
        if (!dx && !dy) continue;
        if (A(x + dx, y + dy)) { sol++; if (solid(x + dx, y + dy)) { const kk = key(x + dx, y + dy); if (dE(byKey.get(kk).lab, p.lab) < 7) same++; sL += byKey.get(kk).L; } }
      }
      if (!sol) speck.push([x, y]);
      else if (!same && sol >= 6 && me !== olK && Math.abs(p.L - sL / sol) > 0.2) orph.push([x, y]);
    }
    if (speck.length) issues.push(['bad', 'speck', `เม็ดลอยหลุดจากตัว ${speck.length} เม็ด (ไม่ติดกับอะไรเลย)`, speck]);
    // set 298 (owner A): single pixels are normal texture in the PMD reference (median 4, p90 7.3 per 100 body px) → warn only above p90
    issues.push(orph.length > Math.max(14, body * 0.073) ? ['warn', 'orphan', `เม็ดเดี่ยวแปลกปลอม ${orph.length} เม็ด ภาพดูเป็นจุดๆ (ตา/ประกายตั้งใจได้)`, orph]
      : ['ok', 'orphan', orph.length ? `เม็ดเดี่ยว ${orph.length} เม็ด (ปกติ เป็นลายผิว/ตา/ประกาย)` : 'ไม่มีเม็ดเดี่ยวแปลกปลอม', orph]);

    // readability: lightness spread of the body (outline excluded) — a flat grey view = hard to read
    const Ls = []; for (const p of pal) if (p.k !== olK) for (let i = 0; i < Math.min(p.n, 400); i++) Ls.push(p.L);
    Ls.sort((a, b) => a - b);
    const q = (f) => Ls[Math.min(Ls.length - 1, Math.floor(Ls.length * f))] ?? 0;
    const spread = q(0.9) - q(0.1);
    issues.push(spread < 0.18 ? ['warn', 'value', `ความสว่างของตัวใกล้กันมาก (ช่วง ${Math.round(spread * 100)}%) ภาพขาวดำจะแบน มองไม่ออกว่าส่วนไหนเป็นอะไร`, []]
      : ['ok', 'value', `ความสว่างต่างกันพอ (ช่วง ${Math.round(spread * 100)}%)`, []]);

    // grey shading: a dull, darker colour that mostly sits next to one saturated lighter colour = shadow done by adding grey/black
    const grey = [];
    for (const p of pal) {
      if (p.k === olK || p.hsv[1] > 0.14 || p.L < 0.08) continue;
      const near2 = new Map(); let tot = 0;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        if (!solid(x, y) || key(x, y) !== p.k) continue;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (solid(x + dx, y + dy)) { const kk = key(x + dx, y + dy); if (kk !== p.k && kk !== olK) { near2.set(kk, (near2.get(kk) || 0) + 1); tot++; } }
      }
      const top = [...near2].sort((a, b) => b[1] - a[1])[0];
      if (!top || top[1] < tot * 0.5) continue;
      const nb = byKey.get(top[0]);
      if (nb.hsv[1] > 0.35 && nb.L > p.L + 0.05 && p.n >= 3) grey.push(p);
    }
    if (grey.length) { const gs = new Set(grey.map((p) => p.k)); issues.push(['warn', 'grey', `เงาเป็นสีเทาเฉยๆ ${grey.map((p) => p.hex).join(', ')} บนส่วนที่มีสี เงาควรเข้มขึ้นและเหลือบสี (เช่น ส้ม→แดงเข้ม) ไม่ใช่เทา`, ptsOf((kk) => gs.has(kk))]); }
    else issues.push(['ok', 'grey', 'เงาไม่เป็นสีเทาตุ่น', []]);

    // light direction: where the bright side of the body is (centroid-weighted lightness)
    let cx = 0, cy = 0, n = 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (solid(x, y) && !isEdge(x, y)) { cx += x; cy += y; n++; }
    let lx = 0, ly = 0, mL = 0;
    if (n) {
      cx /= n; cy /= n;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (solid(x, y) && !isEdge(x, y)) mL += byKey.get(key(x, y)).L;
      mL /= n;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (solid(x, y) && !isEdge(x, y)) { const v = byKey.get(key(x, y)).L - mL; lx += v * (x - cx); ly += v * (y - cy); }
      const m = Math.hypot(lx, ly) / n;
      const dir = (ly < -Math.abs(lx) * 0.4 ? 'บน' : ly > Math.abs(lx) * 0.4 ? 'ล่าง' : '') + (lx < -Math.abs(ly) * 0.4 ? 'ซ้าย' : lx > Math.abs(ly) * 0.4 ? 'ขวา' : '');
      if (m < 0.02) issues.push(['ok', 'light', 'แสงเงาบนตัวกระจายเท่าๆ กัน (ไม่เห็นทิศแสงชัด)', []]);
      else { const below = ly > Math.abs(lx) * 2 && m > 0.04; // only a clear light-from-below is flagged; body shape skews the rest
        issues.push([below ? 'warn' : 'ok', 'light', `ด้านสว่างอยู่ทาง${dir || 'กลาง'}${below ? ' แสงมาจากด้านล่าง ดูแปลกในฉากที่แดดมาจากบน' : ''}`, []]); }
    }
    return { pixel: true, W, H, k, palette: pal.map(({ c, n, hex: hx }) => ({ c, n, hex: hx })), outline: ol.hex, issues: issues.map(mk) };
  }
  function mk([lvl, key, text, pts]) { return { lvl, key, text, pts }; }

  // a frame sheet: every frame checked + frame-to-frame problems. frames = [{d, W, H}]; still = palette hexes of the ★ still (optional)
  function analyseFrames(frames, stillHex) {
    const per = frames.map((f) => analyse(f.d, f.W, f.H));
    const out = [];
    const W = frames[0].W, H = frames[0].H;
    if (!per[0].pixel) return { per, issues: per[0].issues };
    // merge per-frame issues by key: worst level, total marks, list of frames
    const rank = { ok: 0, warn: 1, bad: 2 };
    const keys = [...new Set(per.flatMap((p) => p.issues.map((i) => i.key)))];
    for (const k of keys) {
      const hits = per.map((p, fi) => [fi, p.issues.find((i) => i.key === k)]).filter(([, i]) => i);
      const worst = hits.reduce((a, [, i]) => (rank[i.lvl] > rank[a.lvl] ? i : a), hits[0][1]);
      const bad = hits.filter(([, i]) => i.lvl !== 'ok').map(([fi]) => fi);
      out.push({ lvl: worst.lvl, key: k, text: worst.text + (bad.length && worst.lvl !== 'ok' ? ` · เฟรม ${bad.map((f) => f + 1).join(', ')}` : ''), pts: worst.pts, frames: Object.fromEntries(hits.filter(([, i]) => i.pts.length).map(([fi, i]) => [fi, i.pts])) });
    }
    // flicker: a pixel that goes A → B → A over 3 frames while its neighbours stay put
    const px = (f, x, y) => { const i = (y * W + x) * 4, d = frames[f].d; return d[i + 3] < 128 ? -1 : (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]; };
    const n = frames.length, fl = {};
    let flN = 0;
    const raw = per[0].k === 1; // a ×N blow-up sheet: per-frame checks ran on shrunk pixels, frame-to-frame marks would not line up → skipped
    if (n >= 3 && raw) for (let f = 0; f < n; f++) {
      const a = (f - 1 + n) % n, b = (f + 1) % n, pts = [];
      for (let y = 1; y < H - 1; y++) for (let x = 1; x < W - 1; x++) {
        const v = px(f, x, y), pa = px(a, x, y);
        if (v === pa || pa !== px(b, x, y)) continue;
        let still = 0; for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (px(a, x + dx, y + dy) === px(f, x + dx, y + dy)) still++;
        if (still === 4) pts.push([x, y]);
      }
      if (pts.length) { fl[f] = pts; flN += pts.length; }
    }
    const flF = Object.keys(fl).map(Number);
    out.push(flN > 2 * n ? { lvl: 'warn', key: 'flicker', text: `เม็ดกระพริบ ${flN} จุด (เม็ดเปลี่ยนสีแวบเดียวแล้วกลับ) ตอนเล่นจะเห็นเป็นจุดสั่น · เฟรม ${flF.map((f) => f + 1).join(', ')}`, pts: fl[flF[0]] || [], frames: fl }
      : { lvl: 'ok', key: 'flicker', text: flN ? `เม็ดกระพริบ ${flN} จุด (น้อย รับได้)` : 'ไม่มีเม็ดกระพริบ', pts: [], frames: fl });
    // feet row: the lowest solid row must stay the same in every frame
    const feet = frames.map((fr) => { for (let y = H - 1; y >= 0; y--) for (let x = 0; x < W; x++) if (fr.d[(y * W + x) * 4 + 3] >= 128) return y; return -1; });
    const fmin = Math.min(...feet), fmax = Math.max(...feet);
    out.push(fmax - fmin > 0 ? { lvl: 'warn', key: 'feet', text: `เท้าขยับขึ้นลง ${fmax - fmin} px ระหว่างเฟรม (แถวล่างสุด ${feet.map((v) => v + 1).join(' ')}) ในเกมตัวจะลอย/จม`, pts: [], frames: {} }
      : { lvl: 'ok', key: 'feet', text: 'เท้าอยู่แถวเดียวกันทุกเฟรม', pts: [], frames: {} });
    // colours the ★ still does not have (art-style V2.7: idle palette comes from the still)
    if (raw && stillHex && stillHex.length) {
      const allow = stillHex.map((x) => lab(parseInt(x.slice(1, 3), 16), parseInt(x.slice(3, 5), 16), parseInt(x.slice(5, 7), 16)));
      const newCol = new Map(), marks = {};
      per.forEach((p, fi) => p.palette && p.palette.forEach((c) => { if (!allow.some((a) => dE(a, lab(...c.c)) < 4)) newCol.set(c.hex, (newCol.get(c.hex) || 0) + c.n); }));
      if (newCol.size) {
        frames.forEach((fr, fi) => { const pts = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const i = (y * W + x) * 4; if (fr.d[i + 3] === 255 && newCol.has(hex([fr.d[i], fr.d[i + 1], fr.d[i + 2]]))) pts.push([x, y]); } if (pts.length) marks[fi] = pts; });
        const mf = Object.keys(marks).map(Number);
        out.push({ lvl: 'warn', key: 'newcol', text: `มี ${newCol.size} สีที่ภาพนิ่ง ★ ไม่มี (${[...newCol.keys()].slice(0, 5).join(', ')}${newCol.size > 5 ? ' …' : ''}) ชุดสีท่ายืนควรมาจากภาพนิ่ง · เฟรม ${mf.map((f) => f + 1).join(', ')}`, pts: marks[mf[0]] || [], frames: marks });
      } else out.push({ lvl: 'ok', key: 'newcol', text: 'ทุกสีมาจากภาพนิ่ง ★', pts: [], frames: {} });
    }
    // set 310: volume — body pixel count per frame vs frame 1 (squash / stretch keeps the volume)
    const vol = frames.map((fr) => { let n = 0; for (let i = 3; i < fr.d.length; i += 4) if (fr.d[i] >= 128) n++; return n; });
    const vch = vol.map((v) => (vol[0] ? Math.abs(v - vol[0]) / vol[0] : 0)), vmax = Math.max(...vch), vbad = vch.map((v, f) => (v > T.volume ? f : -1)).filter((f) => f >= 0);
    out.push(vmax > T.volume ? { lvl: 'warn', key: 'volume', text: `ขนาดตัวเปลี่ยน ${Math.round(vmax * 100)}% ระหว่างเฟรม (เกิน ${Math.round(T.volume * 100)}%) ตัวดูพองยุบ · เฟรม ${vbad.map((f) => f + 1).join(', ')}`, pts: [], frames: {}, val: Math.round(vmax * 100) + '%' }
      : { lvl: 'ok', key: 'volume', text: `ขนาดตัวคงที่ (เปลี่ยนสูงสุด ${Math.round(vmax * 100)}%)`, pts: [], frames: {}, val: Math.round(vmax * 100) + '%' });
    return { per, issues: out, palette: per[0].palette, outline: per[0].outline, W, H, k: per[0].k };
  }
  // ---------- set 310: step check "ตรวจตามขั้นตอน" (claude/plan-hub-pixel-check.md · owner I1 J1 K1 L1 L4 L6 L7 · A1 B2 C1 D1) ----------
  // geometry of one picture: solid = alpha 255 · dist = steps from see-through (1 = edge pixel) · olK = outline colour (most common edge colour)
  function geo(d, W, H) {
    const N = W * H, sol = new Uint8Array(N), K = new Int32Array(N).fill(-1), dist = new Int16Array(N);
    let body = 0;
    for (let i = 0; i < N; i++) if (d[i * 4 + 3] === 255) { sol[i] = 1; body++; K[i] = (d[i * 4] << 16) | (d[i * 4 + 1] << 8) | d[i * 4 + 2]; }
    const q = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const i = y * W + x;
      if (sol[i] && (x === 0 || y === 0 || x === W - 1 || y === H - 1 || !sol[i - 1] || !sol[i + 1] || !sol[i - W] || !sol[i + W])) { dist[i] = 1; q.push(i); }
    }
    for (let k = 0; k < q.length; k++) {
      const i = q[k], x = i % W, y = (i / W) | 0;
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const xx = x + dx, yy = y + dy; if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue;
        const j = yy * W + xx; if (sol[j] && !dist[j]) { dist[j] = dist[i] + 1; q.push(j); }
      }
    }
    const cnt = new Map(), ec = new Map();
    for (let i = 0; i < N; i++) if (sol[i]) { cnt.set(K[i], (cnt.get(K[i]) || 0) + 1); if (dist[i] === 1) ec.set(K[i], (ec.get(K[i]) || 0) + 1); }
    const olK = ec.size ? [...ec].sort((a, b) => b[1] - a[1])[0][0] : -1;
    const col = new Map([...cnt].map(([k, n]) => { const c = [k >> 16, (k >> 8) & 255, k & 255]; return [k, { k, c, n, hex: hex(c), L: lum(...c), lab: lab(...c), hsv: hsv(...c) }]; }));
    return { W, H, N, sol, K, dist, body, olK, col, edgeN: [...ec.values()].reduce((a, b) => a + b, 0) };
  }
  // colour families ("materials"): hue clusters of the body colours (outline left out); near-greys are one family
  function families(cols, olK) {
    const grey = [], hued = [];
    for (const p of cols) { if (p.k === olK) continue; (p.hsv[1] < 0.15 || p.hsv[2] < 0.15 ? grey : hued).push(p); }
    hued.sort((a, b) => a.hsv[0] - b.hsv[0]);
    const cl = [];
    for (const p of hued) { const last = cl[cl.length - 1]; if (last && p.hsv[0] - last[last.length - 1].hsv[0] <= 28) last.push(p); else cl.push([p]); }
    if (cl.length > 1 && cl[0][0].hsv[0] + 360 - cl[cl.length - 1][cl[cl.length - 1].length - 1].hsv[0] <= 28) cl[0] = cl.pop().concat(cl[0]);
    if (grey.length) cl.push(grey);
    return cl.map((ps) => {
      const n = ps.reduce((a, p) => a + p.n, 0), byL = ps.slice().sort((a, b) => a.lab[0] - b.lab[0]);
      let acc = 0, mid = byL[0]; for (const p of byL) { acc += p.n; if (acc >= n / 2) { mid = p; break; } }
      return { cols: byL, keys: new Set(ps.map((p) => p.k)), n, midL: mid.lab[0], mid };
    });
  }
  // raw numbers of the new checks (also read by the PMD calibration script, set 310 B2)
  function metrics(d, W, H) {
    const G = geo(d, W, H), { sol, K, dist, body, olK } = G;
    if (!body) return null;
    const S = (x, y) => x >= 0 && y >= 0 && x < W && y < H && sol[y * W + x] === 1;
    const out = { body, ncol: G.col.size };
    // thin1: 1-pixel strands (tip 11 chunky pixels): ≥ 2 pixels in a row with both side neighbours see-through
    const tv = (x, y) => S(x, y) && !S(x - 1, y) && !S(x + 1, y), th = (x, y) => S(x, y) && !S(x, y - 1) && !S(x, y + 1);
    const thin = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if ((tv(x, y) && (tv(x, y - 1) || tv(x, y + 1))) || (th(x, y) && (th(x - 1, y) || th(x + 1, y)))) thin.push([x, y]);
    out.thin1 = { v: thin.length / body * 100, pts: thin };
    // legs: bottom 30 % of the body — share of rows that have a see-through gap between two body parts
    let y0 = H, y1 = -1; for (let i = 0; i < G.N; i++) if (sol[i]) { const y = (i / W) | 0; y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
    const bandH = Math.max(2, Math.round((y1 - y0 + 1) * 0.3)), noGap = []; let gapRows = 0;
    for (let y = y1 - bandH + 1; y <= y1; y++) {
      let seg = 0, prev = false; for (let x = 0; x < W; x++) { const s = S(x, y); if (s && !prev) seg++; prev = s; }
      if (seg >= 2) gapRows++; else for (let x = 0; x < W; x++) if (S(x, y)) noGap.push([x, y]);
    }
    out.legs = { v: gapRows / bandH, pts: noGap };
    // jaggy: the 4 outer profiles; a run on a 1-px staircase that is ≥ 2 shorter / longer than both neighbours (3-1-3, 1-3-1) = a bump in the line
    const jag = new Set(); let jagN = 0;
    const prof = (len, get, toXY) => {
      const runs = []; let cur = null;
      for (let t = 0; t < len; t++) { const p = get(t); if (p < 0) { cur = null; continue; } if (cur && cur.p === p && cur.e === t - 1) cur.e = t; else { cur = { s: t, e: t, p }; runs.push(cur); } }
      for (let k = 1; k < runs.length - 1; k++) {
        const a = runs[k - 1], b = runs[k], c = runs[k + 1];
        if (a.e + 1 !== b.s || b.e + 1 !== c.s) continue;
        const s1 = b.p - a.p, s2 = c.p - b.p; if (Math.abs(s1) !== 1 || s1 !== s2) continue;
        const la = a.e - a.s + 1, lb = b.e - b.s + 1, lc = c.e - c.s + 1;
        if (lb <= Math.min(la, lc) - 2 || lb >= Math.max(la, lc) + 2) { jagN++; for (let t = b.s; t <= b.e; t++) jag.add(toXY(t, b.p).join(',')); }
      }
    };
    const top = (x) => { for (let y = 0; y < H; y++) if (S(x, y)) return y; return -1; }, bot = (x) => { for (let y = H - 1; y >= 0; y--) if (S(x, y)) return y; return -1; };
    const lef = (y) => { for (let x = 0; x < W; x++) if (S(x, y)) return x; return -1; }, rig = (y) => { for (let x = W - 1; x >= 0; x--) if (S(x, y)) return x; return -1; };
    prof(W, top, (t, p) => [t, p]); prof(W, bot, (t, p) => [t, p]); prof(H, lef, (t, p) => [p, t]); prof(H, rig, (t, p) => [p, t]);
    out.jaggy = { v: jagN / Math.max(1, G.edgeN) * 100, n: jagN, pts: [...jag].map((s) => s.split(',').map(Number)) };
    // materials that merge in the grey view: touching families (each ≥ 6 % of the body) whose middle L* differ little
    const fam = families([...G.col.values()], olK).filter((f) => f.n >= body * 0.06);
    const famOf = new Map(); fam.forEach((f, fi) => f.keys.forEach((k) => famOf.set(k, fi)));
    const touch = new Map();
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const i = y * W + x; if (!sol[i]) continue; const a = famOf.get(K[i]); if (a == null) continue;
      for (const j of [x + 1 < W ? i + 1 : -1, y + 1 < H ? i + W : -1]) { if (j < 0 || !sol[j]) continue; const b = famOf.get(K[j]); if (b == null || b === a) continue; const kk = Math.min(a, b) * 64 + Math.max(a, b); touch.set(kk, (touch.get(kk) || 0) + 1); }
    }
    let best = null;
    for (const [kk, n] of touch) { if (n < 3) continue; const a = fam[(kk / 64) | 0], b = fam[kk % 64], dL = Math.abs(a.midL - b.midL); if (!best || dL < best.dL) best = { dL, a, b }; }
    if (best) { const sm = best.a.n <= best.b.n ? best.a : best.b, pts = []; for (let i = 0; i < G.N; i++) if (sol[i] && sm.keys.has(K[i])) pts.push([i % W, (i / W) | 0]); out.merge = { v: best.dL, pts, a: best.a, b: best.b }; }
    else out.merge = { v: null, pts: [] };
    out.fams = fam.length;
    // pillow shading: the ring just inside the outline is darker than the middle on EVERY side (top, right, bottom, left)
    let maxD = 0, cx = 0, cy = 0; for (let i = 0; i < G.N; i++) if (sol[i]) { maxD = Math.max(maxD, dist[i]); cx += i % W; cy += (i / W) | 0; }
    cx /= body; cy /= body;
    const Lp = (i) => G.col.get(K[i]).L;
    out.pillow = { v: null, pts: [] };
    if (maxD >= 5) {
      const cMin = Math.max(4, Math.ceil(maxD * 0.5)), side = [[0, 0], [0, 0], [0, 0], [0, 0]], ring = []; let cs = 0, cn = 0;
      for (let i = 0; i < G.N; i++) {
        if (!sol[i] || K[i] === olK) continue;
        if (dist[i] >= cMin) { cs += Lp(i); cn++; } else if (dist[i] === 2 || dist[i] === 3) {
          const ang = Math.atan2(((i / W) | 0) - cy, (i % W) - cx) * 180 / Math.PI, s = ang < -135 || ang >= 135 ? 3 : ang < -45 ? 0 : ang < 45 ? 1 : 2; // 0 top · 1 right · 2 bottom · 3 left
          side[s][0] += Lp(i); side[s][1]++; ring.push([i % W, (i / W) | 0]);
        }
      }
      const sides = side.map(([s, n]) => (n >= 3 && cn ? cs / cn - s / n : null));
      if (!sides.some((v) => v == null)) out.pillow = { v: Math.min(...sides), sides, pts: ring };
    }
    // banding: a 1-px shade that hugs the outline (ring 2) in one colour for ≥ 6 px, different from everything just inside it
    const cand = new Uint8Array(G.N); let ring2 = 0;
    for (let i = 0; i < G.N; i++) {
      if (!sol[i] || dist[i] !== 2) continue; ring2++;
      if (K[i] === olK) continue;
      const x = i % W, y = (i / W) | 0; let inN = 0, diff = 0;
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const xx = x + dx, yy = y + dy; if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue; const j = yy * W + xx; if (dist[j] === 3) { inN++; if (K[j] !== K[i]) diff++; } }
      if (inN && diff === inN) cand[i] = 1;
    }
    const seen = new Uint8Array(G.N), band = [];
    for (let i = 0; i < G.N; i++) {
      if (!cand[i] || seen[i]) continue;
      const comp = [i]; seen[i] = 1;
      for (let k = 0; k < comp.length; k++) { const j = comp[k], x = j % W, y = (j / W) | 0; for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { const xx = x + dx, yy = y + dy; if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue; const m = yy * W + xx; if (cand[m] && !seen[m] && K[m] === K[i]) { seen[m] = 1; comp.push(m); } } }
      if (comp.length >= 6) for (const j of comp) band.push([j % W, (j / W) | 0]);
    }
    out.band = { v: ring2 ? band.length / ring2 * 100 : 0, pts: band };
    // black inside the body: outline-colour pixels that are not on the edge (share of the body, %)
    const blk = []; for (let i = 0; i < G.N; i++) if (sol[i] && dist[i] >= 2 && K[i] === olK) blk.push([i % W, (i / W) | 0]);
    out.black = { v: blk.length / body * 100, pts: blk };
    return out;
  }
  const STEPS = [
    { n: 1, name: 'ทรง', hint: 'ดูเงาดำก่อน: อ่านออกไหมว่าตัวอะไร ทรงมีบุคลิกไหม', views: [['sil', 'เงาดำ'], ['one', 'ขนาดจริง 1×'], ['flip', 'กลับข้าง'], ['rgb', 'ภาพจริง']], keys: ['thin1', 'legs'],
      ticks: [['readable', 'อ่านออกว่าเป็นตัวอะไรจากเงาดำอย่างเดียว'], ['shape', 'ทรงหลักมีบุคลิก (เหลี่ยม/กลม/แหลม ชัด)'], ['gaps', 'ช่องว่างระหว่างขา หาง หัว ชัด']] },
    { n: 2, name: 'ขอบ', hint: 'เส้นขอบดำสนิทเส้นเดียว ไม่หนาเป็นหยัก ไม่สะดุด', views: [['ol', 'เส้นขอบอย่างเดียว'], ['rgb', 'ภาพจริง']], keys: ['edge', 'olblack', 'corner', 'speck', 'semi', 'jaggy'],
      ticks: [['jagok', 'เส้นสะดุดที่เหลือตั้งใจไว้ (คิ้ว เขา)'], ['inner', 'เส้นในตัวไม่รกเกิน']] },
    { n: 3, name: 'สี', hint: 'ดูเป็นสีแบน: แต่ละสีมีหน้าที่ สีมาจากภาพนิ่ง ★', views: [['flat', 'สีแบน'], ['rgb', 'ภาพจริง']], keys: ['count', 'near', 'newcol'],
      ticks: [['role', 'แต่ละสีมีหน้าที่ชัด'], ['dull', 'ไม่ใช้สีทื่อ (เขียวล้วน เทาล้วน)'], ['accent', 'สีสดใช้เฉพาะจุดเด่น']] },
    { n: 4, name: 'แสงเงา', hint: 'ดูความสว่างก่อนสี (ขาวดำ / หรี่ตา)', views: [['grey', 'ขาวดำ'], ['blur', 'หรี่ตา'], ['rgb', 'ภาพจริง']], keys: ['value', 'light', 'grey', 'merge', 'pillow', 'band', 'black'],
      ticks: [['volume', 'ดูเป็นก้อนมีปริมาตร ไม่แบน'], ['onelight', 'แสงมาทางเดียว (บนซ้าย)'], ['material', 'อ่านวัสดุออก (เกราะมันวาว ผิวด้าน)']] },
    { n: 5, name: 'เก็บงาน', hint: 'กลับข้าง + ขนาดจริงบนพื้นลาน แล้วพักสายตาก่อนดูอีกรอบ', views: [['flip', 'กลับข้าง'], ['arena', 'ขนาดจริงบนพื้นลาน'], ['rgb', 'ภาพจริง']], keys: ['orphan', 'speck'],
      ticks: [['hilite', 'ไฮไลต์อยู่ถูกที่'], ['detail', 'รายละเอียดไม่บังทรงใหญ่'], ['flipok', 'กลับข้างแล้วสัดส่วนยังดี'], ['rest', 'พักแล้วกลับมาดูอีกรอบ']] },
    { n: 6, name: 'ท่าขยับ', hint: 'เฉพาะชุดเฟรม: กดเล่นแล้วดู', views: [['rgb', 'ภาพจริง']], keys: ['flicker', 'feet', 'volume'], frames: true,
      ticks: [['arc', 'เคลื่อนเป็นโค้ง'], ['overlap', 'หู/หางหยุดช้ากว่าตัว'], ['ease', 'จังหวะช้า-เร็วตรงท่าหลัก'], ['ends', 'เฟรมแรก + เฟรมสุดท้าย = ภาพนิ่ง ★']] },
  ];
  const FIXES = { corner: 'ลบเม็ดมุม', speck: 'ลบเม็ดลอย', near: 'รวมสีคู่เหมือน', orphan: 'เปลี่ยนเป็นสีรอบข้าง', merge: 'เลื่อนเฉดวัสดุ', flicker: 'คืนสีเฟรมก่อน' };
  const hexRgb = (x) => [parseInt(x.slice(1, 3), 16), parseInt(x.slice(3, 5), 16), parseInt(x.slice(5, 7), 16)];
  // one picture (or the frame being edited) → issues tagged with their step. opt: { star: ['#hex', …] colours of the ★ still, frames: [{d, W, H}] with edits, fi }
  function stepCheck(d, W, H, opt = {}) {
    const A = analyse(d, W, H);
    if (!A.pixel) return { pixel: false, issues: A.issues };
    const iss = A.issues.map((i) => ({ ...i }));
    const add = (lvl, key, text, pts, val) => iss.push({ lvl, key, text, pts: pts || [], val });
    const M = A.k === 1 ? metrics(d, W, H) : null;
    if (M) {
      const r1 = (v) => String(Math.round(v * 10) / 10);
      add(M.thin1.v > T.thin1 ? 'warn' : 'ok', 'thin1', M.thin1.pts.length ? `ส่วนยื่นบาง 1 เม็ด ${M.thin1.pts.length} เม็ด${M.thin1.v > T.thin1 ? ' เยอะ ตอนย่อจะหายหรือกระพริบ ทำให้หนา 2 เม็ด' : ' (น้อย รับได้)'}` : 'ไม่มีส่วนยื่นบาง 1 เม็ด', M.thin1.pts, M.thin1.pts.length ? r1(M.thin1.v) + '/100' : '');
      add('info', 'legs', M.legs.v ? `ส่วนล่าง ${Math.round(M.legs.v * 100)}% ของแถวเห็นช่องระหว่างขา (ข้อมูล ไม่ตัดสิน: งานต้นแบบก็มีแบบติดกัน)` : 'ส่วนล่างไม่เห็นช่องระหว่างขาเลย (ข้อมูล ไม่ตัดสิน: ตัวไม่มีขา/หันหน้าก็เป็นแบบนี้)', M.legs.pts, Math.round(M.legs.v * 100) + '%');
      add(M.jaggy.v > T.jaggy ? 'warn' : 'ok', 'jaggy', M.jaggy.n ? `เส้นขอบสะดุด ${M.jaggy.n} จุด (ขั้นบันไดยาว-สั้น-ยาว)${M.jaggy.v > T.jaggy ? ' เส้นโค้งดูไม่เนียน' : ' (น้อย รับได้)'}` : 'เส้นขอบไม่สะดุด', M.jaggy.pts, M.jaggy.n ? r1(M.jaggy.v) + '/100' : '');
      if (M.merge.v != null) add(M.merge.v < T.merge ? 'warn' : 'ok', 'merge', M.merge.v < T.merge ? `วัสดุกลืนกันในขาวดำ: ${M.merge.a.mid.hex} ≈ ${M.merge.b.mid.hex} (สว่างต่างกันแค่ ${Math.round(M.merge.v)})` : 'วัสดุแต่ละส่วนสว่างต่างกันพอ', M.merge.v < T.merge ? M.merge.pts : [], 'ΔL ' + Math.round(M.merge.v));
      if (M.pillow.v != null) add(M.pillow.v > T.pillow ? 'warn' : 'ok', 'pillow', M.pillow.v > T.pillow ? 'เงาหมอน: ขอบด้านในมืดทุกด้านเท่าๆ กัน ดูแบนเหมือนหมอน ให้ด้านที่โดนแสงสว่าง' : 'ไม่มีเงาหมอน', M.pillow.v > T.pillow ? M.pillow.pts : [], r1(M.pillow.v * 100));
      add(M.band.v > T.band ? 'warn' : 'ok', 'band', M.band.v > T.band ? 'เงาเป็นแถบขนานเส้นขอบ (ดูเป็นวงซ้อน) ให้เงาหนาบางตามรูปทรง' : 'ไม่มีเงาเป็นแถบขนาน', M.band.pts, Math.round(M.band.v) + '%');
      add(M.black.v > T.black ? 'warn' : 'ok', 'black', M.black.v > T.black ? `สีดำในตัวเยอะ ${Math.round(M.black.v)}% ภาพดูมืดและเลอะ ใช้เฉดเข้มของวัสดุแทนดำ` : `สีดำในตัว ${Math.round(M.black.v)}%`, M.black.v > T.black ? M.black.pts : [], Math.round(M.black.v) + '%');
    }
    // colours vs the ★ still (art-style V2.7 · owner A2: at most ★ count + 4)
    if (opt.star && opt.star.length && A.k === 1) {
      const allow = opt.star.map((x) => lab(...hexRgb(x))), newK = new Set(), pts = [];
      for (const p of A.palette) if (!allow.some((a) => dE(a, lab(...p.c)) < 4)) newK.add(p.hex);
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const i = (y * W + x) * 4; if (d[i + 3] === 255 && newK.has(hex([d[i], d[i + 1], d[i + 2]]))) pts.push([x, y]); }
      add(newK.size ? 'warn' : 'ok', 'newcol', newK.size ? `มี ${newK.size} สีที่ภาพนิ่ง ★ ไม่มี (${[...newK].slice(0, 4).join(', ')}${newK.size > 4 ? ' …' : ''})` : 'ทุกสีมาจากภาพนิ่ง ★', pts);
      const ci = iss.find((i) => i.key === 'count');
      if (ci && ci.lvl === 'ok' && A.palette.length > opt.star.length + T.starExtra) { ci.lvl = 'warn'; ci.text = `ใช้ ${A.palette.length} สี มากกว่าภาพนิ่ง ★ (${opt.star.length} สี) เกิน ${T.starExtra}`; }
    }
    for (const i of iss) i.step = (STEPS.find((s) => s.keys.includes(i.key)) || { n: 0 }).n;
    // frames (step 6): the whole sheet with the edits; marks = the frame being edited
    if (opt.frames && opt.frames.length > 1) {
      const F = analyseFrames(opt.frames, null);
      for (const i of F.issues) if (STEPS[5].keys.includes(i.key)) iss.push({ ...i, step: 6, pts: (i.frames && i.frames[opt.fi]) || [] });
    }
    const sp = iss.find((i) => i.key === 'speck'); if (sp) iss.push({ ...sp, step: 5 }); // listed under outline and finish
    for (const i of iss) if (FIXES[i.key] && i.pts.length) i.fix = FIXES[i.key];
    return { pixel: true, W: A.W, H: A.H, k: A.k, palette: A.palette, outline: A.outline, issues: iss.filter((i) => i.step) };
  }
  // fix helpers (owner K1 + L1 L4 L6 L7): propose pixel changes only, never apply → { text, moves: [{x, y, to: [r, g, b, a]}], whole }
  // ★ colours only: a proposal never brings in a colour that is not in the ★ still (or the picture itself when no ★ is known); removal = see-through
  function propose(key, d, W, H, opt = {}) {
    const A = analyse(d, W, H); if (!A.pixel || A.k !== 1) return null;
    const at = (x, y) => { const i = (y * W + x) * 4; return [d[i], d[i + 1], d[i + 2], d[i + 3]]; };
    const iss = (k) => A.issues.find((i) => i.key === k);
    const starLab = opt.star && opt.star.length ? opt.star.map((x) => ({ hex: x, c: hexRgb(x), lab: lab(...hexRgb(x)) })) : null;
    const inStar = (c) => !starLab || starLab.some((s) => dE(s.lab, lab(c[0], c[1], c[2])) < 4);
    if (key === 'corner' || key === 'speck') { const i = iss(key); return { text: key === 'corner' ? 'ลบเม็ดมุมตัว L (เส้นยังต่อกัน)' : 'ลบเม็ดที่ลอยหลุดจากตัว', moves: (i ? i.pts : []).map(([x, y]) => ({ x, y, to: [0, 0, 0, 0] })) }; }
    if (key === 'orphan') {
      const i = iss('orphan'), moves = [];
      for (const [x, y] of i ? i.pts : []) {
        const n = new Map();
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { if (!dx && !dy) continue; const xx = x + dx, yy = y + dy; if (xx < 0 || yy < 0 || xx >= W || yy >= H) continue; const c = at(xx, yy); if (c[3] !== 255 || !inStar(c)) continue; const k = c.join(','); n.set(k, (n.get(k) || 0) + 1); }
        const top = [...n].sort((a, b) => b[1] - a[1])[0]; if (top) moves.push({ x, y, to: top[0].split(',').map(Number) });
      }
      return { text: 'เม็ดเดี่ยวเปลี่ยนเป็นสีที่รอบข้างใช้มากสุด (ตา/ประกายที่ตั้งใจ กดข้าม)', moves };
    }
    if (key === 'near') {
      const pal = A.palette.map((p) => ({ ...p, lab: lab(...p.c) })), map = new Map(), pairs = [];
      for (let i = 0; i < pal.length; i++) for (let j = i + 1; j < pal.length; j++) { const e = dE(pal[i].lab, pal[j].lab); if (e < 7) pairs.push([e, pal[i], pal[j]]); }
      pairs.sort((a, b) => a[0] - b[0]);
      for (const [, a, b] of pairs) {
        if (map.has(a.hex) || map.has(b.hex)) continue;
        const sa = inStar(a.c), sb = inStar(b.c);
        const [keep, drop] = sa !== sb ? (sa ? [a, b] : [b, a]) : a.n >= b.n ? [a, b] : [b, a];
        map.set(drop.hex, keep.c);
      }
      const moves = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const c = at(x, y); if (c[3] !== 255) continue; const to = map.get(hex(c)); if (to) moves.push({ x, y, to: [...to, 255] }); }
      return { text: `รวมสีที่ตาแยกไม่ออก ${map.size} คู่ เป็นสีที่ใช้มากกว่า (หรือสีของ ★)`, moves };
    }
    if (key === 'merge') {
      if (!starLab) return { text: 'ไม่มีภาพนิ่ง ★ ของร่างนี้ เลยเสนอเฉดไม่ได้', moves: [] };
      const M = metrics(d, W, H); if (!M || M.merge.v == null || M.merge.v >= T.mergeFix) return { text: 'วัสดุสว่างต่างกันพอแล้ว', moves: [] };
      // shift the smaller material when the ★ has a ramp for it, else the other one
      const sCols = starLab.map((s) => ({ k: (s.c[0] << 16) | (s.c[1] << 8) | s.c[2], c: s.c, n: 1, hex: s.hex, lab: s.lab, hsv: hsv(...s.c) }));
      const sFam = families(sCols, 0);
      const rampOf = (mat) => { // the ★ ramp of a material = the ★ colour family closest to most of its colours (dark → light)
        const score = (f) => mat.cols.filter((p) => f.cols.some((q) => dE(q.lab, p.lab) < 10)).length;
        const f = sFam.slice().sort((a, b) => score(b) - score(a))[0];
        return f && f.cols.length >= 2 && score(f) ? f : null;
      };
      const small = M.merge.a.n <= M.merge.b.n ? M.merge.a : M.merge.b, big = small === M.merge.a ? M.merge.b : M.merge.a;
      const sm = rampOf(small) ? small : big, other = sm === small ? big : small, ramp = rampOf(sm);
      if (!ramp) return { text: 'ภาพนิ่ง ★ ไม่มีเฉดของวัสดุนี้พอ', moves: [] };
      const R = ramp.cols;
      const nearI = (p) => { let bi = 0, be = 1e9; R.forEach((q, i) => { const e = dE(q.lab, p.lab); if (e < be) { be = e; bi = i; } }); return bi; };
      let best = null;
      for (const dir of [1, -1]) for (let k = 1; k <= 3; k++) {
        const remap = new Map(sm.cols.map((p) => [p.hex, R[Math.max(0, Math.min(R.length - 1, nearI(p) + dir * k))]]));
        const byL = sm.cols.map((p) => ({ n: p.n, L: remap.get(p.hex).lab[0] })).sort((a, b) => a.L - b.L);
        let acc = 0, mid = byL[0].L; for (const p of byL) { acc += p.n; if (acc >= sm.n / 2) { mid = p.L; break; } }
        const dL = Math.abs(mid - other.midL), ok = dL >= T.mergeFix;
        if (!best || (ok && (!best.ok || k < best.k)) || (!ok && !best.ok && dL > best.dL)) best = { dir, k, dL, ok, remap };
      }
      const moves = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const c = at(x, y); if (c[3] !== 255) continue; const t = best.remap.get(hex(c)); if (t && t.hex !== hex(c)) moves.push({ x, y, to: [...t.c, 255] }); }
      return { whole: true, text: `เลื่อนวัสดุ ${sm.mid.hex} ${best.dir > 0 ? 'สว่างขึ้น' : 'เข้มลง'} ${best.k} ขั้นในเฉดของ ★ → สว่างต่างกัน ${Math.round(best.dL)}${best.ok ? '' : ` (ยังไม่ถึง ${T.mergeFix}: เฉดใน ★ ไม่พอ)`}`, moves };
    }
    if (key === 'flicker') {
      const fr = opt.frames, fi = opt.fi; if (!fr || fr.length < 3) return { text: 'ใช้กับชุดเฟรมเท่านั้น', moves: [] };
      const F = analyseFrames(fr, null), i = F.issues.find((x) => x.key === 'flicker'), pts = (i && i.frames && i.frames[fi]) || [];
      const prev = fr[(fi - 1 + fr.length) % fr.length].d;
      return { text: 'เม็ดกระพริบในเฟรมนี้กลับเป็นสีเดียวกับเฟรมก่อน', moves: pts.map(([x, y]) => { const j = (y * W + x) * 4; return { x, y, to: [prev[j], prev[j + 1], prev[j + 2], prev[j + 3]] }; }) };
    }
    return null;
  }
  // look-at views for the stage (pure: RGBA in → RGBA out) · flat = every colour family drawn in its middle colour · ol = outline on grey
  function view(mode, d, W, H) {
    const o = new Uint8ClampedArray(d);
    if (mode === 'sil') { for (let i = 0; i < o.length; i += 4) if (o[i + 3]) { o[i] = o[i + 1] = o[i + 2] = 16; o[i + 3] = 255; } }
    else if (mode === 'grey' || mode === 'blur') { for (let i = 0; i < o.length; i += 4) { const v = Math.round(lum(o[i], o[i + 1], o[i + 2]) * 255); o[i] = o[i + 1] = o[i + 2] = v; } }
    else if (mode === 'ol' || mode === 'flat') {
      const G = geo(d, W, H);
      if (mode === 'ol') { for (let i = 0; i < G.N; i++) if (G.sol[i] && G.K[i] !== G.olK) o[i * 4] = o[i * 4 + 1] = o[i * 4 + 2] = 150; }
      else {
        const map = new Map(); for (const f of families([...G.col.values()], G.olK)) for (const k of f.keys) map.set(k, f.mid.c);
        for (let i = 0; i < G.N; i++) { const c = G.sol[i] && map.get(G.K[i]); if (c) { o[i * 4] = c[0]; o[i * 4 + 1] = c[1]; o[i * 4 + 2] = c[2]; } }
      }
    }
    return o;
  }
  return { analyse, analyseFrames, lum, hex, metrics, families, stepCheck, propose, view, STEPS, FIXES, T };
})();
if (typeof module !== 'undefined') module.exports = PXC;
