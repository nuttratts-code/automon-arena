# set 416b: edit(file in scripts/ui, [[old, new], ...]): every old text must be there exactly once
import re
D = "D:/GitHub/automon-scratch/s339zzf/g/scripts/ui/"
def edit(fn, reps):
    s = open(D + fn, encoding="utf8", newline="").read()
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    for a, b in reps:
        assert s.count(a) == 1, (fn, s.count(a), a[:80])
        s = s.replace(a, b)
    open(D + fn, "w", encoding="utf8", newline="").write(s.replace("\n", "\r\n") if crlf else s)

