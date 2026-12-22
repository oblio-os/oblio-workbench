# install, start the disk alone, check: round.sh NAME ANSWERS HOST PASSWORD
. "$(dirname "$(readlink -f "$0")")/../../lib/env"
cd "$(dirname "$0")/.."; L=$OBLIO_LAB; n=$1
timeout 300 ./install-test $n $2 || { echo "$n: INSTALL FAILED"; exit 1; }
./lab vm $n run </dev/null >/dev/null
[ $2 != luks ] || timeout 80 python3 console.py $L/$n/console.sock 'wait:unlock disk:60' 'sleep:0.5' 'send:oblio\r'
bash installer-tests/login.sh $n $3 "$4"; ./lab vm $n ssh 'sudo sync'; ./lab vm $n stop
