# set 411zx: the first squares of a buff: half as many, close to the body, one size smaller (owner A1 B1 C2). bak-411zw -> g
# only numbers inside RISE / _rise() change, the way they rise stays


def do(src, dst, pairs):
    s = open(src, encoding="utf-8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in pairs:
        assert s.count(a) == 1, (dst, s.count(a), a[:90])
        s = s.replace(a, b)
    open(dst, "w", encoding="utf-8", newline="").write(s.replace("\n", "\r\n") if crlf else s)


do("bak-411zw/afx_buf.gd", "g/scripts/ui/afx_buf.gd", [
    # B1: starts at 0.92-1.12 x the half width, ends at most at 1.35 x
    ("float R = body.x * (1.00 + 0.34 * n5) * (1.0 + (0.08 + 0.44 * n4) * e);",
     "float R = body.x * (0.92 + 0.20 * n5) * (1.0 + (0.04 + 0.16 * n4) * e); // 411zx: close to the body, at most 1.35 x its half width"),
    # C2: one step smaller, never under one pixel
    ("float big = 1.0 + floor(n2 * 2.80) + (cz > 0.35 ? 1.0 : (cz < -0.35 ? -1.0 : 0.0));",
     "float big = floor(n2 * 2.80) + (cz > 0.35 ? 1.0 : (cz < -0.35 ? -1.0 : 0.0)); // 411zx: one step smaller"),
    # A1: half as many
    ('"many": clampf(150.0 * sqrt(b.x * b.y / 1.28), 70.0, RISE_N)',
     '"many": clampf(75.0 * sqrt(b.x * b.y / 1.28), 36.0, RISE_N)'),
    ("const RISE_N := 260 ", "const RISE_N := 130 "),
])
print("ok")
