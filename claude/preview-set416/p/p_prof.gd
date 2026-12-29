extends SceneTree
# set 416: stands in for the editor's debugger and its script profiler (this PC only). args: <port> <seconds> <top pictures per part>
# Prints for every part (= between two INFO lines of the game) the functions that take the most time, and what the slowest pictures did.
var A := OS.get_cmdline_user_args()
var names := {}
var part := "start"
var tot := {}   # sig -> [calls, self, total]
var slow := []
var n := 0
var raw := 0
func _initialize() -> void:
	var srv := TCPServer.new()
	if srv.listen(int(A[0]), "127.0.0.1") != OK: print("FAIL port"); quit(1); return
	var t0 := Time.get_ticks_msec()
	while not srv.is_connection_available():
		if Time.get_ticks_msec() - t0 > 20000: print("FAIL nobody came"); quit(1); return
		OS.delay_msec(5)
	var con := srv.take_connection()
	var p := PacketPeerStream.new()
	p.input_buffer_max_size = 1 << 25
	p.output_buffer_max_size = 1 << 20
	p.stream_peer = con
	p.put_var(["profiler:servers", 1, [true, [256, false]]])
	while Time.get_ticks_msec() - t0 < int(A[1]) * 1000:
		con.poll()
		if con.get_status() != StreamPeerTCP.STATUS_CONNECTED: break
		var k := p.get_available_packet_count()
		if k == 0: OS.delay_msec(1); continue
		for i in k:
			var m: Variant = p.get_var()
			if m is Array and m.size() >= 3: _msg(str(m[0]), m[2])
	_tell()
	print("DONE")
	quit()

func _msg(w: String, d: Array) -> void:
	if w == "servers:function_signature": names[d[1]] = str(d[0])
	elif w == "output":
		for s in (d[0] as Array):
			for l in str(s).split("\n"):
				if l.begins_with("INFO [") or l.begins_with("INFO parts") or l.begins_with("INFO press") or l.begins_with("INFO ===="):
					_tell(); part = l.substr(5, 60)
	elif w == "servers:profile_frame":
		if raw < 1: raw += 1; print("INFO raw %s" % str(d).left(300))
		var i := 6
		var sc: int = d[i]; i += 1
		for s in sc:
			i += 1
			var c: int = d[i]; i += 1 + c
		var fs: int = d[i] / 5; i += 1
		var l := []
		for f in fs:
			l.append([d[i], d[i + 1], float(d[i + 2]) * 1000.0, float(d[i + 3]) * 1000.0])
			i += 5
		n += 1
		for f in l:
			var s: Array = tot.get_or_add(f[0], [0, 0.0, 0.0])
			s[0] += f[1]; s[1] += f[2]; s[2] += f[3]
		slow.append([float(d[1]) * 1000.0, float(d[5]) * 1000.0, l])

func _nm(s: Variant) -> String:
	var x := str(names.get(s, s)).replace("res://scripts/ui/", "").replace("res://scripts/", "").replace("D:/GitHub/automon-arena/claude/preview-set416/p/", "~")
	return x

func _list(l: Array, by: int, k: int, div: float) -> String:
	l.sort_custom(func(a, b): return a[by] > b[by])
	return " · ".join(PackedStringArray(l.slice(0, k).map(func(f): return "%s %.1f (x%d)" % [_nm(f[0]), f[by] / div, f[1]])))

func _tell() -> void: # what was measured BEFORE this line of the game
	if n > 0:
		print("INFO #### before the end of the part after: %s | %d pictures" % [part, n])
		var l := []
		for s in tot: l.append([s, tot[s][0], tot[s][1], tot[s][2]])
		print("INFO   own time, ms per picture: ", _list(l, 2, 16, float(n)))
		print("INFO   with what it calls:      ", _list(l, 3, 22, float(n)))
		slow.sort_custom(func(a, b): return a[0] > b[0])
		for x in slow.slice(0, int(A[2])):
			print("INFO   slow picture %.0f ms, scripts %.0f" % [x[0], x[1]])
			print("INFO     own:  ", _list(x[2], 2, 10, 1.0))
			print("INFO     with: ", _list(x[2], 3, 24, 1.0))
	tot = {}; slow = []; n = 0
