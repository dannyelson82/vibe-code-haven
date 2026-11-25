#!/bin/sh
# Static checks that run anywhere (no Docker needed).
set -eu
cd "$(dirname "$0")/.."
fail=0
for f in rootfs/usr/local/bin/* scripts/*.sh; do
  bash -n "$f" || { echo "syntax error: $f"; fail=1; }
  head -1 "$f" | grep -q '^#!' || { echo "no #! line: $f"; fail=1; }
done
python3 -m json.tool rootfs/etc/vibe/claude-settings.json >/dev/null || fail=1
python3 - <<'PY' || fail=1
import configparser, sys
c = configparser.ConfigParser(interpolation=None)
c.read("rootfs/etc/supervisor/supervisord.conf")
progs = [s for s in c.sections() if s.startswith("program:")]
for p in progs:
    if c[p].get("user") != "claude":
        sys.exit(f"{p} must run as claude")
print(f"supervisor: {len(progs)} programs, all as claude")
PY
python3 - <<'PY' || fail=1
import re, sys
y = open(".github/workflows/image.yml").read()
for line in re.findall(r"uses:\s*(\S+)", y):
    if not re.search(r"@[0-9a-f]{40}$", line):
        sys.exit(f"action not pinned to a commit: {line}")
print("workflow: every action pinned")
PY
grep -rn -E '\b(10|192\.168|172\.(1[6-9]|2[0-9]|3[01]))\.[0-9]+\.[0-9]+\b|ts\.net' --exclude-dir=.git . | grep -v 'scripts/check.sh' && { echo "private address in a tracked file"; fail=1; } || true
command -v shellcheck >/dev/null && shellcheck -S warning rootfs/usr/local/bin/* scripts/*.sh
command -v hadolint >/dev/null && hadolint Dockerfile
[ "$fail" = 0 ] && echo "checks passed"
exit "$fail"
