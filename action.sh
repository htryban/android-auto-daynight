#!/system/bin/sh
# Action button: show status and restart the watchers.
MODDIR=${0%/*}
. "$MODDIR/config.sh"
PREF=/data/data/com.google.android.projection.gearhead/shared_prefs/carservice.xml
CUR=$(sed -n 's#.*name="car_day_night_mode">\([a-z]*\)<.*#\1#p' "$PREF" 2>/dev/null)
echo "- Enabled: $ENABLED   Force: ${FORCE:-no (follow the sun)}"
echo "- Android Auto day/night now: ${CUR:-car (default)}"
if [ -s "$MODDIR/location" ]; then
  set -- $(cat "$MODDIR/location")
  set -- $(awk -v lat="$1" -v lon="$2" -v now="$(date +%s)" -f "$MODDIR/sun.awk")
  echo "- Sun says: $1 (sunrise $(date -d @$2 +%H:%M), sunset $(date -d @$3 +%H:%M))"
  echo "- Next change: $(date -d @$4 '+%a %H:%M')"
else
  echo "- No location cached yet"
fi
echo "- Settings pop-up fix: $TASK_CLEANUP"
echo "- Restarting watchers..."
sh "$MODDIR/service.sh" restart
sleep 2
echo "- Recent log:"
tail -n 8 "$MODDIR/watcher.log" 2>/dev/null
