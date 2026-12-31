#!/usr/bin/env bash
# hyprk-login: start the installed hyprk session from a text console (tty).
#
#   hyprk-login
#
# Starts ~/.local/share/hyprk/bin/hyprk-session in its own session, waits
# until the hyprk shell (menu bar and Dock) is up, then stays until Hyprland
# exits. If hyprk is already running, it does nothing and exits 0.
set -u

RT=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
ROOT=${HYPRK_ROOT:-$HOME/.local/share/hyprk}
SESSION=$ROOT/bin/hyprk-session
LOG=$HOME/.local/share/hyprk-session/state/session.log

[ -x "$SESSION" ] || { echo "hyprk-login: $SESSION is missing; run packaging/install.sh first" >&2; exit 2; }

# A Hyprland whose config is inside the hyprk folder.
hyprk_pid() {
    local p
    for p in $(pgrep -x Hyprland 2>/dev/null); do
        if tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | grep -q "hyprk"; then echo "$p"; return 0; fi
    done
    return 1
}

HPID=$(hyprk_pid) || HPID=""
if [ -n "$HPID" ]; then
    echo "hyprk-login: hyprk is already running (pid $HPID)"
    exit 0
fi

# Remember the signature folders that exist now, so we can find the new one.
before=$(ls -d "$RT"/hypr/*/ 2>/dev/null | sort)

mkdir -p "$(dirname "$LOG")"
setsid nohup "$SESSION" >>"$LOG" 2>&1 </dev/null &
echo "hyprk-login: starting hyprk, log $LOG"

alive() { [ -n "$(hyprk_pid)" ]; }

# Wait for the new Hyprland instance socket (give it 2 s to exec before checking alive).
SIG=""
for i in $(seq 1 100); do
    for d in "$RT"/hypr/*/; do
        [ -d "$d" ] || continue
        [ -S "$d/.socket.sock" ] || continue
        grep -qxF "$d" <<<"$before" && continue
        SIG=$(basename "$d")
        break 2
    done
    [ $i -gt 10 ] && ! alive && break
    sleep 0.2
done
if [ -z "$SIG" ]; then
    echo "hyprk-login: Hyprland did not start; last log lines:" >&2
    tail -n 20 "$LOG" >&2
    exit 1
fi

# Wait for the hyprk shell layers (menu bar and Dock).
ok=0
for _ in $(seq 1 80); do
    alive || break
    l=$(HYPRLAND_INSTANCE_SIGNATURE=$SIG XDG_RUNTIME_DIR=$RT hyprctl layers 2>/dev/null)
    if grep -q hyprk-menubar <<<"$l" && grep -q hyprk-dock <<<"$l"; then ok=1; break; fi
    sleep 0.5
done
if [ "$ok" != 1 ]; then
    echo "hyprk-login: Hyprland started but the hyprk shell did not appear; log: $LOG" >&2
    exit 1
fi
echo "hyprk-login: hyprk is up. Exit with the logo menu > Log Out, or Super+Shift+Escape."

while alive; do sleep 1; done
echo "hyprk-login: hyprk closed"
