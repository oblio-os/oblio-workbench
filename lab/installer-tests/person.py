# SPDX-License-Identifier: GPL-3.0-or-later
# Experiment: sits in front of a VM like a person: presses keys, reads the screen, takes pictures.
#   person.py VM-FOLDER STEP...
#   see:TEXT[@SECONDS] wait until the screen shows it    not:TEXT fail if it does      keys:ret,esc,ctrl-c   type:TEXT (US keyboard)
#   fr:TEXT the same text on a French keyboard           pic:NAME                      root:COMMAND in the serial shell
#   screen                    print the screen            sleep:N                       blind:N no serial shell: sleep N, then go on
import socket, sys, time, re, os
d = sys.argv[1]; name = os.path.basename(d.rstrip("/")); pics = os.path.join(d, "..", "logs", "pics"); os.makedirs(pics, exist_ok=True)
def conn(p):
    for _ in range(100):
        s = socket.socket(socket.AF_UNIX)
        try: s.connect(os.path.join(d, p)); s.settimeout(.1); return s
        except OSError: time.sleep(.1)
    sys.exit(f"no {p}")
mon, ser = conn("monitor.sock"), conn("console.sock")
def drain(s):
    b = b""
    try:
        while True: b += s.recv(65536)
    except socket.timeout: return b
def m(c): mon.sendall((c + "\n").encode()); time.sleep(.04); drain(mon)
def serial(cmd, limit=20):
    drain(ser); ser.sendall(f" printf '\\001'; {cmd}; printf '\\002'\r".encode()); b = b""; end = time.time() + limit
    while b"\x02" not in b:
        if time.time() > end: return None
        b += drain(ser)
    return b.split(b"\x01")[-1].split(b"\x02")[0].decode(errors="replace").replace("\r", "")
def screen(): return serial("fold -w $(stty -F /dev/tty1 size | cut -d' ' -f2) /dev/vcs1") or ""
K = {" ": "spc", "/": "slash", "-": "minus", ".": "dot", ",": "comma", ";": "semicolon", "=": "equal", "'": "apostrophe", "\n": "ret",
     "_": "shift-minus", ":": "shift-semicolon", "!": "shift-1", "$": "shift-4", "(": "shift-9", ")": "shift-0", "+": "shift-equal"}
def us(t): return [K.get(c) or (f"shift-{c.lower()}" if c.isupper() else c) for c in t]
F = {"a": "q", "q": "a", "z": "w", "w": "z", "m": "semicolon", "/": "shift-dot", "é": "2", "-": "6", "_": "8", ",": "m", " ": "spc"}
def fr(t): return [F.get(c) or (f"shift-{c}" if c.isdigit() else f"shift-{F.get(c.lower(), c.lower())}" if c.isupper() else c) for c in t]
start = time.time()
def fail(x): print(f"FAILED at {x}\n" + re.sub(r"\n\s*\n+", "\n", screen())); m(f"screendump {pics}/{name}-failed.ppm"); sys.exit(1)
for step in sys.argv[2:]:
    op, _, a = step.partition(":")
    if op == "see":
        t, _, lim = a.partition("@"); end = time.time() + float(lim or 15)
        while not re.search(t, screen()):
            if time.time() > end: fail(step)
            time.sleep(.2)
        print(f"[{time.time()-start:5.1f}s] {t}", flush=True); time.sleep(.15)
    elif op == "not":
        if re.search(a, screen()): fail(step)
    elif op == "keys":
        for k in a.split(","): m("sendkey " + k); time.sleep(.12)
    elif op == "type": [m("sendkey " + k) for k in us(a)]; time.sleep(.2)
    elif op == "fr": [m("sendkey " + k) for k in fr(a)]; time.sleep(.2)
    elif op == "pic": m(f"screendump {pics}/{name}-{a}.ppm"); time.sleep(.3)
    elif op == "root": print("  $ " + a + "\n" + (serial(a, 200) or "(nothing)"), flush=True)
    elif op == "screen": print(re.sub(r" +\n", "\n", screen()).strip())
    elif op == "sleep": time.sleep(float(a))
