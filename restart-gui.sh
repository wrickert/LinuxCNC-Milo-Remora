#!/usr/bin/env bash
# restart-gui.sh — stop the running LinuxCNC session on Milo and start it again
# on the given ini, on the Pi's own screen (:0). Run ON the Pi (ssh is fine):
#   ./restart-gui.sh milo.ini            AXIS
#   ./restart-gui.sh milo-qtdragon.ini   QtDragon
# Refuses unless the machine is in E-stop or off, idle, with the spindle off.
#
# Why a script: a GUI stopped by a signal (qtvcp has no clean remote quit)
# makes the linuxcnc script open show_errors.tcl ("LinuxCNC terminated with an
# error") and wait on it forever, so that dialog has to be closed too.
set -u
C=/home/cnc/linuxcnc/configs/milo
INI=${1:?usage: restart-gui.sh <ini file in $C>}
[ -f "$C/$INI" ] || { echo "no such ini: $C/$INI"; exit 1; }
export DISPLAY=:0 XAUTHORITY=/home/cnc/.Xauthority

if pgrep -x milltask >/dev/null; then
    python3 - <<'EOF' || exit 1
import linuxcnc, sys
s = linuxcnc.stat(); s.poll()
if (s.task_state == linuxcnc.STATE_ON or s.interp_state != linuxcnc.INTERP_IDLE
        or s.spindle[0]['enabled']):
    print(f"refusing: task_state={s.task_state} interp_state={s.interp_state} "
          f"spindle_enabled={s.spindle[0]['enabled']} (E-stop or turn the machine off first)")
    sys.exit(1)
EOF
fi

LC=$(pgrep -x linuxcnc | head -1)
if [ -n "$LC" ]; then
    pgrep -x axis >/dev/null && axis-remote --quit
    for p in $(pgrep -x qtvcp); do kill -TERM "$p"; done
    for i in $(seq 1 30); do
        kill -0 "$LC" 2>/dev/null || break
        for w in $(ps -eo pid=,args= | awk '/show_errors\.tc[l]/ {print $1}'); do
            kill -TERM "$w"
        done
        sleep 1
    done
    kill -0 "$LC" 2>/dev/null && { echo "linuxcnc ($LC) did not exit"; exit 1; }
fi
for p in milltask rtapi_app mb2hal; do
    pgrep -x "$p" >/dev/null && { echo "leftover $p still running"; exit 1; }
done

cd "$C" && setsid -f linuxcnc "$C/$INI" > /tmp/linuxcnc-launch.log 2>&1 < /dev/null
echo "started $INI (log /tmp/linuxcnc-launch.log)"
