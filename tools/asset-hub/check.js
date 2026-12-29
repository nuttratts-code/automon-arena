'use strict';
// set 296 (owner A1+A3, B1 C1 D1 E1): pixel-art checker for the hub — pure functions, no DOM writes.
// Input = RGBA pixels at native pixel size. Output = issues {lvl ok|warn|bad, key, text, pts [[x,y]...], frames?}.
// Thresholds are first guesses (ค่าเสนอ) tuned on the 48×48 PixelLab stills of set 258–283.
const PXC = (() => {
  const MAX = 256; // bigger pictures are not pixel sprites (painted / video stills) unless they are a clean ×N blow-up
  const T = { volume: 0.12 }; // frames: body size change vs frame 1 (set 310; the other set 310 step-check thresholds left with that panel in set 312)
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
  // ---------- set 312: "ทำตามขั้น" — Derek Yu basics order (claude/archive/plan-hub-derek-steps.md · prototype claude/preview-set312/steps.py) ----------
  // Pure functions on RGBA at native size. Every helper only PROPOSES: moves = [{x, y, to: [r, g, b, a]}] (to[3] = 0 = remove),
  // points = [{x, y, set: moves}] for point-by-point accept. Colours = the ★ still's own colours + one extra selout shade.
  const BL = 16 / 255; // darker than this = line black (the ramps leave it out)
  const N4 = [[1, 0], [-1, 0], [0, 1], [0, -1]], RING = [[-1, -1], [0, -1], [1, -1], [1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0]];
  const ckey = (c) => (c[0] << 16) | (c[1] << 8) | c[2];
  const pxAt = (d, W, x, y) => { const i = (y * W + x) * 4; return [d[i], d[i + 1], d[i + 2], d[i + 3]]; };
  const isLine = (c) => c[3] > 0 && lum(c[0], c[1], c[2]) < BL;
  const same = (a, b) => a[0] === b[0] && a[1] === b[1] && a[2] === b[2] && a[3] === b[3];
  // colour ramps of the ★ still: hue families (like `families`), each sorted dark → light; mid = suggested flat colour (steps.py)
  function ramps(d, W, H) {
    const cnt = new Map();
    for (let i = 0; i < W * H; i++) { const j = i * 4; if (!d[j + 3]) continue; const c = [d[j], d[j + 1], d[j + 2]]; if (lum(...c) < BL) continue; const k = ckey(c); cnt.set(k, (cnt.get(k) || 0) + 1); }
    const cols = [...cnt].map(([k, n]) => { const c = [k >> 16, (k >> 8) & 255, k & 255]; return { k, c, n, hex: hex(c), L: lum(...c), lab: lab(...c), hsv: hsv(...c) }; });
    return families(cols, -1).sort((a, b) => b.n - a.n).map((f) => {
      const tones = f.cols.map((p) => p.c), mid = tones.length > 2 ? tones.length >> 1 : tones.length - 1;
      return { tones, keys: new Set(tones.map(ckey)), n: f.n, mid, extra: tones[0].map((v) => Math.round(v * 0.55)) }; // extra = the one darker shade for selout (Derek)
    });
  }
  // which ramp a colour belongs to: exact member first, else the nearest tone (ΔE) — owner's own colours still find their family; -1 = line / see-through
  function rampOf(R, c) {
    if (!c || !c[3] || isLine(c)) return -1;
    const k = ckey(c); for (let i = 0; i < R.length; i++) if (R[i].keys.has(k)) return i;
    let best = -1, bd = 1e9; const lc = lab(c[0], c[1], c[2]);
    R.forEach((r, i) => { for (const t of r.tones) { const e = dE(lc, lab(...t)); if (e < bd) { bd = e; best = i; } } });
    return best;
  }
  function toneIdx(r, c) { // index of c in the ramp, or the tone with the closest lightness
    const k = ckey(c), j = r.tones.findIndex((t) => ckey(t) === k); if (j >= 0) return j;
    const L = lum(c[0], c[1], c[2]); let b = 0; r.tones.forEach((t, i) => { if (Math.abs(lum(...t) - L) < Math.abs(lum(...r.tones[b]) - L)) b = i; }); return b;
  }
  const diffMoves = (d, o, W, H) => { const ms = []; for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const a = pxAt(d, W, x, y), b = pxAt(o, W, x, y); if (!same(a, b) && (a[3] || b[3])) ms.push({ x, y, to: b }); } return ms; };

  // step 1: line art from the ★ still = silhouette edge (solid px with an empty 4-neighbour) + black inner lines thinned to 1 px (Zhang-Suen).
  // set 313 G1 (claude/archive/plan-set313.md · prototype claude/preview-set313/lines.py): + borders between two colours whose contrast is at least
  // `thr` (line on the darker side), floating colour-border bits shorter than `minlen` that do not touch the outline dropped (the ★ black px stay, set 348 A1). thr = Infinity = black lines only.
  function thinG(g, W, H) { // Zhang-Suen on a 0/1 grid, in place
    const G = (x, y) => (x >= 0 && y >= 0 && x < W && y < H ? g[y * W + x] : 0);
    for (let ch = true; ch;) {
      ch = false;
      for (const it of [0, 1]) {
        const rm = [];
        for (let y = 1; y < H - 1; y++) for (let x = 1; x < W - 1; x++) {
          if (!g[y * W + x]) continue;
          const p = [G(x, y - 1), G(x + 1, y - 1), G(x + 1, y), G(x + 1, y + 1), G(x, y + 1), G(x - 1, y + 1), G(x - 1, y), G(x - 1, y - 1)];
          const b = p.reduce((a, v) => a + v, 0); if (b < 2 || b > 6) continue;
          let a = 0; for (let i = 0; i < 8; i++) if (!p[i] && p[(i + 1) % 8]) a++;
          if (a !== 1) continue;
          if (it === 0 && ((p[0] && p[2] && p[4]) || (p[2] && p[4] && p[6]))) continue;
          if (it === 1 && ((p[0] && p[2] && p[6]) || (p[0] && p[4] && p[6]))) continue;
          rm.push(y * W + x);
        }
        for (const i of rm) g[i] = 0;
        ch = ch || rm.length > 0;
      }
    }
    return g;
  }
  const lum6 = (c) => 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]; // lines.py lightness (0..255)
  function pairContrast(a, b) { // |Δ lightness| + 2 × hue gap weighted by the paler saturation (lines.py)
    const A = hsv(a[0], a[1], a[2]), B = hsv(b[0], b[1], b[2]), dh = Math.min(Math.abs(A[0] - B[0]), 360 - Math.abs(A[0] - B[0])) / 360;
    return Math.abs(lum6(a) - lum6(b)) / 255 + 2 * dh * Math.max(Math.min(A[1], B[1]), 0.15);
  }
  function pairsOf(star, W, H, fn) { // every right / down neighbour pair of two different non-line colours
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) for (const [dx, dy] of [[1, 0], [0, 1]]) {
      const x2 = x + dx, y2 = y + dy; if (x2 >= W || y2 >= H) continue;
      const a = pxAt(star, W, x, y), b = pxAt(star, W, x2, y2);
      if (!a[3] || !b[3] || isLine(a) || isLine(b) || ckey(a) === ckey(b)) continue;
      fn(a, b, x, y, x2, y2);
    }
  }
  function lines(star, W, H, thr = Infinity, minlen = 0) {
    const S = (x, y) => x >= 0 && y >= 0 && x < W && y < H && star[(y * W + x) * 4 + 3] > 0;
    const g = new Uint8Array(W * H), edge = new Uint8Array(W * H), blk = new Uint8Array(W * H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (isLine(pxAt(star, W, x, y))) g[y * W + x] = blk[y * W + x] = 1;
      if (S(x, y) && N4.some(([dx, dy]) => !S(x + dx, y + dy))) edge[y * W + x] = 1;
    }
    if (thr < Infinity) pairsOf(star, W, H, (a, b, x, y, x2, y2) => { if (pairContrast(a, b) >= thr) g[lum6(a) <= lum6(b) ? y * W + x : y2 * W + x2] = 1; });
    thinG(g, W, H);
    const L = new Uint8Array(W * H); for (let i = 0; i < W * H; i++) L[i] = g[i] | edge[i];
    if (minlen > 0) { // drop small floating bits (8-connected) that do not touch the outline
      const seen = new Uint8Array(W * H);
      for (let s0 = 0; s0 < W * H; s0++) {
        if (!L[s0] || seen[s0]) continue;
        const comp = [], st = [s0]; let touch = false; seen[s0] = 1;
        while (st.length) {
          const i = st.pop(), cx = i % W, cy = (i / W) | 0; comp.push(i); if (edge[i]) touch = true;
          for (const [dx, dy] of RING) { const nx = cx + dx, ny = cy + dy, j = ny * W + nx; if (nx >= 0 && ny >= 0 && nx < W && ny < H && L[j] && !seen[j]) { seen[j] = 1; st.push(j); } }
        }
        if (!touch && comp.length < minlen) for (const i of comp) if (!blk[i]) L[i] = 0; // set 348 A1 (F5): the ★'s own black px (eye dots, nostrils) stay; only colour-border bits go
      }
    }
    const o = new Uint8ClampedArray(W * H * 4);
    for (let i = 0; i < W * H; i++) if (L[i]) o[i * 4 + 3] = 255; // black = 0,0,0
    return o;
  }
  // slider stops น้อย → มาก for step 1 (set 313 G1): contrast quantiles of the still's own colour pairs; stops that draw the same lines are merged.
  // Retuned on SF-3 f3: the lowest stop already adds the main inner borders, the top stop stays below the shade-tone noise.
  const LINE_STOPS = [[0.5, 4], [0.42, 4], [0.34, 3], [0.26, 3], [0.2, 3]]; // [quantile, minlen] (ค่าเสนอ)
  function lineStops(star, W, H) {
    const seen = new Set(), cs = [];
    pairsOf(star, W, H, (a, b) => { const k = Math.min(ckey(a), ckey(b)) + ':' + Math.max(ckey(a), ckey(b)); if (!seen.has(k)) { seen.add(k); cs.push(pairContrast(a, b)); } });
    cs.sort((p, q) => p - q);
    const out = [], sig = new Set();
    for (const [qf, minlen] of LINE_STOPS) {
      const thr = cs.length ? cs[Math.min(cs.length - 1, Math.floor(qf * cs.length))] : Infinity, o = lines(star, W, H, thr, minlen);
      let n = 0, hsh = 0; for (let i = 3; i < o.length; i += 4) if (o[i]) { n++; hsh = (hsh * 31 + i) | 0; }
      if (sig.has(hsh)) continue; sig.add(hsh); out.push({ thr, minlen, n, d: o });
    }
    return out;
  }
  // line mask of a picture: solid near-black pixels
  function lineMask(d, W, H) { const m = new Uint8Array(W * H); for (let i = 0; i < W * H; i++) if (isLine([d[i * 4], d[i * 4 + 1], d[i * 4 + 2], d[i * 4 + 3]])) m[i] = 1; return m; }
  // step 2a (auto, one undo step): floating specks + L-corner doubles (pixel-perfect). A corner pixel goes only when its other neighbours stay joined.
  function clean(d, W, H) {
    const L = lineMask(d, W, H), on = (x, y) => x >= 0 && y >= 0 && x < W && y < H && L[y * W + x] === 1;
    const ms = []; let speck = 0, corner = 0;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (on(x, y) && !RING.some(([dx, dy]) => on(x + dx, y + dy))) { L[y * W + x] = 0; ms.push({ x, y, to: [0, 0, 0, 0] }); speck++; }
    const joined = (x, y) => { // the 8 neighbours left after removal form one group
      const pr = RING.filter(([dx, dy]) => on(x + dx, y + dy)); if (pr.length < 2) return true;
      const seen = new Set([0]), q = [0];
      while (q.length) { const a = pr[q.pop()]; pr.forEach((b, j) => { if (!seen.has(j) && Math.abs(a[0] - b[0]) <= 1 && Math.abs(a[1] - b[1]) <= 1) { seen.add(j); q.push(j); } }); }
      return seen.size === pr.length;
    };
    for (let ch = true; ch;) {
      ch = false;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
        if (!on(x, y)) continue;
        const nb = N4.filter(([dx, dy]) => on(x + dx, y + dy)); if (nb.length !== 2) continue;
        const [[ax, ay], [bx, by]] = nb; if (ax === -bx && ay === -by) continue; // straight
        if (on(x + ax + bx, y + ay + by) || !joined(x, y)) continue;
        L[y * W + x] = 0; ms.push({ x, y, to: [0, 0, 0, 0] }); corner++; ch = true;
      }
    }
    return { moves: ms, speck, corner };
  }
  // 1-px line chains between ends / junctions (8-connected); closed loops too
  function chains(L, W, H) {
    const on = (x, y) => x >= 0 && y >= 0 && x < W && y < H && L[y * W + x] === 1;
    const nbs = (x, y) => RING.map(([dx, dy]) => [x + dx, y + dy]).filter(([a, b]) => on(a, b));
    const deg = (x, y) => nbs(x, y).length, used = new Set(), seen = new Uint8Array(W * H), out = [];
    const ek = (a, b) => { const i = a[1] * W + a[0], j = b[1] * W + b[0]; return i < j ? i + ':' + j : j + ':' + i; };
    const walk = (a, b) => {
      const ch = [a]; let prev = a, cur = b; used.add(ek(a, b));
      for (;;) {
        ch.push(cur); seen[cur[1] * W + cur[0]] = 1;
        if (deg(...cur) !== 2) break;
        const nx = nbs(...cur).find((p) => !(p[0] === prev[0] && p[1] === prev[1]));
        if (!nx || used.has(ek(cur, nx))) break;
        used.add(ek(cur, nx)); prev = cur; cur = nx;
        if (cur[0] === ch[0][0] && cur[1] === ch[0][1]) break; // loop closed
      }
      return ch;
    };
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (on(x, y) && deg(x, y) !== 2) { seen[y * W + x] = 1; for (const n of nbs(x, y)) if (!used.has(ek([x, y], n))) out.push(walk([x, y], n)); }
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (on(x, y) && !seen[y * W + x]) { seen[y * W + x] = 1; const n = nbs(x, y)[0]; if (n) out.push(walk([x, y], n)); }
    return out.filter((c) => c.length >= 4);
  }
  // runs inside one straight-ish part: a part uses one axis step + its diagonal (e.g. → and ↗); runs = pixels joined by the axis step
  const isAx = (s) => s[0] === 0 || s[1] === 0, eq = (a, b) => a && b && a[0] === b[0] && a[1] === b[1];
  const fitsAD = (a, dg) => (a[0] !== 0 ? dg[0] === a[0] : dg[1] === a[1]);
  function parts(ch) {
    const st = ch.slice(1).map((p, k) => [p[0] - ch[k][0], p[1] - ch[k][1]]), out = [];
    let cur = { s: 0, a: null, d: null };
    st.forEach((s, k) => {
      const ok = isAx(s) ? (cur.a ? eq(cur.a, s) : !cur.d || fitsAD(s, cur.d)) : (cur.d ? eq(cur.d, s) : !cur.a || fitsAD(cur.a, s));
      if (!ok) { out.push({ ...cur, e: k }); cur = { s: k, a: null, d: null }; }
      if (isAx(s)) cur.a = s; else cur.d = s;
    });
    out.push({ ...cur, e: st.length });
    return { st, parts: out };
  }
  // run pattern rules (plan step 2): steady = repeat (2-2-2, 1-2-1-2) or grow/shrink (1-1-2-3-4); a lone longer/shorter run = break (2-2-3-2, 3-1-3).
  // ends = the first / last run of a part may be cut short, so they only count when they are longer
  function jagAt(w, j) {
    const n = w.length; if (j < 1 || j > n - 2) return false;
    const lt = (k) => w[j] < w[k], gt = (k) => w[j] > w[k] && k > 0 && k < n - 1;
    if (!((gt(j - 1) && gt(j + 1)) || (lt(j - 1) && lt(j + 1)))) return false;
    const alt = w[j - 1] === w[j + 1] && Math.abs(w[j] - w[j - 1]) === 1 && (j < 2 || w[j - 2] === w[j]) && (j + 2 >= n || w[j + 2] === w[j]);
    return !alt;
  }
  // step 2b: jaggies — marks + a proposed fix per point (never applied by itself; some are intended: brows, horns)
  function jaggies(d, W, H) {
    const L = lineMask(d, W, H), on = (x, y) => x >= 0 && y >= 0 && x < W && y < H && L[y * W + x] === 1, pts = [], took = new Set();
    const colAt = (p) => pxAt(d, W, p[0], p[1]);
    for (const ch of chains(L, W, H)) {
      const { st, parts: ps } = parts(ch);
      // (a) a 1-px nub on a straight line: → ↗ ↘ → (or ↓ ↘ ↙ ↓) — move the nub back into the line
      for (let k = 2; k < ch.length - 2; k++) {
        const a = st[k - 1], b = st[k]; if (isAx(a) || isAx(b)) continue;
        const hz = a[0] === b[0] && a[1] === -b[1], vt = a[1] === b[1] && a[0] === -b[0]; if (!hz && !vt) continue;
        const ax = hz ? [a[0], 0] : [0, a[1]]; if (!eq(st[k - 2], ax) || !eq(st[k + 1], ax)) continue;
        const m = [(ch[k - 1][0] + ch[k + 1][0]) / 2, (ch[k - 1][1] + ch[k + 1][1]) / 2], id = ch[k][0] + ',' + ch[k][1];
        if (on(...m) || took.has(id)) continue; took.add(id);
        pts.push({ x: ch[k][0], y: ch[k][1], kind: 'nub', set: [{ x: ch[k][0], y: ch[k][1], to: [0, 0, 0, 0] }, { x: m[0], y: m[1], to: colAt(ch[k]) }] });
      }
      // (b) run breaks inside one part
      for (const p of ps) {
        if (!p.a) continue;
        const runs = []; for (let k = p.s; k <= p.e; k++) { if (k === p.s || !eq(st[k - 1], p.a)) runs.push({ from: k, to: k }); else runs[runs.length - 1].to = k; }
        const w = runs.map((r) => r.to - r.from + 1);
        if (w.length < 3) continue;
        for (let j = 1; j < w.length - 1; j++) {
          if (!jagAt(w, j)) continue;
          const mid = ch[(runs[j].from + runs[j].to) >> 1], id = mid[0] + ',' + mid[1]; if (took.has(id)) continue; took.add(id);
          const cnt = (v) => { let c = 0; for (let k = Math.max(1, j - 2); k <= Math.min(v.length - 2, j + 2); k++) if (jagAt(v, k)) c++; return c; };
          const T = w[j - 1] + w[j] + w[j + 1], base = cnt(w); let best = null;
          for (let x = 1; x <= T - 2; x++) for (let y = 1; x + y <= T - 1; y++) {
            const z = T - x - y, v = w.slice(); v[j - 1] = x; v[j] = y; v[j + 1] = z;
            const c = cnt(v), ch2 = Math.abs(x - w[j - 1]) + Math.abs(y - w[j]) + Math.abs(z - w[j + 1]), sc = c * 100 + ch2;
            if (c < base && (!best || sc < best.sc)) best = { sc, nw: [x, y, z] };
          }
          let set = [];
          if (best) { // redraw the three runs from the same start; the end stays where it was (same pixel count, same diagonal steps)
            const old = ch.slice(runs[j - 1].from, runs[j + 1].to + 1), nw = [ch[runs[j - 1].from]];
            best.nw.forEach((n, r) => { for (let t = 0; t < n; t++) { if (r === 0 && t === 0) continue; const q = nw[nw.length - 1], s = t === 0 ? p.d : p.a; nw.push([q[0] + s[0], q[1] + s[1]]); } });
            const has = (arr, q) => arr.some((o) => o[0] === q[0] && o[1] === q[1]);
            const add = nw.filter((q) => !has(old, q)), rem = old.filter((q) => !has(nw, q));
            if (!add.some((q) => on(...q) || q[0] < 0 || q[1] < 0 || q[0] >= W || q[1] >= H)) set = [...rem.map((q) => ({ x: q[0], y: q[1], to: [0, 0, 0, 0] })), ...add.map((q) => ({ x: q[0], y: q[1], to: colAt(old[0]) }))];
          }
          pts.push({ x: mid[0], y: mid[1], kind: 'run', runs: w.slice(Math.max(0, j - 2), j + 3).join('-'), set });
        }
      }
    }
    return pts;
  }
  // step 4b: copy the ★ still's light and dark — each filled pixel takes the tone its ★ pixel has in the pixel's own ramp
  // (the lightest tone waits for highlights; black fill in the ★ = darkest tone; see-through in the ★ = unchanged)
  function copyShade(d, star, W, H, R) {
    const o = new Uint8ClampedArray(d);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const c = pxAt(d, W, x, y), k = rampOf(R, c), s = pxAt(star, W, x, y); if (k < 0 || !s[3]) continue;
      const r = R[k], top = Math.max(0, r.tones.length - 2), j = isLine(s) ? 0 : Math.min(toneIdx(r, s), top), t = r.tones[j];
      o.set([t[0], t[1], t[2], 255], (y * W + x) * 4);
    }
    return diffMoves(d, o, W, H);
  }
  // step 5: AA inside — a filled pixel with line on two sides forming a corner (and line in that corner) → one tone darker; never on the outer edge
  function aa(d, W, H, R) {
    const at = (x, y) => (x >= 0 && y >= 0 && x < W && y < H ? pxAt(d, W, x, y) : [0, 0, 0, 0]), pts = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const c = at(x, y), k = rampOf(R, c); if (k < 0) continue;
      if (N4.some(([dx, dy]) => !at(x + dx, y + dy)[3])) continue; // outer edge: the background is unknown
      const nb = N4.filter(([dx, dy]) => isLine(at(x + dx, y + dy))); if (nb.length !== 2) continue;
      const [[ax, ay], [bx, by]] = nb; if (ax === -bx && ay === -by) continue;
      if (!isLine(at(x + ax + bx, y + ay + by))) continue;
      const r = R[k], j = toneIdx(r, c); if (j <= 0) continue;
      const t = r.tones[j - 1]; pts.push({ x, y, set: [{ x, y, to: [t[0], t[1], t[2], 255] }] });
    }
    return pts;
  }
  // step 6: selout — inner lines → the extra shade of the part beside them; outer outline on the lit side → that part's darkest tone; back / bottom stays black.
  // light = top-front in what the screen shows (lx > 0 = from the right, the way the creature faces; the editor flips lx for a mirrored file)
  function selout(d, W, H, R, lx = 0.55, ly = -0.83) {
    const at = (x, y) => (x >= 0 && y >= 0 && x < W && y < H ? pxAt(d, W, x, y) : [0, 0, 0, 0]), ms = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!isLine(at(x, y))) continue;
      const votes = new Map(); for (const [dx, dy] of RING) { const k = rampOf(R, at(x + dx, y + dy)); if (k >= 0) votes.set(k, (votes.get(k) || 0) + 1); }
      if (!votes.size) continue;
      const k = [...votes].sort((a, b) => b[1] - a[1] || a[0] - b[0])[0][0], out = N4.filter(([dx, dy]) => !at(x + dx, y + dy)[3]);
      let t = null;
      if (!out.length) t = R[k].extra;
      else { const ox = out.reduce((a, [dx]) => a + dx, 0), oy = out.reduce((a, [, dy]) => a + dy, 0); if (ox * lx + oy * ly > 0.3) t = R[k].tones[0]; }
      if (t) ms.push({ x, y, to: [t[0], t[1], t[2], 255] });
    }
    return ms;
  }
  // after selout: put back the ★'s lightest pixels (eyes, nose, glints) where the picture has a pixel
  function highlights(d, star, W, H, R) {
    const ms = [];
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const s = pxAt(star, W, x, y), c = pxAt(d, W, x, y), k = rampOf(R, s); if (k < 0 || !c[3]) continue;
      const top = R[k].tones[R[k].tones.length - 1];
      if (R[k].tones.length > 1 && ckey(s) === ckey(top) && ckey(c) !== ckey(top)) ms.push({ x, y, to: [top[0], top[1], top[2], 255] });
    }
    return ms;
  }
  // step 4a: Derek's ball for one ramp — light from top-front, dark / mid / light + highlight, black outline, cast shadow on the ground
  function ball(r, rad = 7, lx = 0.55) {
    const W = rad * 2 + 5, H = rad * 2 + 6, cx = rad + 2, cy = rad + 1, o = new Uint8ClampedArray(W * H * 4);
    const n = r.tones.length, m = n >= 3 ? n - 1 : n, Lv = [lx * 0.75, -0.6, 0.6], ln = Math.hypot(...Lv), L = Lv.map((v) => v / ln);
    const inside = (x, y) => (x - cx) ** 2 + (y - cy) ** 2 <= rad * rad + rad * 0.6;
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { // cast shadow first (ellipse on the ground, away from the light)
      const ex = (x - cx + Math.sign(lx) * 1) / (rad + 0.5), ey = (y - (cy + rad + 1)) / 2.2;
      if (ex * ex + ey * ey <= 1 && !inside(x, y)) o.set([52, 54, 64, 255], (y * W + x) * 4);
    }
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (!inside(x, y)) continue;
      const i = (y * W + x) * 4;
      if ([[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => !inside(x + dx, y + dy))) { o.set([0, 0, 0, 255], i); continue; }
      const nx = (x - cx) / rad, ny = (y - cy) / rad, nz = Math.sqrt(Math.max(0, 1 - nx * nx - ny * ny)), li = nx * L[0] + ny * L[1] + nz * L[2];
      const j = n >= 3 && li > 0.93 ? n - 1 : Math.min(m - 1, Math.max(0, Math.floor(((li + 0.25) / 1.15) * m)));
      const t = r.tones[j]; o.set([t[0], t[1], t[2], 255], i);
    }
    return { d: o, W, H };
  }
  const ds = { ramps, rampOf, lines, lineStops, pairContrast, clean, jaggies, jagAt, copyShade, aa, selout, highlights, ball, diffMoves, isLine };
  return { analyse, analyseFrames, lum, hex, families, ds, T };
})();
if (typeof module !== 'undefined') module.exports = PXC;
