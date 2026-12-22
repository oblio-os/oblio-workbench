set -e
apt-get -qq update; apt-get -qq install -y dpkg-dev >/dev/null 2>&1
mk() { # name version [depends] [postinst-exit]
  d=$(mktemp -d); mkdir $d/DEBIAN; printf 'Package: %s\nVersion: %s\nArchitecture: all\nMaintainer: t <t@t>\nDescription: test\n' $1 $2 > $d/DEBIAN/control
  [ -n "${3:-}" ] && echo "Depends: $3" >> $d/DEBIAN/control
  [ -n "${4:-}" ] && printf '#!/bin/sh\nexit %s\n' $4 > $d/DEBIAN/postinst && chmod 755 $d/DEBIAN/postinst
  dpkg-deb -b $d /repo/$1_$2_all.deb >/dev/null; }
mkdir -p /repo; mk demo 1; mk demo 2; mk demo-app 1 "demo (>= 1)"; mk demo-app 2 "demo (>= 2)"; mk leaf 1; mk broken 1 "" 1; mk lonely 1
cp /repo/lonely_1_all.deb /tmp/; rm /repo/lonely_1_all.deb
cd /repo; dpkg-scanpackages -m . > Packages 2>/dev/null
echo 'deb [trusted=yes] file:/repo ./' > /etc/apt/sources.list.d/repo.list
printf '#!/bin/sh\necho "=== PRE-INVOKE" >> /log\n' > /pre; printf '#!/bin/sh\necho "=== POST-INVOKE, history Commandline lines: $(grep -c ^Commandline /var/log/apt/history.log)" >> /log\n' > /post; chmod 755 /pre /post
cat > /etc/apt/apt.conf.d/60test <<'C'
DPkg::Pre-Invoke { "/pre"; };
DPkg::Post-Invoke { "/post"; };
DPkg::Pre-Install-Pkgs { "/hook"; };
DPkg::Tools::Options::/hook::Version "3";
C
cp /s/hook /hook; chmod 755 /hook; apt-get -qq update
t() { set +e; echo; echo "############ $*" >> /log; echo "############ $*"; "$@" >/tmp/out 2>&1; echo "exit $?" | tee -a /log; }
t apt-get install -y demo=1 demo-app=1 leaf
t apt-get upgrade -y
t apt-get install -y --reinstall leaf
t apt-get install -y --allow-downgrades demo-app=1 demo=1
t apt-get remove -y leaf
t apt-get purge -y demo-app
t apt-get autoremove -y
t apt-get install -y /tmp/lonely_1_all.deb
t dpkg -r lonely
t apt-get install -y demo
t apt-get install -y broken
t apt-get remove -y broken
