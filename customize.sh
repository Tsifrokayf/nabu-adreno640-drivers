ui_print "===================================================="
ui_print " Xiaomi Pad 5 (nabu) Adreno 640 Hybrid Driver v2.1  "
ui_print " GLES v819.0.2 + OpenCL 3.0 + Turnip V32 Vulkan 1.4 "
ui_print " Universal: MIUI / HyperOS / LineageOS / AOSP       "
ui_print "===================================================="

SDK="${API:-$(getprop ro.build.version.sdk 2>/dev/null)}"
DEV="$(getprop ro.product.vendor.device 2>/dev/null)"
[ -z "$DEV" ] && DEV="$(getprop ro.product.device 2>/dev/null)"
ROM="$(getprop ro.build.display.id 2>/dev/null)"
ui_print "- Device: ${DEV:-unknown} | Android SDK: ${SDK:-unknown}"
ui_print "- ROM: ${ROM:-unknown}"

case "$DEV" in
  nabu*|elish*|enuma*) ;;
  *) ui_print "! Warning: built for Xiaomi Pad 5 (nabu / SM8150 Adreno 640)" ;;
esac

# Create EGL driver symlinks expected by Android graphics loader across all ROMs
ln -sf egl/libEGL_adreno.so "$MODPATH/system/vendor/lib64/libEGL_adreno.so"
ln -sf egl/libGLESv2_adreno.so "$MODPATH/system/vendor/lib64/libGLESv2_adreno.so"
ln -sf egl/libEGL_adreno.so "$MODPATH/system/vendor/lib/libEGL_adreno.so"
ln -sf egl/libGLESv2_adreno.so "$MODPATH/system/vendor/lib/libGLESv2_adreno.so"

# Keep native vendor libdmabufheap.so if the ROM already provides it (e.g. AOSP VNDK 33+),
# otherwise use the bundled copy (required on MIUI / HyperOS VNDK 30-32 vendors)
if [ -f /vendor/lib64/libdmabufheap.so ] && [ -f "$MODPATH/system/vendor/lib64/libdmabufheap.so" ]; then
  ui_print "- Native 64-bit libdmabufheap.so found, keeping ROM version"
  rm -f "$MODPATH/system/vendor/lib64/libdmabufheap.so"
fi
if [ -f /vendor/lib/libdmabufheap.so ] && [ -f "$MODPATH/system/vendor/lib/libdmabufheap.so" ]; then
  ui_print "- Native 32-bit libdmabufheap.so found, keeping ROM version"
  rm -f "$MODPATH/system/vendor/lib/libdmabufheap.so"
fi

# Adjust Vulkan feature XML manifests for older Android 11-12 ROMs if needed
if [ -n "$SDK" ] && [ "$SDK" -lt 33 ] 2>/dev/null; then
  rm -f "$MODPATH/system/vendor/etc/permissions/android.hardware.vulkan.version-1_4.xml"
fi

# Strict stock-matched SELinux contexts (KernelSU / Magisk / APatch)
set_perm_recursive "$MODPATH/system/vendor" 0 0 0755 0644 u:object_r:same_process_hal_file:s0
chcon u:object_r:vendor_file:s0 \
  "$MODPATH/system/vendor" \
  "$MODPATH/system/vendor/lib64" \
  "$MODPATH/system/vendor/lib" \
  "$MODPATH/system/vendor/etc" 2>/dev/null
chcon u:object_r:same_process_hal_file:s0 \
  "$MODPATH/system/vendor/lib64/egl" \
  "$MODPATH/system/vendor/lib/egl" 2>/dev/null
chcon u:object_r:vendor_hal_file:s0 \
  "$MODPATH/system/vendor/lib64/hw" \
  "$MODPATH/system/vendor/lib/hw" 2>/dev/null
chcon -R u:object_r:vendor_configs_file:s0 \
  "$MODPATH/system/vendor/etc/permissions" 2>/dev/null
chcon -h u:object_r:same_process_hal_file:s0 \
  "$MODPATH/system/vendor/lib64/libEGL_adreno.so" \
  "$MODPATH/system/vendor/lib64/libGLESv2_adreno.so" \
  "$MODPATH/system/vendor/lib/libEGL_adreno.so" \
  "$MODPATH/system/vendor/lib/libGLESv2_adreno.so" 2>/dev/null

ui_print "- Clearing stale GPU shader caches..."
find /data/user_de -type f -name "*shader*" -delete 2>/dev/null
find /data/data -path "*/code_cache/*" -type f -name "*shader*" -delete 2>/dev/null
rm -rf /data/misc/gpu/* /data/cache/*shader* 2>/dev/null
ui_print "- Done! Reboot to activate new GPU drivers."
