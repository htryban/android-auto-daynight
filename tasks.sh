#!/system/bin/sh
# Stops Android Auto's settings page from popping up on car connection.
# Cause: WirelessStartupActivity launches into the gearhead task; if a settings page was left in that
# task, it is resumed (brought to front) when the startup activity finishes.
MODDIR=${0%/*}
PKG=com.google.android.projection.gearhead
LOG=$MODDIR/watcher.log
log() { echo "$(date '+%F %T') [tasks] $*" >> "$LOG"; }
. "$MODDIR/config.sh"

gh_settings_task() {   # prints "<taskId> <visible>" of a gearhead root task holding the settings page
  dumpsys activity activities 2>/dev/null | awk -v pkg="A=[0-9]+:$PKG" '
    /\* Task\{/ { tid=""; if ($0 ~ pkg) { match($0, /#[0-9]+/); tid=substr($0, RSTART+1, RLENGTH-1);
                  vis = ($0 ~ /visible=true/) ? "visible" : "hidden" } }
    tid != "" && /Hist .*Material3SettingsActivity/ { print tid, vis; exit }'
}

log "start (TASK_CLEANUP=$TASK_CLEANUP)"
startup_end=0
logcat -b events -v brief -T 1 -s screen_toggled wm_finish_activity wm_set_resumed_activity 2>/dev/null |
while IFS= read -r line; do
  [ "$TASK_CLEANUP" = 1 ] || continue
  case "$line" in
    *screen_toggled*": 0")
      set -- $(gh_settings_task)
      if [ -n "$1" ] && [ "$2" = hidden ]; then
        am stack remove "$1" >/dev/null 2>&1 && log "screen off: closed background AA settings (task $1)"
      fi ;;
    *wm_finish_activity*WirelessStartupActivity*)
      startup_end=$(date +%s) ;;
    *wm_set_resumed_activity*Material3SettingsActivity*resumeTopActivity*)
      now=$(date +%s)
      if [ $((now - startup_end)) -le 3 ]; then
        set -- $(gh_settings_task)
        [ -n "$1" ] && am stack remove "$1" >/dev/null 2>&1 && log "AA connect brought settings to front: closed it (task $1)"
      fi ;;
  esac
done
