#!/system/bin/sh
MODDIR=${0%/*}
PIDF="$MODDIR/watcher.pid"
stop() {
  [ -f "$PIDF" ] && for p in $(cat "$PIDF"); do pkill -9 -P "$p" 2>/dev/null; kill -9 "$p" 2>/dev/null; done
  for s in watcher.sh tasks.sh; do
    for w in $(pgrep -f "$MODDIR/$s"); do
      pkill -9 -P "$w" 2>/dev/null; kill -9 "$w" 2>/dev/null
    done
  done
  rm -f "$PIDF"
}
case "$1" in
  stop) stop; exit 0 ;;
  restart) stop ;;
  *) until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 5; done ;;
esac
: > "$PIDF"
for s in watcher.sh tasks.sh; do
  ( while true; do sh "$MODDIR/$s"; sleep 5; done ) >/dev/null 2>&1 &
  echo $! >> "$PIDF"
done
