#!/usr/bin/env bash
set -Eeuo pipefail
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
: "${ANONSURF_BUILD_ROOT:=$(mktemp -d /tmp/anonsurf-build.XXXXXX)}"
: "${ANONSURF_OUTPUT:=$source_dir/dist}"
mkdir -p "$ANONSURF_BUILD_ROOT/source" "$ANONSURF_OUTPUT"
# Do not copy caches, private QA evidence, or an existing Git checkout.
tar -C "$source_dir" --exclude=.git --exclude=build --exclude=dist --exclude=.cache --exclude=__pycache__ -cf - . | tar -C "$ANONSURF_BUILD_ROOT/source" -xf -
cd "$ANONSURF_BUILD_ROOT/source"
dpkg-checkbuilddeps
DEB_BUILD_OPTIONS=parallel=4 dpkg-buildpackage --build=binary --no-sign
cp "$ANONSURF_BUILD_ROOT"/*.deb "$ANONSURF_BUILD_ROOT"/*.buildinfo "$ANONSURF_BUILD_ROOT"/*.changes "$ANONSURF_OUTPUT/"
# Keep the exact corresponding source for this build, including local edits.
# Use the pristine input tree, not generated Debian build directories.
tar -C "$source_dir" --exclude=.git --exclude=build --exclude=dist --exclude=.cache --exclude=__pycache__ -czf "$ANONSURF_OUTPUT/anonsurf-kali-source.tar.gz" .
(cd "$ANONSURF_OUTPUT" && sha256sum ./*.deb ./*.buildinfo ./*.changes ./*source.tar.gz > SHA256SUMS)
printf 'Artifacts: %s\n' "$ANONSURF_OUTPUT"
