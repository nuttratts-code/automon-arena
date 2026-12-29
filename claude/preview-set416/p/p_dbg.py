# set 416: stands in for the editor's debugger: takes the game's connection on this PC only, reads and throws away what it sends
import socket, sys, time
s = socket.socket()
s.bind(("127.0.0.1", int(sys.argv[1])))
s.listen(1)
s.settimeout(30)
try:
    c, _ = s.accept()
    c.settimeout(5)
    end = time.time() + float(sys.argv[2])
    while time.time() < end:
        try:
            if not c.recv(65536): break
        except socket.timeout: pass
except OSError: pass
