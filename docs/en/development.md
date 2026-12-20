# Development and release

[Español](../es/development.md) · [Project](../../README.md)

## Build

Use Kali Rolling amd64 with Qt >= 6.8, Go >= 1.24 and the dependencies declared in `debian/control`. The automated build uses a clean Kali container. Keep Parrot APT repositories out of Kali.

```bash
sudo apt update
sudo apt install build-essential debhelper cmake golang-go bash-completion \
  python3 systemd qt6-base-dev qt6-declarative-dev qml6-module-qtquick-shapes
./tools/build-debs.sh
```

The script builds as the invoking user, stores temporary build products under `/tmp`, runs upstream checks plus Go regression tests and places packages, corresponding source, build information and SHA256 checksums in `dist/`. At least several GB of working space are needed. `ANONSURF_BUILD_ROOT` and `ANONSURF_OUTPUT` may select other directories. Install packages from a single build; Qt private ABI dependencies can change with Kali Rolling updates.

## Test boundaries

`tests/guest-routing.sh` is destructive to network state **inside a disposable VM**. It requires root, a detected VM and `ANONSURF_QA_DISPOSABLE=1`. It tests start, stop, restart, interruption recovery and UFW restoration. Do not run it on a working host or an unrelated VM. `tools/qa_guest.py` is a local adapter for a dedicated QEMU guest-agent socket, not a general VM manager.

For documentation captures only, configure `cmake -S gui -B build/capture -DANONSURF_QA_CAPTURE=ON`, build, then run with `ANONSURF_CAPTURE_PATH=/absolute/path.png`. The production package omits that capture feature. Captures must show actual application state, and should not expose personal IPs or private host information.

## Upstream maintenance

Retain the original history, commit ID and notices. Keep desktop/packaging changes small. Review upstream changes before merging; rebuild and repeat VM tests after changes to lifecycle, DNS, IPv6, firewall or systemd units. Do not claim VM/container traffic support based on a host IP check.

## Distribution

Keep the exact corresponding source, checksums, [license notices](../LICENSE-PROVENANCE.md) and credits with each release.

An optional signed APT directory can be generated using `tools/prepare-apt-repo.sh DEBS NEW_DIRECTORY FINGERPRINT` with `apt-utils`, GnuPG and an existing dedicated signing key. That script does not publish a server or modify any machine's APT sources. Hosting, signing-key custody/rotation and update policy must be established before advertising an APT endpoint.

## Independent clean root / Entorno limpio independiente

`ANONSURF_QA_DISPOSABLE=1 tools/build-clean-chroot.sh` creates a signed Kali buildd root with mmdebstrap inside the disposable VM and builds as UID 1000. It needs mmdebstrap installed in that VM. The script mounts `/proc` only inside its own chroot and unmounts it on exit. Build outputs are retained under the reported `/var/tmp/anonsurf-clean.*` directory.

## Reboot recovery checks

`tests/guest-reboot-state.sh prepare|check` is restricted to the disposable VM with the same explicit opt-in. Run `prepare` while routing is inactive, start AnonSurf, trigger a normal reboot or a controlled QMP reset separately, then run `check` after the guest agent reconnects. It checks a new boot ID, inactive routing, active recovery, DNS, IPv6, Tor/UFW configuration, absence of Tor redirects and a direct user HTTPS request. The reset test synchronizes persisted backups first; it does not simulate storage loss during incomplete writes. Keep failed runs and identify the exact installed package hashes.
