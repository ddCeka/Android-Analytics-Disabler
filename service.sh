#!/system/bin/sh

MODDIR=${0%/*}
AUTOBOOT_FLAG="/data/.dss.autoboot"
INIT_FLAG="/data/.dss.init"

[ -f "$AUTOBOOT_FLAG" ] || exit 0

while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

# Wait for emulated storage mount so user config lists can load
WAIT_CNT=0
while [ ! -d "/storage/emulated/0" ] && [ "$WAIT_CNT" -lt 15 ]; do
    sleep 2
    WAIT_CNT=$(( WAIT_CNT + 1 ))
done

if [ -x "$MODDIR/system/bin/dss" ]; then
    touch "$INIT_FLAG"
    "$MODDIR/system/bin/dss" disable user >/dev/null 2>&1
fi
