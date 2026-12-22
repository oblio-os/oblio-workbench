. "$(dirname "$(readlink -f "$0")")/../../lib/env"
n=$1 host=$2 pw=$3; L=$OBLIO_LAB; cd "$(dirname "$0")/.."
timeout 120 python3 console.py $L/$n/console.sock 'send:\r' 'wait:login\::60' 'sleep:1' 'send:oblio\r' 'wait:assword|passe|Пароль' 'sleep:0.5' "send:$pw\r" 'wait:special_key|~ *>:20' 'sleep:2' 'send:sudo bash -c "curl -fsS http://10.0.2.2:8098/prep | bash"\r' 'wait:assword|passe|пароль' 'send:'"$pw"'\r' 'wait:PREPDONE:80' | tail -12
timeout 40 ./lab vm $n ssh 'bash -s' < install/check
