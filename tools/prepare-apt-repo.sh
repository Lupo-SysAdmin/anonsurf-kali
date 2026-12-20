#!/usr/bin/env bash
# Build a signed repository directory; never publishes or changes system APT sources.
set -Eeuo pipefail
if (( $# != 3 )); then echo 'Usage: prepare-apt-repo.sh DEB_DIRECTORY OUTPUT_DIRECTORY GPG_FINGERPRINT' >&2; exit 2; fi
packages=$(realpath "$1")
output=$(realpath -m "$2")
fingerprint=$3
if [[ -e "$output" ]]; then echo 'Output directory must not exist.' >&2; exit 1; fi
command -v apt-ftparchive >/dev/null
command -v gpg >/dev/null
mkdir -p "$output/pool/main" "$output/dists/kali-community/main/binary-amd64"
cp "$packages"/*.deb "$output/pool/main/"
cd "$output"
apt-ftparchive packages pool/main > dists/kali-community/main/binary-amd64/Packages
gzip -n -k dists/kali-community/main/binary-amd64/Packages
apt-ftparchive -o APT::FTPArchive::Release::Origin='AnonSurf Kali Community' -o APT::FTPArchive::Release::Suite=kali-community -o APT::FTPArchive::Release::Codename=kali-community -o APT::FTPArchive::Release::Architectures=amd64 -o APT::FTPArchive::Release::Components=main release dists/kali-community > dists/kali-community/Release
gpg --local-user "$fingerprint" --clearsign --output dists/kali-community/InRelease dists/kali-community/Release
gpg --local-user "$fingerprint" --armor --detach-sign --output dists/kali-community/Release.gpg dists/kali-community/Release
gpg --export "$fingerprint" > anonsurf-kali-archive-keyring.gpg
