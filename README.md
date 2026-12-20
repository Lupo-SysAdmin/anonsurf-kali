<p align="center"><img src="icons/anonsurf.png" width="88" alt="AnonSurf — ParrotSec"></p>
<h1 align="center">AnonSurf for Kali</h1>
<p align="center"><strong>Privacy on your desktop. Native packages for Kali Linux.</strong></p>
<p align="center">Community edition by <a href="https://github.com/Lupo-SysAdmin"><strong>Jan Herrera</strong></a> · <a href="https://gitlab.com/parrotsec/packages/anonsurf">Built on ParrotSec AnonSurf</a></p>
<p align="center"><img src="docs/images/release-badges.svg" width="520" alt="6.0.1 · Kali · Stable release"></p>
<p align="center">
<a href="https://github.com/Lupo-SysAdmin/anonsurf-kali/releases/download/v6.0.1-kali.1/anonsurf-kali-6.0.1-amd64.tar.gz"><img src="docs/images/download-kali.svg" width="300" alt="Download for Kali"></a>
<a href="https://paypal.me/ascaniojan"><img src="docs/images/support-paypal.svg" width="300" alt="Voluntary PayPal Support"></a>
</p>
<p align="center"><a href="README.es.md"><img src="docs/images/language-spanish.svg" width="132" height="34" alt="Español"></a></p>
<p align="center"><a href="docs/en/guide.md">User guide</a> · <a href="docs/en/development.md">Development</a> · <a href="docs/FINAL-VALIDATION.md">Validation</a></p>

> **Stable release 6.0.1** · Independent community edition · [GPL-3.0-or-later and third-party notices](docs/LICENSE-PROVENANCE.md)

<p align="center"><img src="docs/images/dashboard.png" width="840" alt="AnonSurf for Kali — actual interface"></p>

## Designed for the desktop you use

| Component | What this edition adds |
| --- | --- |
| Desktop | Uses your Debian terminal alternative; no mandatory Konsole or Plasma installation. |
| Firewall | Explains UFW rule replacement and VM/container forwarding limits in the window. |
| Packaging | Native `anonsurf`, `anonsurf-cli` and `anonsurf-gui` packages, built against Kali libraries. |
| Maintenance | Upstream provenance, regression tests, clean Kali CI and corresponding source archives. |
| Documentation | English and Spanish guides, actual screenshots and explicit validation scope. |

## Install and open

Use the button above to download **one Kali amd64 archive** containing the three native `.deb` packages, checksums and installation instructions. APT resolves dependencies from your existing Kali repositories.

```bash
tar -xzf anonsurf-kali-6.0.1-amd64.tar.gz
cd anonsurf-kali-6.0.1-amd64
sha256sum -c SHA256SUMS
sudo apt install ./*.deb
anonsurf-gui
```

For a local build, follow the [development guide](docs/en/development.md). The GUI runs as your normal user; systemd/Polkit handles authorized service actions. Installing the package does not enable Tor routing at boot.

## Know what is routed

AnonSurf redirects supported host TCP traffic and DNS through Tor. It disables IPv6 during routing. Private networks and loopback are exceptions; arbitrary UDP is not carried by Tor. Existing connections may need reconnecting. HTTPS remains necessary for encryption to the destination.

**UFW:** AnonSurf temporarily replaces IPv4 filter/NAT rules and restores the saved rules on stop. Do not reload UFW while routing is active. This is not simultaneous preservation of your custom UFW policy.

**Virtual machines and containers:** the upstream firewall blocks forwarding. Do not enable it on a host running network-dependent VMs or containers. Run routing tests inside an isolated guest. AnonSurf does not encrypt VM disks or guarantee guest traffic anonymity.

**SafeKill:** optional application termination and BleachBit cleanup. It can remove browser history/session data and lose unsaved work. It is off by default.

## Active session

![Active services before the GUI IP check](docs/images/routing-active.png)

The GUI deliberately shows **UNVERIFIED** until its own IP check succeeds. The screenshot shows active services, not a claim that every application is protected.

## Credits and support

**Jan Herrera — Kali edition development, desktop integration, packaging, validation and bilingual documentation.** [GitHub repository](https://github.com/Lupo-SysAdmin/anonsurf-kali).

The original AnonSurf engine, interface and assets retain the authorship of **ParrotSec and its contributors**. Tor, Qt, Go, Nyx, BleachBit and vendored components retain their own credits and licenses. See [credits](CREDITS.md) and [license provenance](docs/LICENSE-PROVENANCE.md).

If this project helps you, you can support development, testing and maintenance. Contributions are voluntary and do not unlock features.

[US$5](https://paypal.me/ascaniojan/5USD) · [US$10](https://paypal.me/ascaniojan/10USD) · [US$50](https://paypal.me/ascaniojan/50USD) · [Other amount](https://paypal.me/ascaniojan)

<p align="center"><a href="https://paypal.me/ascaniojan"><img src="docs/images/support-paypal.svg" width="300" alt="PayPal"></a></p>
