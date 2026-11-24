SKIPUNZIP=0
OLD=/data/adb/modules/android-auto-daynight/config.sh
LEGACY=/data/adb/modules/aa_daynight   # pre-release module ID
[ -f "$OLD" ] || OLD=$LEGACY/config.sh

if [ -f "$OLD" ]; then
  ui_print "- Keeping existing config.sh"
  NEW="$MODPATH/config.sh.new"
  mv -f "$MODPATH/config.sh" "$NEW"
  cp -f "$OLD" "$MODPATH/config.sh"
  # Add settings introduced since that config was written
  for key in $(sed -n 's/^\([A-Z_]*\)=.*/\1/p' "$NEW"); do
    grep -q "^$key=" "$MODPATH/config.sh" && continue
    ui_print "  Adding new setting $key"
    { echo; awk -v k="$key" '/^#/{c=c $0 "\n"; next} index($0, k "=")==1{printf "%s%s\n", c, $0} {c=""}' "$NEW"; } >> "$MODPATH/config.sh"
  done
  rm -f "$NEW"
fi
[ -s "$LEGACY/location" ] && cp -f "$LEGACY/location" "$MODPATH/location"

if [ -d "$LEGACY" ] || [ -d /data/adb/modules_update/aa_daynight ]; then
  ui_print "- Replacing old module aa_daynight (removed on reboot)"
  [ -d "$LEGACY" ] && touch "$LEGACY/remove"
  rm -rf /data/adb/modules_update/aa_daynight
fi

pm list packages 2>/dev/null | grep -q '^package:com.google.android.projection.gearhead$' || \
  ui_print "! Android Auto (com.google.android.projection.gearhead) is not installed"
dumpsys location 2>/dev/null | grep -qE 'Location\[(fused|network|gps) ' || \
  ui_print "! No location fix yet: sun times start once the phone has one"

for f in service.sh watcher.sh tasks.sh action.sh uninstall.sh; do
  set_perm "$MODPATH/$f" 0 0 0755
done
