#!/system/bin/sh
# Stop the watchers and hand day/night back to the car.
sh "${0%/*}/service.sh" stop
PREF=/data/data/com.google.android.projection.gearhead/shared_prefs/carservice.xml
TMP=/data/local/tmp/android-auto-daynight.xml
if [ -f "$PREF" ] && sed 's#name="car_day_night_mode">[a-z]*<#name="car_day_night_mode">car<#' "$PREF" > "$TMP"; then
  cat "$TMP" > "$PREF"
  pid=$(pidof com.google.android.projection.gearhead:car) && kill -9 $pid
fi
rm -f "$TMP"
