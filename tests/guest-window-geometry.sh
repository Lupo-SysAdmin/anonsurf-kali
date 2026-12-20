#!/usr/bin/env bash
# Read-only regression check in the disposable graphical guest after GUI launch.
set -Eeuo pipefail
export LC_ALL=C
[[ ${ANONSURF_QA_DISPOSABLE:-0} == 1 ]] || { echo 'Disposable QA guest required'; exit 2; }
systemd-detect-virt --vm --quiet || { echo 'VM required'; exit 2; }
for attempt in {1..20}; do
 geometry=$(xwininfo -name 'AnonSurf for Kali' 2>/dev/null || true)
 height=$(awk '/^[[:space:]]*Height:/ {print $2}' <<< "$geometry")
 hints=$(xprop -name 'AnonSurf for Kali' WM_NORMAL_HINTS 2>/dev/null || true)
 maximum=$(awk '/program specified maximum size:/ {print $NF}' <<< "$hints")
 if [[ ${height:-0} -gt 240 && $height == "$maximum" ]]; then
  printf 'PASS: initial GUI height %s matches the measured content height\n' "$height"
  exit 0
 fi
 sleep 0.5
done
printf 'FAIL: window height=%s, measured content height=%s\n' "${height:-missing}" "${maximum:-missing}"
exit 1
