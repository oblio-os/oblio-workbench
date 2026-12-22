import socket,sys,time
s=socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
t0=time.time()
for t in map(float,sys.argv[3:]):
    time.sleep(max(0,t-(time.time()-t0))); s.sendall(f"screendump {sys.argv[2]}-{t:g}.ppm\n".encode()); time.sleep(.2)
