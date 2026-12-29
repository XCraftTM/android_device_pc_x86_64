#!/vendor/bin/sh
# pc-bind.sh SRC DST: asks init to bind SRC over DST (rootdir/pc-bind.rc). Under SELinux only init may mount over
# /vendor and /system files (system/sepolicy domain.te), so the scripts that lay a file over one of them
# (pc-drivers.sh, pc-camera.sh, pc-wifi-features.sh, pc-facetimehd.sh and the firmware scripts) ask init through
# vendor.pc.bind.src and vendor.pc.bind.dst, and init answers in vendor.pc.bind.done once it tried.
# One request at a time: the folder /dev/pc-bind/lock (pc-bind.rc makes /dev/pc-bind). Exits 0 when DST is a mount
# point afterwards.
src=$1
dst=$2
[ -n "$src" ] && [ -n "$dst" ] || exit 1
lock=/dev/pc-bind/lock
tries=0
until mkdir "$lock" 2>/dev/null; do
    tries=$((tries + 1))
    # A holder that died leaves the lock behind: after 10 s it is taken over.
    [ $tries -ge 100 ] && break
    sleep 0.1
done
setprop vendor.pc.bind.done ""
setprop vendor.pc.bind.src "$src"
setprop vendor.pc.bind.dst "$dst"
tries=0
while [ "$(getprop vendor.pc.bind.done)" != "$dst" ] && [ $tries -lt 100 ]; do
    tries=$((tries + 1))
    sleep 0.1
done
rmdir "$lock" 2>/dev/null
grep -q " $dst " /proc/mounts
