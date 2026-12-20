#!/usr/bin/env bash
# Network-changing integration test. Only run inside the dedicated disposable guest.
set -Eeuo pipefail
export LC_ALL=C
test_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ ${ANONSURF_QA_DISPOSABLE:-0} == 1 ]] || { echo 'Set ANONSURF_QA_DISPOSABLE=1 only in the disposable QA VM.'; exit 2; }
(( EUID == 0 )) || { echo 'Root required inside the guest.'; exit 2; }
systemd-detect-virt --vm --quiet || { echo 'Refusing to change a non-VM host.'; exit 2; }
! systemctl is-active --quiet anonsurfd.service || { echo 'Stop the existing session first.'; exit 2; }
qa=$(mktemp -d /tmp/anonsurf-network-test.XXXXXX)
chmod 700 "$qa"
trap 'rc=$?; trap - EXIT; anonsurf stop >/dev/null 2>&1 || true; /usr/lib/anonsurf/anondaemon stop >/dev/null 2>&1 || true; /usr/lib/anonsurf/anondaemon recover >/dev/null 2>&1 || true; systemctl stop anonsurf-qa-watchdog.timer 2>/dev/null || true; echo "TEST_EXIT=$rc"; exit "$rc"' EXIT
systemd-run --unit=anonsurf-qa-watchdog --on-active=10m /usr/bin/systemctl stop anonsurfd.service >/dev/null
snapshot() {
 local label=$1
 iptables-save | sed -E '/^#/d; s/\[[0-9]+:[0-9]+\]/[0:0]/g' | python3 "$test_dir/normalize-firewall.py" > "$qa/$label.ipv4"
 ip6tables-save | sed -E '/^#/d; s/\[[0-9]+:[0-9]+\]/[0:0]/g' | python3 "$test_dir/normalize-firewall.py" > "$qa/$label.ipv6"
 cat /etc/resolv.conf > "$qa/$label.dns"
 readlink /etc/resolv.conf > "$qa/$label.dns-link" || true
 for p in /proc/sys/net/ipv6/conf/*/disable_ipv6; do printf '%s=%s\n' "$p" "$(cat "$p")"; done > "$qa/$label.ipv6-state"
 sha256sum /etc/tor/torrc /etc/ufw/user.rules /etc/ufw/user6.rules /etc/ufw/ufw.conf > "$qa/$label.config"
 ufw status verbose > "$qa/$label.ufw"
}
assert_restored() {
 snapshot after
 for item in ipv4 ipv6 dns dns-link ipv6-state config ufw; do
  cmp "$qa/before.$item" "$qa/after.$item" || { echo "FAIL: restoration $item"; exit 1; }
 done
 echo 'PASS: firewall, DNS, IPv6, Tor and UFW restored'
}
assert_tor() {
 local passed=0
 for attempt in {1..8}; do
  if runuser -u anonsurf-build -- env -u ALL_PROXY -u HTTPS_PROXY -u HTTP_PROXY -u all_proxy -u https_proxy -u http_proxy curl --noproxy '*' -4 -fsS --connect-timeout 10 --max-time 20 https://check.torproject.org/api/ip > "$qa/ip.json" && python3 -c 'import json,sys; sys.exit(0 if json.load(open(sys.argv[1])).get("IsTor") is True else 1)' "$qa/ip.json"; then passed=1; break; fi
  sleep 3
 done
 (( passed == 1 )) || { echo 'FAIL: HTTPS request did not verify as Tor'; exit 1; }
 timeout 30 runuser -u anonsurf-build -- getent ahostsv4 example.com >/dev/null
 for p in /proc/sys/net/ipv6/conf/*/disable_ipv6; do [[ $(cat "$p") == 1 ]]; done
 if [[ -n ${ANONSURF_QA_CAPTURE_BIN:-} ]]; then
  runuser -u anonsurf-build -- env QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software ANONSURF_CAPTURE_PATH=/home/anonsurf-build/routed.png dbus-run-session -- "$ANONSURF_QA_CAPTURE_BIN" >/dev/null 2>&1
 fi
 echo 'PASS: unproxied user HTTPS exits through Tor, DNS works, IPv6 disabled'
}
for firewall in disabled enabled; do
 if [[ $firewall == enabled ]]; then ufw --force enable >/dev/null; else ufw --force disable >/dev/null; fi
 echo "CASE: UFW $firewall"
 snapshot before
 anonsurf start
 assert_tor
 if [[ $firewall == enabled ]]; then
  if iptables -S | grep -q -- '-j ufw-'; then echo 'FAIL: unexpected UFW rule composition'; exit 1; fi
  echo 'PASS: UFW replacement matches documented contract'
 fi
 anonsurf restart
 assert_tor
 anonsurf stop
 assert_restored
done
echo 'CASE: recovery of interrupted initialization (not a reboot test)'
snapshot before
/usr/lib/anonsurf/anondaemon start
# Model interrupted initialization: snapshots exist, but no active session marker.
# A real reboot also loses /run; that different path requires a separate test.
rm /run/anonsurf/active
systemctl stop tor@default.service
/usr/lib/anonsurf/anondaemon recover
assert_restored
! systemctl is-active --quiet anonsurfd.service
python3 -c 'import json,subprocess; assert json.loads(subprocess.check_output(["anonsurf","status","--json"]))["anonsurf_active"] is False'
echo 'PASS: all guest routing checks'
