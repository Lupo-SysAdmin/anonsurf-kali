# Validation · stable release 6.0.1

[Español](FINAL-VALIDATION.es.md) · [Project](../README.md)

**Jan Herrera** · December 17, 2026 · Kali Rolling amd64

## Build identity

Debian version: `6.0.1+parrot2+kali1`, without a candidate suffix. Build commit: `6c0f30a8ec1d3e905ab648df379df8dfda1d04c6`. Successful CI 50128699886.

The tested packages come from that exact CI run. Runtime source and service packaging are unchanged from the RC2 baseline; the compiled version and documentation changed. Later reports and screenshots are supplementary evidence, separate from the exact corresponding source included in the download.

## Fresh checks with the final packages

| Check | Result |
| --- | --- |
| Clean Kali build, Go tests/vet, QML lint, 5 Python regressions | Passed |
| Lintian and About/Donate mouse clicks | Passed; includes rejected launch and successful retry |
| RC2-to-final upgrade | Passed; network rules and configuration unchanged |
| CLI and package version | `6.0.1+parrot2+kali1`, without `rc` |
| Installed Xfce/X11 window | Correct 840×437 geometry |
| UFW disabled and enabled | Start/restart/stop, unproxied Tor HTTPS, DNS and IPv6 passed |
| Restoration | Rules/policies, DNS, IPv6, Tor and UFW matched baseline |
| Interrupted initialization | Recovery passed |
| Purge and fresh installation | Passed; recovery enabled, boot routing disabled, network unchanged |
| Normal reboot with active routing | New boot, active recovery, restored network, inactive routing |
| Abrupt QMP reset with active routing | Same checks passed after synchronizing persistent backups |
| GitHub download | Downloaded archive, outer manifest and contained package hashes verified |

One Tor connection needed retrying while circuits were established; its timeout remains in the log. The reboot harness allows bounded retries for its HTTPS check. Instant connectivity or universal application anonymity is not claimed. The reset does not simulate storage loss during incomplete writes.

## Desktop scope and screenshots

The complete GNOME/Wayland, KDE/Wayland and Xfce/X11 matrix belongs to the earlier test campaign. It is retained as historical evidence for the same integration code, not reassigned as a new full campaign on final binaries. The final version repeated installed Xfce geometry and QML controls in CI.

Documentation screenshots use the same QML code with the final version. Dashboard and active-session images were rendered in the VM using a capture build; About was rendered by the offscreen QML test. Capture instrumentation is absent from production packages. Screenshots illustrate the program; network results come from separate tests of installed packages.

![AnonSurf interface](images/dashboard.png)

<p align="center"><img src="images/about.png" width="460" alt="About — final version"></p>

## Integrity

```text
f7440509fd6321214ee49120c5d25b28551fa0eb5dae05336550470671888184  anonsurf-gui_6.0.1+parrot2+kali1_amd64.deb
051e55758bbe7c57f24e27648c328eb8420af802f9cc91260852c991bf8b4ae5  anonsurf-cli_6.0.1+parrot2+kali1_amd64.deb
1b11e6ff0d5f16e29e0b6af3e55cf789c5e4fc3b2dd5700d5bbbacf30831a747  anonsurf_6.0.1+parrot2+kali1_amd64.deb
```

The main download contains three `.deb` packages, bilingual instructions and their manifest. The release also provides exact source and a download manifest. GitHub adds its two source archives automatically. Detailed engineering evidence is retained separately and is not required for installation.

The VM used a disposable overlay without modifying the original disk. Routing tests stayed inside the guest. Upstream credits and dependency notices are preserved. [Upstream license correction](LICENSE-PROVENANCE.md).
