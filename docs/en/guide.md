# Using AnonSurf for Kali

[English](guide.md) · [Español](../es/guide.md) · [Project](../../README.md)

![The AnonSurf dashboard](../images/dashboard.png)

## First run

Open **AnonSurf for Kali** from your application menu, or run `anonsurf-gui` without sudo. The GUI remains unprivileged. A working Polkit authentication agent is required for service operations; GNOME provides one in its session.

1. Leave **Use SafeKill** unchecked unless you specifically want application cleanup.
2. Read the firewall notice. Stop unrelated network-dependent VMs/containers before routing on a host, or use an isolated guest instead.
3. Select **Start AnonSurf** and authenticate in the system dialog. Reconnect applications that had established direct connections.
4. Wait for Tor to connect, then select **Verify IP**. This checks that request, not every application.
5. Select **Stop AnonSurf** to restore the saved configuration. Closing the window does not stop routing.

## Controls

| Control | Effect |
| --- | --- |
| Start / Stop | Applies Tor routing / restores the saved network state. |
| Verify IP | Checks the public address and Tor status for one request. |
| New Identity | Requests new circuits for future connections; a different exit IP is not guaranteed. |
| Tor Monitor | Opens Nyx in `/usr/bin/x-terminal-emulator`; may request sudo in that terminal. |
| System startup | Opt-in boot integration. Earlier boot traffic is outside its coverage. |
| Use SafeKill | Terminates listed applications and uses BleachBit to clear configured data. |
| Donate | Opens Jan Herrera's public PayPal page in your browser. No payment is made by the application. |

The interface is currently English. The guides and package desktop description are available in English and Spanish.

## GNOME, Wayland and the tray

Qt selects the display backend from the session; the package does not switch your desktop or display manager. GNOME may not provide a tray without an extension. The application must remain usable as a normal window; no extension is required to use its controls. The RC2 campaign includes Xfce/X11, GNOME/Wayland and KDE/Wayland; see the [exact validation scope](../FINAL-VALIDATION.md). Without a tray, closing the window exits the interface; with a tray, it hides the window. Neither action stops routing.

## UFW and other firewall managers

Keep your usual UFW configuration before starting. AnonSurf snapshots IPv4 `iptables`, replaces filter/NAT rules during routing and restores the snapshot when stopped. The current version does not merge your custom UFW rules into the active Tor policy. Do not reload UFW, Docker networking, or another firewall manager during that period: changes can break routing and are not merged into the saved snapshot.

To inspect local state:

```bash
anonsurf status --json
sudo ufw status verbose
```

An “active” UFW label alone does not prove that its original IPv4 rules are in use while AnonSurf runs.

## Removing the package

Stop routing first, then remove only this project's packages:

```bash
anonsurf stop
sudo apt purge anonsurf-gui anonsurf-cli anonsurf
```

Do not run a blanket autoremove as part of this project's instructions. Shared dependencies may be used by other tools. Keep a verified backup/snapshot before network experiments. To inspect a failure, use `journalctl -u anonsurfd.service -b`; review logs before sharing because they may contain network details.

## About links and browser access

**Project** and **See license notes** open the repository and license details. Sign in to GitHub to submit an issue. **Donate** opens PayPal.

The app uses the desktop's default browser. A rejected launch request now shows
a selectable address to copy. An accepted request does not verify that a page
loaded or that your browser is signed in.

![About / Acerca de](../images/about.png)

About dialog rendered from the final 6.0.1 QML in an offscreen test; this image does not demonstrate browser or network access.

## Recovery at the next boot

The package enables `anonsurf-recovery.service` through a distribution preset so an interrupted session can restore saved network state on the next boot. This is separate from the optional **System startup** control: Tor routing remains disabled at boot unless you enable it. Earlier administrator presets and explicit masks take precedence. Do not mask the recovery helper if you rely on automatic restoration.
