# Debian 13 with everything the compositor and the shell need to build. What that is comes from their own debian/control.
FROM debian:trixie@sha256:3cda3ca472ce45507a5109c6a3907093e24d9ae67d55954c9a07a45665dafba2
RUN echo "deb http://deb.debian.org/debian trixie-backports main" > /etc/apt/sources.list.d/backports.list \
 && apt-get -qq update && apt-get -qq install --no-install-recommends -t trixie-backports cargo rustc >/dev/null
COPY . /needs
RUN apt-get -qq install --no-install-recommends build-essential ca-certificates >/dev/null \
 && for r in /needs/*/; do apt-get -qq build-dep --no-install-recommends "$r" >/dev/null || exit 1; done
