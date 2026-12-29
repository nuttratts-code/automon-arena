  // ---- s364e r5 (sample only): the real cut-out engine of set 364b inside the new layout (owner A3 B1 C1)
  // own canvas over the stage (the editor's canvas hides in cut mode) · HL-1 form 3 ★ + guessed parts embedded · state in localStorage 's364e-hl1'
  const CUT = (() => {
    const D = /*DATA*/null;
    const CW = D.w, CH = D.h, KEY = 's364e-hl1', PX = Uint32Array.from(D.px);
    const COLS = ['#7cc9a6', '#e2b34f', '#93b4ee', '#e0675e', '#c4587a', '#e0793c', '#b48ae6', '#d8c040', '#6fd0e0'];
    const N0 = 8;
    function waveOf(S, A, L) {
      const out = [];
      for (let f = 0; f < S.N; f++) {
        let v;
        if (f === 0) v = 0;
        else if (S.pp) { const t = Math.max(0, Math.min(1, (f - L) / Math.max(1, S.N - 1 - L))); v = A * (1 - Math.cos(Math.PI * t)) / 2; }
        else v = A * Math.sin(2 * Math.PI * (f - L) / S.N);
        out.push(Math.round(v) || 0);
      }
      return out;
    }
    function preset(S) { // C1: the HL-1 idle note — body + head up 1 px together, tail wags 8° one frame late, legs still
      S.parts.forEach((p) => { for (let f = 0; f < S.N; f++) S.table[p.id][f] = [0, 0, 0]; });
      const up = waveOf(S, -1, 0), wag = waveOf(S, 8, 1);
      for (let f = 0; f < S.N; f++) {
        if (S.table[1]) S.table[1][f][1] = up[f];
        if (S.table[2]) S.table[2][f][1] = up[f];
        if (S.table[3]) S.table[3][f] = [0, up[f], wag[f]];
      }
    }
    function fresh() {
      const ids = Object.keys(D.names).map(Number);
      const zOrder = [3, ...ids.filter((i) => i >= 4), 1, 2].filter((i) => ids.includes(i)); // back → front: tail, legs, body, head
      const S = { labels: D.labels.flat(), parts: zOrder.map((id) => ({ id, name: D.names[id], pivot: null })), N: N0, table: {}, ms: 150, pp: true, hold: 0, fill: true, mark: true, v: 1, sel: 1 };
      S.parts.forEach((p) => { S.table[p.id] = Array.from({ length: S.N }, () => [0, 0, 0]); });
      preset(S);
      return S;
    }
    function load() {
      try {
        const s = JSON.parse(localStorage.getItem(KEY) || 'null');
        if (!s || !Array.isArray(s.labels) || s.labels.length !== CW * CH || !Array.isArray(s.parts) || !s.table) return null;
        return s;
      } catch { return null; }
    }
    let S = load() || fresh();
    const save = () => { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch { /* storage off */ } };
    const part = (id) => S.parts.find((p) => p.id === id);
    const colOf = (id) => COLS[(id - 1) % COLS.length];

    // ---------- parts: pixels, pivots ----------
    let cache = {};
    function partImg(id) {
      const k = 'p' + id; if (cache[k]) return cache[k];
      const a = new Uint32Array(CW * CH);
      for (let i = 0; i < CW * CH; i++) if (S.labels[i] === id && PX[i]) a[i] = PX[i];
      return (cache[k] = a);
    }
    function autoPivot(id) { // pixels of this part that touch another part = the joint; body = bottom centre
      let sx = 0, sy = 0, n = 0, ax = 0, ay = 0, an = 0, maxY = 0;
      for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) {
        const i = y * CW + x; if (S.labels[i] !== id || !PX[i]) continue;
        ax += x; ay += y; an++; if (y > maxY) maxY = y;
        if (id === 1) continue;
        for (const [nx, ny] of [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]]) {
          if (nx < 0 || ny < 0 || nx >= CW || ny >= CH) continue;
          const j = ny * CW + nx;
          if (PX[j] && S.labels[j] !== id && S.labels[j] !== 0) { sx += x; sy += y; n++; break; }
        }
      }
      if (!an) return [CW / 2, CH / 2];
      if (id === 1) return [Math.round(ax / an), maxY];
      return n ? [Math.round(sx / n), Math.round(sy / n)] : [Math.round(ax / an), Math.round(ay / an)];
    }
    const pivotOf = (p) => p.pivot || autoPivot(p.id);

    // ---------- RotSprite (Scale2x ×3, rotate, sample centres) ----------
    function scale2x(src, w, hh) {
      const o = new Uint32Array(w * hh * 4), W2 = w * 2;
      const g = (x, y) => (x < 0 || y < 0 || x >= w || y >= hh ? 0 : src[y * w + x]);
      for (let y = 0; y < hh; y++) for (let x = 0; x < w; x++) {
        const P = g(x, y), A = g(x, y - 1), B = g(x + 1, y), C = g(x - 1, y), Dd = g(x, y + 1);
        o[(2 * y) * W2 + 2 * x] = C === A && C !== Dd && A !== B ? A : P;
        o[(2 * y) * W2 + 2 * x + 1] = A === B && A !== C && B !== Dd ? B : P;
        o[(2 * y + 1) * W2 + 2 * x] = Dd === C && Dd !== B && C !== A ? C : P;
        o[(2 * y + 1) * W2 + 2 * x + 1] = B === Dd && B !== A && Dd !== C ? Dd : P;
      }
      return o;
    }
    function rotated(id, deg) {
      const k = 'r' + id + '_' + deg; if (cache[k]) return cache[k];
      const src = partImg(id); if (!deg) return (cache[k] = src);
      const big = scale2x(scale2x(scale2x(src, CW, CH), CW * 2, CH * 2), CW * 4, CH * 4), BW = CW * 8, BH = CH * 8;
      const [px, py] = pivotOf(part(id));
      const cx = (px + 0.5) * 8, cy = (py + 0.5) * 8, t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t);
      const o = new Uint32Array(CW * CH);
      for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) {
        const X = (x + 0.5) * 8 - cx, Y = (y + 0.5) * 8 - cy;
        const u = Math.floor(c * X + s * Y + cx), v = Math.floor(-s * X + c * Y + cy);
        if (u >= 0 && v >= 0 && u < BW && v < BH) o[y * CW + x] = big[v * BW + u];
      }
      return (cache[k] = o);
    }

    // ---------- compose one frame (frame 1 = the ★ exactly) + automatic hole fill ----------
    function frame(f) {
      const img = new Uint32Array(CW * CH), own = new Int16Array(CW * CH), filled = [];
      if (f === 0) { img.set(PX); for (let i = 0; i < CW * CH; i++) own[i] = PX[i] ? S.labels[i] : 0; return { img, own, filled }; }
      for (const p of S.parts) {
        const [dx, dy, a] = (S.table[p.id] && S.table[p.id][f]) || [0, 0, 0];
        const src = rotated(p.id, a);
        for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) {
          const c = src[y * CW + x]; if (!c) continue;
          const X = x + dx, Y = y + dy; if (X < 0 || Y < 0 || X >= CW || Y >= CH) continue;
          img[Y * CW + X] = c; own[Y * CW + X] = p.id;
        }
      }
      if (!S.fill) return { img, own, filled };
      const op = (x, y) => x >= 0 && y >= 0 && x < CW && y < CH && img[y * CW + x] !== 0;
      const near = (x, y, ddx, ddy) => op(x + ddx, y + ddy) || op(x + 2 * ddx, y + 2 * ddy);
      let todo = [];
      for (let y = 0; y < CH; y++) for (let x = 0; x < CW; x++) {
        const i = y * CW + x; if (img[i] || !PX[i]) continue;
        if ((near(x, y, -1, 0) && near(x, y, 1, 0)) || (near(x, y, 0, -1) && near(x, y, 0, 1))) todo.push(i);
      }
      for (let pass = 0; pass < 4 && todo.length; pass++) {
        const put = [], left = [];
        for (const i of todo) {
          const x = i % CW, y = (i / CW) | 0, cnt = new Map();
          for (const [nx, ny] of [[x + 1, y], [x - 1, y], [x, y + 1], [x, y - 1]]) if (op(nx, ny)) { const c = img[ny * CW + nx]; cnt.set(c, (cnt.get(c) || 0) + 1); }
          if (cnt.size) { let best = 0, bc = 0; cnt.forEach((n, c) => { if (n > best) { best = n; bc = c; } }); put.push([i, bc]); } else left.push(i);
        }
        for (const [i, c] of put) { img[i] = c; own[i] = S.labels[i]; filled.push(i); }
        todo = left;
      }
      return { img, own, filled };
    }

    // ---------- canvas ----------
    const ccv = h('canvas', { class: 'pxed-cut-cv', 'aria-label': 'ภาพชิ้นส่วน: เครื่องมือ ระบายใส่ชิ้น = ลากบนภาพ · ตั้งจุดหมุน = คลิก' });
    stageEl.firstChild.append(ccv);
    const tmp = document.createElement('canvas'); tmp.width = CW; tmp.height = CH;
    function toID(img) {
      const id = new ImageData(CW, CH), d = id.data;
      for (let i = 0; i < CW * CH; i++) { const c = img[i]; if (!c) continue; const o = i * 4; d[o] = c >>> 24; d[o + 1] = (c >>> 16) & 255; d[o + 2] = (c >>> 8) & 255; d[o + 3] = c & 255; }
      return id;
    }
    let fcur = 0, frames = [], tool = 'look', brush = 1, painting = false, timer = null, seqPos = 0;
    function rebuild() { cache = {}; frames = []; for (let f = 0; f < S.N; f++) frames.push(frame(f)); }
    function draw() {
      if (!frames.length) rebuild();
      const zz = z, F = frames[fcur] || frames[0];
      ccv.width = CW * zz; ccv.height = CH * zz;
      const g = ccv.getContext('2d'); g.imageSmoothingEnabled = false;
      tmp.getContext('2d').putImageData(toID(F.img), 0, 0); g.drawImage(tmp, 0, 0, CW * zz, CH * zz);
      if (tool !== 'look') { // parts tinted while painting / setting a pivot; the chosen part stronger
        for (let i = 0; i < CW * CH; i++) if (F.own[i]) { g.globalAlpha = F.own[i] === S.sel ? 0.55 : 0.3; g.fillStyle = colOf(F.own[i]); g.fillRect((i % CW) * zz, ((i / CW) | 0) * zz, zz, zz); }
        g.globalAlpha = 1;
      }
      if (grid && zz >= 4) {
        g.strokeStyle = bgK === 'white' || bgK === 'green' ? 'rgba(0,0,0,0.18)' : 'rgba(255,255,255,0.14)'; g.lineWidth = 1; g.beginPath();
        for (let x = 1; x < CW; x++) { g.moveTo(x * zz + 0.5, 0); g.lineTo(x * zz + 0.5, CH * zz); }
        for (let y = 1; y < CH; y++) { g.moveTo(0, y * zz + 0.5); g.lineTo(CW * zz, y * zz + 0.5); }
        g.stroke();
      }
      if (S.mark && F.filled.length) { g.strokeStyle = '#ff5fd2'; g.lineWidth = 2; for (const i of F.filled) g.strokeRect((i % CW) * zz + 1, ((i / CW) | 0) * zz + 1, zz - 2, zz - 2); }
      if (tool === 'pivot') for (const p of S.parts) {
        const [px, py] = pivotOf(p), t = (S.table[p.id] && S.table[p.id][fcur]) || [0, 0, 0];
        const x = (px + t[0] + 0.5) * zz, y = (py + t[1] + 0.5) * zz, on = p.id === S.sel;
        g.lineWidth = on ? 3 : 2; g.strokeStyle = '#000'; g.beginPath(); g.arc(x, y, on ? 8 : 6, 0, 7); g.stroke();
        g.lineWidth = on ? 2 : 1; g.strokeStyle = on ? '#fff' : colOf(p.id); g.beginPath(); g.arc(x, y, on ? 8 : 6, 0, 7); g.moveTo(x - 12, y); g.lineTo(x + 12, y); g.moveTo(x, y - 12); g.lineTo(x, y + 12); g.stroke();
      }
      frLbl.textContent = 'เฟรม ' + (fcur + 1) + '/' + S.N + (fcur === 0 ? ' (★)' : '') + (F.filled.length ? ' · เติมรู ' + F.filled.length + ' จุด' : '');
      tabEl.querySelectorAll('th[data-f]').forEach((el) => el.classList.toggle('cur', +el.dataset.f === fcur));
      tabEl.querySelectorAll('td[data-f]').forEach((el) => el.classList.toggle('cur', +el.dataset.f === fcur));
    }

    // ---------- the placeholders of r1–r4b become live ----------
    const segBtns = cutTools.querySelectorAll('.seg')[0].children, brushBtns = cutTools.querySelectorAll('.seg')[1].children, hintEl = cutTools.querySelector('.small.dim');
    const TOOLS = [['look', 'กด ▶ เล่น หรือคลิกเลขเฟรมบนหัวตารางเพื่อดูทีละเฟรม'], ['paint', 'ระบาย = เลือกชิ้นทางขวาก่อน แล้วลากบนภาพ (ทำบนเฟรม 1)'], ['pivot', 'คลิกบนภาพ = จุดหมุนของชิ้นที่เลือก (เช่น หางหมุนรอบโคนหาง)']];
    function setTool(t) {
      tool = t; if (t !== 'look') { stop(); fcur = 0; }
      [...segBtns].forEach((b, k) => b.classList.toggle('on', TOOLS[k][0] === t));
      hintEl.textContent = TOOLS.find((x) => x[0] === t)[1];
      brushBtns[0].parentElement.style.visibility = t === 'paint' ? '' : 'hidden'; brushBtns[0].parentElement.previousElementSibling.style.visibility = t === 'paint' ? '' : 'hidden';
      draw();
    }
    [...segBtns].forEach((b, k) => { b.onclick = () => setTool(TOOLS[k][0]); });
    [...brushBtns].forEach((b, k) => { b.onclick = () => { brush = k + 1; [...brushBtns].forEach((x) => x.classList.toggle('on', x === b)); }; });

    // parts list (top = front): rows from the state, drag order (r4b grip) is written back on release
    function counts() { const n = {}; for (let i = 0; i < CW * CH; i++) if (PX[i]) n[S.labels[i]] = (n[S.labels[i]] || 0) + 1; return n; }
    function drawParts() {
      const n = counts();
      partsBox.replaceChildren(...[...S.parts].reverse().map((p) => h('div', { class: 'pxed-part' + (p.id === S.sel ? ' on' : ''), 'data-id': p.id, onclick: (e) => { if (e.target.closest('.pxed-grip')) return; pick(p.id); } },
        h('span', { class: 'pxed-grip', title: 'ลากขึ้นลงเพื่อสลับลำดับ (บนสุด = อยู่หน้าสุด)', 'aria-label': 'ลากเพื่อสลับลำดับ' }, '⋮⋮'), h('i', { style: `background:${colOf(p.id)}` }), h('span', {}, p.name),
        h('span', { class: 'small dim sp' }, (n[p.id] || 0) + ' px' + (p.pivot ? ' · หมุนตั้งเอง' : '')))));
    }
    partsBox.addEventListener('pointerdown', (e) => {
      if (!e.target.closest('.pxed-grip')) return;
      const up = () => { window.removeEventListener('pointerup', up); window.removeEventListener('pointercancel', up);
        const ids = [...partsBox.children].map((r) => +r.dataset.id).reverse(), old = S.parts.map((p) => p.id).join();
        if (ids.join() !== old) { S.parts = ids.map(part); changed(); } };
      window.addEventListener('pointerup', up); window.addEventListener('pointercancel', up);
    });
    function pick(id) { S.sel = id; save(); drawParts(); drawTable(); draw(); }
    cutSide.querySelector('.pxed-cuthead button').onclick = () => {
      const id = Math.max(...S.parts.map((p) => p.id)) + 1;
      S.parts.push({ id, name: 'ชิ้น ' + id, pivot: null }); S.table[id] = Array.from({ length: S.N }, () => [0, 0, 0]);
      S.sel = id; changed(); setTool('paint');
    };
    const opts = cutSide.querySelector('.pxed-cutopts'), [fillSw, markSw] = opts.querySelectorAll('.switch'), [dlB, resetB] = opts.querySelectorAll('.row button');
    function swSync() { for (const [b, k] of [[fillSw, 'fill'], [markSw, 'mark']]) { b.classList.toggle('is-on', !!S[k]); b.setAttribute('aria-checked', String(!!S[k])); } }
    fillSw.onclick = () => { S.fill = !S.fill; swSync(); changed(); };
    markSw.onclick = () => { S.mark = !S.mark; swSync(); save(); draw(); };
    dlB.onclick = () => {
      const rig = { w: CW, h: CH, star: 'art/hub/files/HL-1/still_f3_2026-12-15_a071b51c.png', labels: S.labels, parts: S.parts.map((p) => ({ id: p.id, name: p.name, pivot: pivotOf(p), set: !!p.pivot })),
        frames: S.N, table: S.table, ms: S.ms, pingpong: S.pp, hold: S.hold, fill: S.fill };
      const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([JSON.stringify(rig)], { type: 'application/json' })); a.download = 'rig-HL-1-f3.json'; a.click();
    };
    resetB.onclick = () => { if (!confirm('ล้างทุกอย่างกลับเป็นค่าที่ Claude เดา? (ชิ้น จุดหมุน ตาราง)')) return; stop(); S = fresh(); fcur = 0; save(); swSync(); changed(); };

    // player row
    const pRow = cutTime.firstChild, playB = pRow.querySelector('button.primary'), frLbl = pRow.querySelector('.small.dim'), vBtns = pRow.querySelector('.seg').children,
      ppIn = pRow.querySelector('input[type=checkbox]'), msLbl = [...pRow.querySelectorAll('.small.dim')].pop();
    const VK = [1, 0, 2]; // ขึ้น-ลง · ซ้าย-ขวา · หมุน °
    [...vBtns].forEach((b, k) => { b.onclick = () => { S.v = VK[k]; save(); drawTable(); }; });
    ppIn.onchange = () => { S.pp = ppIn.checked; save(); };
    function seq() { const a = [...Array(S.N).keys()]; return S.pp ? a.concat(a.slice(1, -1).reverse()) : a; }
    function tick() { const s = seq(); seqPos = (seqPos + 1) % s.length; fcur = s[seqPos]; draw(); timer = setTimeout(tick, S.ms + (fcur === 0 ? S.hold : 0)); }
    function stop() { if (timer) { clearTimeout(timer); timer = null; } playB.textContent = '▶ เล่น'; }
    playB.onclick = () => { if (timer) return stop(); if (tool !== 'look') setTool('look'); seqPos = Math.max(0, seq().indexOf(fcur)); playB.textContent = '⏸ หยุด'; timer = setTimeout(tick, S.ms + (fcur === 0 ? S.hold : 0)); };
    dlg.addEventListener('close', stop, { once: true });

    // table: rows in the parts-list order (top = front), one value type at a time, frame 1 locked
    const tabEl = cutFold.querySelector('table.pxed-cuttab');
    function drawTable() {
      [...vBtns].forEach((b, k) => b.classList.toggle('on', VK[k] === S.v));
      const head = h('tr', {}, h('th', {}, 'ชิ้น \\ เฟรม'), ...Array.from({ length: S.N }, (_, f) => h('th', { 'data-f': f, class: 'pxed-fh', title: 'ดูเฟรมนี้', onclick: () => { stop(); fcur = f; draw(); } }, f ? String(f + 1) : '1 ★')));
      const rows = [...S.parts].reverse().map((p) => h('tr', { class: p.id === S.sel ? 'sel' : '' },
        h('th', { class: 'pxed-rowh', onclick: () => pick(p.id) }, h('i', { style: `background:${colOf(p.id)}` }), p.name),
        ...Array.from({ length: S.N }, (_, f) => h('td', { 'data-f': f, class: f ? '' : 'lock' }, h('input', { type: 'number', step: 1, value: S.table[p.id][f][S.v], disabled: f === 0, 'aria-label': `${p.name} เฟรม ${f + 1}`,
          onfocus: () => { stop(); fcur = f; draw(); },
          onchange: (e) => { let v = Math.round(+e.target.value || 0); v = Math.max(-90, Math.min(90, v)); e.target.value = v; S.table[p.id][f][S.v] = v; changed(); } })))));
      tabEl.replaceChildren(head, ...rows);
      const p = part(S.sel); wvName.textContent = 'แถว ' + (p ? p.name : '-') + ' ·';
      wvUnit.textContent = S.v === 2 ? '°' : 'px';
      vHint.textContent = S.v === 1 ? 'ลบ = ขึ้น · บวก = ลง' : S.v === 0 ? 'ลบ = ซ้าย · บวก = ขวา' : 'บวก = ตามเข็มนาฬิกา รอบจุดหมุน';
      msLbl.textContent = S.ms + ' ms · ' + S.N + ' เฟรม';
    }
    // swing helper: the dim placeholder text becomes amplitude + lag boxes
    const wvRow = cutFold.lastElementChild, wvTxt = wvRow.querySelector('.dim'), [wvGo, wvPre] = wvRow.querySelectorAll('button');
    const wvName = h('span', {}), wvA = h('input', { type: 'number', class: 'pxed-wvin', value: -1, step: 1, 'aria-label': 'ระยะ' }), wvUnit = h('span', {}), wvL = h('input', { type: 'number', class: 'pxed-wvin', value: 0, min: 0, step: 1, 'aria-label': 'ช้ากว่ากี่เฟรม' });
    const vHint = h('span', { class: 'dim' });
    wvTxt.replaceWith(h('span', { class: 'row nowrap pxed-wv' }, wvName, 'ระยะ', wvA, wvUnit, '· ช้ากว่า', wvL, 'เฟรม'));
    wvRow.append(h('span', { class: 'sp' }), vHint);
    wvGo.onclick = () => { const vals = waveOf(S, Math.round(+wvA.value || 0), Math.max(0, Math.round(+wvL.value || 0))); vals.forEach((v, f) => { S.table[S.sel][f][S.v] = v; }); changed(); };
    wvPre.onclick = () => { preset(S); changed(); };

    // paint parts / set a pivot on the cut canvas
    function cell(e) { const r = ccv.getBoundingClientRect(); return [Math.floor((e.clientX - r.left) / r.width * CW), Math.floor((e.clientY - r.top) / r.height * CH)]; }
    function paintAt(e) {
      const [x0, y0] = cell(e), o = Math.floor((brush - 1) / 2); let hit = false;
      for (let y = y0 - o; y < y0 - o + brush; y++) for (let x = x0 - o; x < x0 - o + brush; x++) {
        if (x < 0 || y < 0 || x >= CW || y >= CH) continue;
        const i = y * CW + x; if (PX[i] && S.labels[i] !== S.sel) { S.labels[i] = S.sel; hit = true; }
      }
      if (hit) { cache = {}; frames[0] = frame(0); draw(); }
    }
    ccv.addEventListener('pointerdown', (e) => {
      if (tool === 'paint') { fcur = 0; painting = true; ccv.setPointerCapture(e.pointerId); paintAt(e); }
      else if (tool === 'pivot') { const [x, y] = cell(e), p = part(S.sel); if (p && x >= 0 && y >= 0 && x < CW && y < CH) { p.pivot = [x, y]; changed(); } }
    });
    ccv.addEventListener('pointermove', (e) => { if (painting) paintAt(e); });
    ccv.addEventListener('pointerup', () => { if (painting) { painting = false; changed(); } });

    function changed() { save(); rebuild(); drawParts(); drawTable(); draw(); }
    ppIn.checked = !!S.pp; swSync(); rebuild(); drawParts(); drawTable(); setTool('look');
    return { W: CW, H: CH, draw, stop };
  })();
