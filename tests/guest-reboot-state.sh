#!/usr/bin/env bash
# State checks for real reboot tests in the dedicated disposable QA VM.
# Start AnonSurf and trigger the selected reboot separately, after prepare.
set -Eeuo pipefail
export LC_ALL=C
[[ ${ANONSURF_QA_DISPOSABLE:-0} == 1 ]] || { echo 'Disposable QA guest required'; exit 2; }
(( EUID == 0 )) || { echo 'Guest root required'; exit 2; }
systemd-detect-virt --vm --quiet || { echo 'VM required'; exit 2; }
case "${1:-}" in
 prepare)
qa=/var/tmp/anonsurf-release-qa/evidence
mkdir -p "$qa"
! systemctl is-active --quiet anonsurfd.service
ufw --force enable >/dev/null
systemctl disable anonsurfd.service >/dev/null 2>&1 || true
mkdir -p "$qa/reboot-baseline"
cat /proc/sys/kernel/random/boot_id > "$qa/reboot-baseline/boot_id"
sha256sum /etc/tor/torrc /etc/ufw/user.rules /etc/ufw/user6.rules /etc/ufw/ufw.conf > "$qa/reboot-baseline/config.sha256"
cat /etc/resolv.conf > "$qa/reboot-baseline/resolv.conf"
ufw status verbose > "$qa/reboot-baseline/ufw.status"
for p in /proc/sys/net/ipv6/conf/*/disable_ipv6; do printf '%s=%s\n' "$p" "$(cat "$p")"; done > "$qa/reboot-baseline/ipv6"
systemctl is-enabled anonsurfd.service || true

 ;;
 check)
qa=/var/tmp/anonsurf-release-qa/evidence
boot_state=$(timeout 45 systemctl is-system-running --wait || true)
case "$boot_state" in running|degraded) ;; *) echo "BOOT_NOT_SETTLED=$boot_state"; exit 2;; esac
old=$(cat "$qa/reboot-baseline/boot_id")
new=$(cat /proc/sys/kernel/random/boot_id)
[[ $old != "$new" ]]
printf 'BOOT_CHANGED %s -> %s\n' "$old" "$new"
! systemctl is-active --quiet anonsurfd.service
systemctl is-active --quiet anonsurf-recovery.service
(cd / && sha256sum -c "$qa/reboot-baseline/config.sha256")
cmp /etc/resolv.conf "$qa/reboot-baseline/resolv.conf"
ufw status verbose > "$qa/after-reboot-ufw.status"
cmp "$qa/reboot-baseline/ufw.status" "$qa/after-reboot-ufw.status"
for p in /proc/sys/net/ipv6/conf/*/disable_ipv6; do printf '%s=%s\n' "$p" "$(cat "$p")"; done > "$qa/after-reboot-ipv6"
cmp "$qa/reboot-baseline/ipv6" "$qa/after-reboot-ipv6"
! iptables-save | grep -E -- '--to-ports? (9040|53)'
! test -e /var/lib/anonsurf/torrc.backup
! test -e /var/lib/anonsurf/dns.changed
runuser -u kali -- env -u ALL_PROXY -u HTTPS_PROXY -u HTTP_PROXY -u all_proxy -u https_proxy -u http_proxy curl --noproxy '*' -4 -fsS --connect-timeout 15 --max-time 30 --retry 3 --retry-all-errors --retry-delay 2 https://check.torproject.org/api/ip > "$qa/after-reboot-ip.json"
python3 - "$qa/after-reboot-ip.json" <<'PY'
import json,sys
assert json.load(open(sys.argv[1]))['IsTor'] is False
print('PASS: ordinary user HTTPS is clearnet after recovery')
PY
anonsurf status --json
journalctl -b -u anonsurf-recovery.service --no-pager
printf 'PASS: new boot, recovery service, DNS, Tor config, IPv6, UFW and no Tor redirects\n'

 ;;
 *) echo "Usage: $0 prepare|check"; exit 2;;
esac
