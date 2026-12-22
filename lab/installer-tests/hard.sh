. "$(dirname "$(readlink -f "$0")")/../../lib/env"
cd "$(dirname "$0")/.."; L=$OBLIO_LAB; con() { timeout ${T:-200} python3 console.py $L/$n/console.sock "$@"; }
clean() { tr -d '\r' < $L/$n/console.log | sed 's/\x1b\[[0-9;?]*[A-Za-z]//g'; }
case $1 in
enc) n=luks-inst; bash installer-tests/round.sh $n luks lukspc oblio | grep -E "ENGINE|^real|rror:|system:|failed:|FAILED"
  ./start $n; ./lab vm $n ssh 'which sshd; sudo oblio-rollback --yes 1 2>&1 | tail -1; sudo sync'; ./lab vm $n stop; ./lab vm $n run </dev/null >/dev/null
  con 'wait:unlock disk:60' 'sleep:0.5' 'send:oblio\r' 'wait:login\::60' 'send:root\r' 'wait:assword' 'send:different\r' 'wait:# :20' 'send:ls /usr/sbin/sshd; systemctl is-system-running; snapper list | tail -3 | cut -c1-70\r' 'sleep:5' 'dump'; ./lab vm $n stop ;;
bad) n=plain-inst; export OBLIO_VM_USB=$L/stick/oblio.iso; ./lab vm $n run </dev/null >/dev/null
  con 'wait:root@oblio-stick:60' 'sleep:1' 'send:stty cols 180; cd /tmp; curl -fsS http://10.0.2.2:8098/installer.tgz | tar xz; for f in plain fr refuse; do curl -fsSO http://10.0.2.2:8098/$f; done; bash refuse; echo REF""USED\r' 'wait:REFUSED:60'
  con 'send:(sleep 12; pkill -9 -f oblio-install; pkill -9 rsync) & oblio-installer/oblio-install --answers plain; sleep 3; ls /mnt/oblio | wc -l; echo KIL""LED\r' 'wait:KILLED:60' 'send:oblio-installer/oblio-install --answers fr; echo ENG""INE=$?\r' 'wait:ENGINE=[0-9]+:200' 'send:poweroff\r' 'sleep:5' >/dev/null
  clean | grep -aE "^REFUSE|ENGINE=|Killed|KILLED|^error:|rror:"; for i in $(seq 15); do kill -0 $(cat $L/$n/qemu.pid) 2>/dev/null || break; sleep 1; done
  unset OBLIO_VM_USB; ./lab vm $n run </dev/null >/dev/null; python3 - $L/$n/monitor.sock $L/logs <<'P'
import socket,sys,time
s=socket.socket(socket.AF_UNIX); s.connect(sys.argv[1])
def c(x,t=.15): s.sendall((x+"\n").encode()); time.sleep(t)
time.sleep(22); c(f"screendump {sys.argv[2]}/fr1.ppm",1)
def keys(ks):
    for k in ks: c("sendkey "+k)
keys(["q","w","a","z","shift-1","ret"]); time.sleep(16); c(f"screendump {sys.argv[2]}/fr2.ppm",1)
keys(["semicolon","q","r","i","e","ret"]); time.sleep(2); keys(["q","w","a","z","shift-1","ret"]); time.sleep(4); c(f"screendump {sys.argv[2]}/fr3.ppm",1)
P
  ./lab vm $n stop ;;
low) n=luks-low; export OBLIO_VM_MEM=1G SIZE=24G; bash installer-tests/round.sh $n luks lukspc oblio | grep -E "ENGINE|^real|rror:|system:|failed:|FAILED|Memory" ;;
esac
