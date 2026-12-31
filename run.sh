#!/usr/bin/env bash
# Start the hyprk session from this checkout: Hyprland with config/hypr/hyprland.lua and the
# Quickshell shell (menu bar, Dock, Spotlight, ...). Logs go to $XDG_STATE_HOME/hyprk/run-*.log.
# Extra arguments go to Hyprland. HYPRK_NO_SHELL=1 starts Hyprland alone.
set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export HYPRK_ROOT="$here"
export HYPRK_MUTE="${HYPRK_MUTE:-1}"

statedir=${XDG_STATE_HOME:-$HOME/.local/state}/hyprk
mkdir -p "$statedir"
log="$statedir/run-$(date +%H%M%S).log"

# Own session: the session stays up after this script exits.
setsid nohup "$HYPRK_ROOT/config/hypr/start.sh" "$@" >>"$log" 2>&1 </dev/null &
pid=$!
echo "hyprk: Hyprland pid $pid, log $log"
