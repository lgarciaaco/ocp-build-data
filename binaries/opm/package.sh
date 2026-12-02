#!/bin/bash
# ART-22738: build /releases/*.tar.gz for one OCP release so that every inner file equals what promote
# publishes on mirror.openshift.com today (promote.py extract_opm): the same binary under the same name.
# Inputs: /in/<goarch>/ from the release's operator-framework-tools images: opm-rhel8 and opm-rhel9 for
# every arch, plus darwin-amd64-opm and windows-amd64-opm in /in/amd64/.
# Names: opm-<platform>-<goarch>.tar.gz, <platform> being the mirror name (linux, linux-rhel9, mac,
# windows); CGW is flat per product version, so the arch has to be in the file name.
# opm carries no release markers, so nothing is injected. EXPECTED_TARBALLS fails the build on any difference.
set -euo pipefail

: "${RELEASE_VERSION:?}" "${EXPECTED_TARBALLS:?}"

pack() {
  local out=$1 src=$2 bin=$3 d
  [ -f "$src" ] || { echo "missing $src" >&2; exit 1; }
  d=$(mktemp -d /work/pack.XXXXXX)
  cp "$src" "$d/$bin"
  chmod 0755 "$d/$bin"
  (cd "$d" && sha256sum "$bin" | sed "s|  $bin\$|  $out:$bin|") >>/work/inner-sha256.txt
  tar -C "$d" -czf "/releases/$out" "$bin"
  rm -rf "$d"
}

mkdir -p /releases /work
: >/work/inner-sha256.txt
for g in amd64 arm64 ppc64le s390x; do
  [ -d "/in/$g" ] || continue
  pack "opm-linux-$g.tar.gz" "/in/$g/opm-rhel8" opm-rhel8
  pack "opm-linux-rhel9-$g.tar.gz" "/in/$g/opm-rhel9" opm-rhel9
done
pack opm-mac-amd64.tar.gz /in/amd64/darwin-amd64-opm darwin-amd64-opm
pack opm-windows-amd64.tar.gz /in/amd64/windows-amd64-opm windows-amd64-opm
sort -k2 -o /work/inner-sha256.txt /work/inner-sha256.txt
cat /work/inner-sha256.txt
ls -l /releases
count=$(find /releases -maxdepth 1 -name '*.tar.gz' | wc -l)
[ "$count" -eq "$EXPECTED_TARBALLS" ] || { echo "built $count tarballs, expected $EXPECTED_TARBALLS" >&2; exit 1; }
