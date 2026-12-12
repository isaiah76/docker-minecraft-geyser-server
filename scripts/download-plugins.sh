#!/usr/bin/env bash

# downloads and auto updates geyser-spigot, floodgate, hurricane and geyser skin manager
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

PLUGIN_DIR="/data/plugins"
GEYSER_API="https://download.geysermc.org/v2/projects"
mkdir -p "$PLUGIN_DIR"

# fetch_plugin <jar> <url>: downloads only when the remote file is newer than the local jar
# (or always with FORCE_UPDATE). A failed download keeps the existing jar; it fails only when there is no jar yet.
fetch_plugin() {
  local name="$1" url="$2" jar="$PLUGIN_DIR/$1" cond=()
  if [ -f "$jar" ] && ! is_true "${FORCE_UPDATE:-false}"; then
    cond=(-z "$jar")
  fi
  rm -f "$jar.tmp"
  if [ -n "$url" ] && curl -fsSL --retry 3 -R "${cond[@]}" -H "User-Agent: $UA" -o "$jar.tmp" "$url"; then
    if [ -f "$jar.tmp" ]; then
      mv "$jar.tmp" "$jar"
      echo "$name installed/updated."
    else
      echo "$name is up to date."
    fi
    return 0
  fi
  rm -f "$jar.tmp"
  if [ -f "$jar" ]; then
    echo "WARN: Could not update $name, keeping the existing jar." >&2
    return 0
  fi
  echo "ERROR: Could not download $name." >&2
  return 1
}

if is_true "${GEYSER_ENABLED:-true}"; then
  fetch_plugin Geyser-Spigot.jar "$GEYSER_API/geyser/versions/latest/builds/latest/downloads/spigot"
fi

if is_true "${FLOODGATE_ENABLED:-true}"; then
  fetch_plugin floodgate-spigot.jar "$GEYSER_API/floodgate/versions/latest/builds/latest/downloads/spigot"
fi

if is_true "${HURRICANE_ENABLED:-true}"; then
  fetch_plugin Hurricane.jar "$GEYSER_API/hurricane/versions/latest/builds/latest/downloads/spigot"
fi

# best-effort: only published as GitHub release assets
if is_true "${SKIN_MANAGER_ENABLED:-true}"; then
  url=$(curl -fsSL --retry 3 -H "User-Agent: $UA" -H "Accept: application/vnd.github+json" "https://api.github.com/repos/Camotoy/GeyserSkinManager/releases/latest" |
    jq -r '.assets[] | select(.name | test("spigot.*\\.jar$"; "i")) | .browser_download_url' | head -n1) || url=""
  [ "$url" = "null" ] && url=""
  fetch_plugin GeyserSkinManager-Spigot.jar "$url" || echo "WARN: Continuing without GeyserSkinManager." >&2
fi
