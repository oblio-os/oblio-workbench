# keys and pictures only, for machines without a serial port: keys.py VM-FOLDER OUT-PREFIX STEP...   keys:a,ret  type:TEXT  pic:NAME  sleep:N
import socket, sys, time
m = socket.socket(socket.AF_UNIX); m.connect(sys.argv[1] + "/monitor.sock")
K = {" ": "spc", "/": "slash", "-": "minus", ".": "dot", "_": "shift-minus", ";": "semicolon", "|": "shift-backslash", "'": "apostrophe", '"': "shift-apostrophe", "=": "equal", "$": "shift-4", ":": "shift-semicolon", ",": "comma", ">": "shift-dot", "<": "shift-comma", "*": "shift-8", "&": "shift-7", "(": "shift-9", ")": "shift-0"}
def c(x, t=.12): m.sendall((x + "\n").encode()); time.sleep(t)
for s in sys.argv[3:]:
    op, _, a = s.partition(":")
    if op == "keys": [c("sendkey " + k) for k in a.split(",")]
    elif op == "type": [c("sendkey " + (K.get(x) or ("shift-" + x.lower() if x.isupper() else x))) for x in a]
    elif op == "pic": c(f"screendump {sys.argv[2]}{a}.ppm", .5)
    elif op == "sleep": time.sleep(float(a))
