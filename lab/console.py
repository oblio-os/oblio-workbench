# SPDX-License-Identifier: GPL-3.0-or-later
# Experiment: drives a VM's serial console. Steps: "wait:REGEX[:SECONDS]", "send:TEXT" (\r \e etc. understood),
# "sleep:N", "dump" (what was seen since the last wait). Prints how long each wait took. Fails if a wait times out.
import re, socket, sys, time
s = socket.socket(socket.AF_UNIX)
for _ in range(100):
    try: s.connect(sys.argv[1]); break
    except OSError: time.sleep(0.1)
s.settimeout(0.2)
buf = b""
def read():
    global buf
    try: buf += s.recv(65536)
    except socket.timeout: pass
def clean(b): return re.sub(r"\x1b\[[0-9;?]*[A-Za-z]|\x1b[()=>].?", " ", b.decode(errors="replace")).replace("\r", "\n")
for step in sys.argv[2:]:
    op, _, arg = step.partition(":")
    if op == "wait":
        m = re.match(r"(.*?)(?::(\d+))?$", arg, re.S); pat, limit = m[1], int(m[2] or 60); t = time.time()
        while True:
            c = clean(buf); hit = re.search(pat, c, re.I)
            if hit: print(f"[{time.time()-t:5.1f}s] saw: {hit[0]!r}", flush=True); seen = c; buf = b""; break
            if time.time() - t > limit: print(f"TIMEOUT waiting for {pat!r}. Last output:\n{re.sub(r'\s*\n\s*', chr(10), c)[-1800:]}"); sys.exit(1)
            read()
    elif op == "send": s.sendall(arg.encode().decode("unicode_escape").encode("latin1"))
    elif op == "sleep":
        end = time.time() + float(arg)
        while time.time() < end: read()
    elif op == "dump": read(); print(re.sub(r"[ \t]*\n\s*", "\n", clean(buf))[-3000:])
