#!/usr/bin/env bash
# https://docs.papermc.io/paper/aikars-flags/)
# Usage: mapfile -t JVM_FLAGS < <(/usr/local/bin/aikar-flags.sh)

set -euo pipefail

MEM="${MEMORY:-4G}"

case "$MEM" in
*[gG]) mb=$((${MEM%[gG]} * 1024)) ;;
*[mM]) mb=${MEM%[mM]} ;;
*) mb=0 ;;
esac

# Aikar: heaps over 12G use larger young gen and regions
if [ "$mb" -gt 12288 ]; then
  new=40 max_new=50 region=16M reserve=15 ihop=20
else
  new=30 max_new=40 region=8M reserve=20 ihop=15
fi

cat <<FLAGS
-Xms${MEM}
-Xmx${MEM}
-XX:+UseG1GC
-XX:+ParallelRefProcEnabled
-XX:MaxGCPauseMillis=200
-XX:+UnlockExperimentalVMOptions
-XX:+DisableExplicitGC
-XX:+AlwaysPreTouch
-XX:G1NewSizePercent=${new}
-XX:G1MaxNewSizePercent=${max_new}
-XX:G1HeapRegionSize=${region}
-XX:G1ReservePercent=${reserve}
-XX:G1HeapWastePercent=5
-XX:G1MixedGCCountTarget=4
-XX:InitiatingHeapOccupancyPercent=${ihop}
-XX:G1MixedGCLiveThresholdPercent=90
-XX:G1RSetUpdatingPauseTimePercent=5
-XX:SurvivorRatio=32
-XX:+PerfDisableSharedMem
-XX:MaxTenuringThreshold=1
-Dusing.aikars.flags=https://mcflags.emc.gs
-Daikars.new.flags=true
FLAGS
