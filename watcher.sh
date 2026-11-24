#!/system/bin/sh
# Sets Android Auto's car_day_night_mode from local sunrise/sunset (independent of the phone theme).
MODDIR=${0%/*}
PKG=com.google.android.projection.gearhead
PREF=/data/data/$PKG/shared_prefs/carservice.xml
SVC=$PKG/com.google.android.apps.auto.carservice.service.impl.GearheadCarStartupService
LOG=$MODDIR/watcher.log
LOCF=$MODDIR/location   # cached "lat lon"

log() {
  echo "$(date '+%F %T') $*" >> "$LOG"
  [ "$(wc -c < "$LOG")" -gt 200000 ] && { tail -n 500 "$LOG" > "$LOG.tmp"; mv "$LOG.tmp" "$LOG"; }
}
. "$MODDIR/config.sh"

if [ "$VERBOSE_AA_LOGS" = 1 ]; then
  for t in GH.DayNightPref GH.DayNightSettingMgr GH.DayNightModeScreen GH.CarSensorReader GH.CarThemeVersionLD CAR.SENSOR; do
    setprop log.tag.$t VERBOSE
  done
fi

refresh_location() {
  ll=$(dumpsys location 2>/dev/null | grep -m1 -oE 'Location\[(fused|network|gps) -?[0-9.]+,-?[0-9.]+' | sed -E 's/.* //; s/,/ /')
  if [ -n "$ll" ]; then
    # round to 2 decimals (~1 km): plenty for sun times
    echo "$ll" | awk '{printf "%.2f %.2f\n", $1, $2}' > "$LOCF"
  elif [ ! -s "$LOCF" ]; then
    log "no location available and no cache; retrying later"; return 1
  fi
  return 0
}
sun_state() {   # -> "state rise set next"
  set -- $(cat "$LOCF")
  awk -v lat="$1" -v lon="$2" -v now="$(date +%s)" -f "$MODDIR/sun.awk"
}
current() { sed -n 's#.*name="car_day_night_mode">\([a-z]*\)<.*#\1#p' "$PREF" 2>/dev/null; }
projecting() { dumpsys activity service $SVC 2>/dev/null | grep -q "connected in service:true"; }
write_pref() {
  v=$1; tmp=/data/local/tmp/aa_daynight_carservice.xml
  if grep -q 'name="car_day_night_mode"' "$PREF"; then
    sed "s#name=\"car_day_night_mode\">[a-z]*<#name=\"car_day_night_mode\">$v<#" "$PREF" > $tmp
  else
    sed "s#</map>#    <string name=\"car_day_night_mode\">$v</string>\n</map>#" "$PREF" > $tmp
  fi
  grep -q "car_day_night_mode\">$v<" $tmp || { rm -f $tmp; return 1; }
  cat $tmp > "$PREF"   # in place: keeps owner, mode and SELinux label
  rm -f $tmp
}
apply() {   # $1 = wanted value; returns 0 when done, 1 when it must retry later
  want=$1; have=$(current)
  [ "$want" = "$have" ] && return 0
  if projecting; then
    [ "$pending" != "$want" ] && log "want=$want have=$have but Android Auto is connected; waiting for disconnect"
    pending=$want; return 1
  fi
  for i in 1 2 3; do
    write_pref "$want" || { log "write failed"; return 1; }
    p=$(pidof $PKG:car); [ -n "$p" ] && kill -9 $p
    sleep 5
    if [ "$(current)" = "$want" ]; then
      log "set car_day_night_mode: ${have:-unset} -> $want"; pending=""; return 0
    fi
    log "value reverted (attempt $i), retrying"
  done
  return 1
}

log "watcher start (ENABLED=$ENABLED FORCE='$FORCE')"
refresh_location
pending=""; last_state=""
while :; do
  . "$MODDIR/config.sh"
  nap=$MAX_SLEEP
  if [ "$ENABLED" = 1 ] && [ -f "$PREF" ] && [ -s "$LOCF" ]; then
    set -- $(sun_state); state=$1; next=$4
    if [ "$state" != "$last_state" ]; then
      # day/night flipped (or first run): refresh location once and recompute
      [ -n "$last_state" ] && refresh_location && set -- $(sun_state) && state=$1 && next=$4
      log "now $state; sunrise $(date -d @$2 +%H:%M) sunset $(date -d @$3 +%H:%M); next change $(date -d @$next '+%m-%d %H:%M')"
      last_state=$state
    fi
    want=${FORCE:-$state}
    apply "$want" || nap=$PENDING_RETRY
    left=$(( next - $(date +%s) + 5 ))
    [ "$left" -lt "$nap" ] && nap=$left
    [ "$nap" -lt 5 ] && nap=5
  elif [ ! -s "$LOCF" ]; then
    refresh_location
  fi
  sleep "$nap"
done
