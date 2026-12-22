set -e
apt-get -qq update; apt-get -qq install -y snapper btrfs-progs >/dev/null 2>&1
truncate -s 3G /s/disk.img; mkfs.btrfs -q /s/disk.img; mkdir /mnt/r; L=$(losetup -f); [ -e $L ] || mknod $L b 7 ${L#/dev/loop}; losetup $L /s/disk.img; trap 'umount /mnt/r 2>/dev/null; losetup -d $L' EXIT; mount $L /mnt/r
cp /s/template /usr/share/snapper/config-templates/oblio
sed -i 's/^NUMBER_LIMIT=.*/NUMBER_LIMIT="2-14"/; s/^NUMBER_LIMIT_IMPORTANT=.*/NUMBER_LIMIT_IMPORTANT="2-6"/' /usr/share/snapper/config-templates/oblio
snapper --no-dbus -c r create-config -t oblio /mnt/r; snapper --no-dbus -c r setup-quota
S() { snapper --no-dbus -c r "$@"; }
pair() { # kind label
  if [ $1 = upd ]; then u="--userdata important=yes"; else u=""; fi
  p=$(S create -t pre -c number -p -d "$2" $u); dd if=/dev/urandom of=/mnt/r/f$p bs=1M count=${3:-1} status=none; S create -t post --pre-number $p -c number -d "$2" $u; S cleanup number; }
show() { echo "--- $1"; S list --columns number,type,pre-number,description,userdata | tail -n +3 | sed 's/ *│ */ | /g'; }
# Oblio's own trim: keep the newest 3 install pairs (not important), delete older ones, pre and post together
# Oblio's own trim: the newest 3 pairs of each kind stay; older pairs go, pre and post together
trim() { S --csvout --no-headers list --columns number,type,pre-number,userdata | awk -F, '$2 == "post" { print ($4 ~ /important=yes/ ? "u" : "i"), $3, $1 }' |
  sort -k1,1 -k2,2n | awk '{ n[$1]++; line[$1, n[$1]] = $2" "$3 } END { for (k in n) for (j = 1; j <= n[k] - 3; j++) print line[k, j] }' |
  while read -r pre post; do S delete $pre $post; done; }
pair() { if [ $1 = upd ]; then u="--userdata important=yes"; else u=""; fi
  p=$(S create -t pre -c number -p -d "$2" $u); S create -t post --pre-number $p -c number -d "$2" $u; S cleanup number; trim; }
count() { u=$(S list --columns userdata | grep -c important=yes); a=$(S list --columns type | grep -cE "pre|post"); echo "--- $1: $((u/2)) update pairs, $(((a-u)/2)) install pairs  [$(S list --columns description | tail -n +3 | grep -v current | sort -u | sed 's/ *$//' | paste -sd, | sed 's/,/, /g')]"; }
pair upd u1; pair upd u2; pair upd u3; pair inst i1; pair inst i2; pair inst i3; count "3 updates, 3 installs"
pair inst i4; pair inst i5; count "+2 installs"
pair upd u4; count "+1 update"
for i in 6 7 8 9 10 11 12 13 14 15; do pair inst i$i; done; count "+10 installs"
for i in 5 6 7 8 9; do pair upd u$i; done; count "+5 updates"
pair inst i16; pair upd u10; pair inst i17; count "mixed"
sed -i 's/^FREE_LIMIT=.*/FREE_LIMIT="0.99"/' /etc/snapper/configs/r; S cleanup number; count "space trouble"
