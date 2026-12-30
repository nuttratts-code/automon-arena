import ctypes, time
d = ctypes.windll.dwmapi
d.DwmFlush()
t = []
for i in range(30):
    a = time.perf_counter(); d.DwmFlush(); t.append((time.perf_counter() - a) * 1000)
t.sort(); print("DwmFlush middle %.1f ms, longest %.1f ms" % (t[15], t[-1]))
