    // s364g r7: JS port of preview-set364b/guess.py (same steps, same numbers) — parts guessed on the picture open in the editor.
    // side 0 = head on the right of the FILE, 1 = head on the left (guess runs on the mirrored mask, labels are mirrored back).
    // Label map: 0 clear, 1 body, 2 head, 3 tail, 4.. legs (back to front). Parts with 0 px are left out (except ตัว).
    function guessParts(side) {
      const W = CW, H = CH, M = new Uint8Array(W * H);
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) M[y * W + x] = PX[y * W + (side ? W - 1 - x : x)] ? 1 : 0;
      const m = (x, y) => M[y * W + x] === 1;
      let x0 = W, x1 = -1, y0 = H, y1 = -1;
      for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (m(x, y)) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
      const L = new Array(W * H).fill(0);
      if (x1 < 0) return { labels: L, names: { 1: 'ตัว' }, side };
      const runs = (y) => { let n = 0, prev = false; for (let x = 0; x < W; x++) { const v = m(x, y); if (v && !prev) n++; prev = v; } return n; };
      // 1 leg band: skip a lone low foot (at most a quarter of the height), then the rows that split into >= 2 runs
      const hgt = y1 - y0 + 1; let y = y1;
      while (y > y1 - Math.floor(hgt / 4) && runs(y) < 2) y--;
      const band = [];
      while (y > y0 + Math.floor(hgt / 2) && runs(y) >= 2) { band.push(y); y--; }
      const legTop = band.length ? band[band.length - 1] : y1 + 1;
      const maxRuns = band.reduce((a, r) => Math.max(a, runs(r)), 0);
      let coreTop = y1 + 1;
      for (const r of band) { if (runs(r) >= maxRuns) coreTop = r; else break; }
      for (let i = 0; i < W * H; i++) if (M[i]) L[i] = 1;
      // legs = connected pieces from coreTop down, back (left) to front
      const seen = new Uint8Array(W * H), legs = [];
      for (let yy = coreTop; yy <= y1; yy++) for (let x = 0; x < W; x++) {
        if (!m(x, yy) || seen[yy * W + x]) continue;
        const st = [[x, yy]], comp = []; seen[yy * W + x] = 1;
        while (st.length) {
          const [cx, cy] = st.pop(); comp.push([cx, cy]);
          for (const [nx, ny] of [[cx + 1, cy], [cx - 1, cy], [cx, cy + 1], [cx, cy - 1]]) {
            if (nx >= 0 && nx < W && ny >= coreTop && ny <= y1 && m(nx, ny) && !seen[ny * W + nx]) { seen[ny * W + nx] = 1; st.push([nx, ny]); }
          }
        }
        if (comp.length >= 6) legs.push(comp);
      }
      const minX = (c) => c.reduce((a, p) => Math.min(a, p[0]), W);
      legs.sort((a, b) => minX(a) - minX(b));
      legs.forEach((c, i) => c.forEach(([x, yy]) => { L[yy * W + x] = 4 + i; }));
      legs.forEach((c, i) => { // grow each leg up through the rest of the band, inside its own columns at coreTop
        const cols = c.filter((p) => p[1] === coreTop).map((p) => p[0]); if (!cols.length) return;
        const a = Math.min(...cols), b = Math.max(...cols);
        for (let yy = legTop; yy < coreTop; yy++) for (let x = a; x <= b; x++) if (m(x, yy) && L[yy * W + x] === 1) L[yy * W + x] = 4 + i;
      });
      // column thickness above the leg band
      const t = Array.from({ length: W }, (_, x) => { let n = 0; for (let yy = y0; yy < legTop; yy++) if (m(x, yy)) n++; return n; });
      const maxT = Math.max(...t);
      // 2 tail: from the rear end, thin columns
      let tailEnd = x0 - 1;
      for (let x = x0; x < x0 + Math.floor((x1 - x0) / 3); x++) { if (t[x] <= 0.35 * maxT) tailEnd = x; else break; }
      for (let yy = y0; yy < legTop; yy++) for (let x = x0; x <= tailEnd; x++) if (m(x, yy)) L[yy * W + x] = 3;
      // 3 head: the thinnest column (neck) in the front part (ties → the frontmost), else the front 35 %; a neck needs a thicker head in front of it
      const lo = x0 + Math.floor(0.55 * (x1 - x0)), hi = x1 - Math.floor(0.15 * (x1 - x0));
      let neck;
      if (hi > lo) { neck = lo; for (let x = lo; x <= hi; x++) if (t[x] < t[neck] || (t[x] === t[neck] && x > neck)) neck = x; }
      else neck = x1 - Math.floor(0.35 * (x1 - x0));
      const front = t.slice(neck + 1, x1 + 1), fmax = front.length ? Math.max(...front) : 0;
      if (t[neck] > 0.8 * maxT || fmax <= 1.2 * t[neck]) neck = x1 - Math.floor(0.35 * (x1 - x0));
      for (let yy = y0; yy < legTop; yy++) for (let x = neck; x <= x1; x++) if (m(x, yy)) L[yy * W + x] = 2;
      const out = side ? L.map((_, i) => L[i - (i % W) + (W - 1 - (i % W))]) : L;
      const cnt = {}; out.forEach((v) => { cnt[v] = (cnt[v] || 0) + 1; });
      const names = { 1: 'ตัว' };
      if (cnt[2]) names[2] = 'หัว';
      if (cnt[3]) names[3] = 'หาง';
      legs.forEach((_, i) => { names[4 + i] = 'ขา ' + (i + 1); });
      return { labels: out, names, side, info: { legTop, coreTop, tailEnd, neck, legs: legs.length } };
    }
