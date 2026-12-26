#!/bin/sh
# Package the module zip: ./build.sh  ->  android-auto-daynight-<version>.zip
set -e
cd "$(dirname "$0")"
VER=$(sed -n 's/^version=//p' module.prop)
OUT="android-auto-daynight-$VER.zip"
rm -f "$OUT"
zip -r -X "$OUT" module.prop icon.png config.sh customize.sh service.sh watcher.sh tasks.sh sun.awk action.sh uninstall.sh META-INF >/dev/null
echo "$OUT"
