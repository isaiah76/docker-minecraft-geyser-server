#!/usr/bin/env bash
# Self-checks for the pure-logic parts of scripts/. Run: bash tests/scripts.sh
set -euo pipefail
cd "$(dirname "$0")/../scripts"
source ./common.sh

fail() { echo "FAIL: $*" >&2; exit 1; }

for v in true TRUE yes 1; do is_true "$v" || fail "is_true $v"; done
for v in false no 0 "" truex; do ! is_true "$v" || fail "is_true '$v' should be false"; done

[ "$(required_java_for_mc_version 1.16.5)" = 16 ] || fail "java for 1.16.5"
[ "$(required_java_for_mc_version 1.20.4)" = 17 ] || fail "java for 1.20.4"
[ "$(required_java_for_mc_version 1.20.5)" = 21 ] || fail "java for 1.20.5"
[ "$(required_java_for_mc_version 1.21.10)" = 21 ] || fail "java for 1.21.10"
[ "$(required_java_for_mc_version 26.3)" = 25 ] || fail "java for 26.3"

MEMORY=4G ./aikar-flags.sh | grep -qx -- "-XX:G1HeapRegionSize=8M" || fail "aikar 4G"
MEMORY=12G ./aikar-flags.sh | grep -qx -- "-XX:G1HeapRegionSize=8M" || fail "aikar 12G"
MEMORY=16G ./aikar-flags.sh | grep -qx -- "-XX:G1HeapRegionSize=16M" || fail "aikar 16G"
MEMORY=16384M ./aikar-flags.sh | grep -qx -- "-XX:G1NewSizePercent=40" || fail "aikar 16384M"

echo "All script self-checks passed."
