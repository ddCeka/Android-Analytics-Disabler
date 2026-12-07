#!/system/bin/sh

if [ -x "$MODPATH/system/bin/dss" ]; then
    # Bypass first-run notice so dss executes cleanup immediately
    touch /data/.dss.init

    "$MODPATH/system/bin/dss" enable user >/dev/null 2>&1
    "$MODPATH/system/bin/dss" enable system >/dev/null 2>&1
fi

rm -f /data/.dss.init /data/.dss.autoboot /storage/emulated/0/Documents/dss/dss.log
