#!/usr/bin/env bash
# Use in an isolated Kali QA VM, not the working host.
set -Eeuo pipefail
[[ ${ANONSURF_QA_DISPOSABLE:-0} == 1 ]] && (( EUID == 0 )) && systemd-detect-virt --vm --quiet || { echo 'Run as root in a disposable VM with ANONSURF_QA_DISPOSABLE=1.'; exit 2; }
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
root=$(mktemp -d /var/tmp/anonsurf-clean.XXXXXX)
trap 'mountpoint -q "$root/proc" && umount "$root/proc" || true' EXIT
mmdebstrap --variant=buildd --include=build-essential,debhelper,cmake,golang-go,python3,bash-completion,qt6-base-dev,qt6-declarative-dev,qml6-module-qtquick-shapes,lintian kali-rolling "$root" http://http.kali.org/kali
mkdir -p "$root/build/source"
tar -C "$source_dir" --exclude=.git --exclude=build --exclude=dist --exclude=.cache --exclude=__pycache__ -cf - . | tar -C "$root/build/source" -xf -
printf 'builder:x:1000:1000:Build user:/build:/bin/bash\n' >> "$root/etc/passwd"
printf 'builder:x:1000:\n' >> "$root/etc/group"
chown -R 1000:1000 "$root/build"
mount -t proc proc "$root/proc"
chroot --userspec=1000:1000 "$root" /usr/bin/env HOME=/build LC_ALL=C GOTELEMETRY=off PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin /bin/bash -c 'cd /build/source && ANONSURF_BUILD_ROOT=/build/work tools/build-debs.sh && lintian --fail-on error dist/*.changes'
printf 'Clean-build artifacts: %s/build/source/dist\n' "$root"
