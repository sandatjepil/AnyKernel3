### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=sweet
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=sweet
device.name2=sweetin
supported.versions=11 - 15
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

### AnyKernel install
## boot files attributes
boot_attributes() {
set_perm_recursive 0 0 755 644 $RAMDISK/*;
set_perm_recursive 0 0 750 750 $RAMDISK/init* $RAMDISK/sbin;
} # end attributes

# boot shell variables
BLOCK=/dev/block/bootdevice/by-name/boot;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh;

# boot install
dump_boot; # use split_boot to skip ramdisk unpack, e.g. for devices with init_boot ramdisk

# Volume Key Selector for ZRAM Size Overriding
ui_print " "
ui_print "===== Set ZRAM size ====="

selection=0
ui_print " "
ui_print "=> volume + to cycle"
ui_print "=> volume - to select"
ui_print "=> timeout 10 seconds"
ui_print " "
ui_print "=> Default size: 2GB"
ui_print " "

time_start=$(date +%s)
timeout=10

while true; do
  keyevent=$(getevent -lc 1 2>/dev/null | grep "KEY_" | head -n 1 | awk '{print $3}')
  time_now=$(date +%s)
  time_elapsed=$((time_now - time_start))

  if [ "$time_elapsed" -ge "$timeout" ]; then
    ui_print "No input detected after 10 seconds, set to default size."
    patch_cmdline "zram.override" "zram.override=2"
    break
  fi

  case "$keyevent" in
  KEY_VOLUMEUP)
    selection=$(((selection % 4) + 1))
    case $selection in
      1) ui_print "=> 3 GB" ;;
      2) ui_print "=> 4 GB" ;;
      3) ui_print "=> 6 GB" ;;
      4) ui_print "=> 2 GB" ;;
    esac
    time_start=$(date +%s)
    sleep 1
  ;;
  KEY_VOLUMEDOWN)
    case $selection in
    1)
      ui_print "OK: 3 GB"
      patch_cmdline "zram.override" "zram.override=3"
    ;;
    2)
      ui_print "OK: 4 GB"
      patch_cmdline "zram.override" "zram.override=4"
    ;;
    3)
      ui_print "OK: 6 GB"
      patch_cmdline "zram.override" "zram.override=6"
    ;;
    4)
      ui_print "OK: 2 GB"
      patch_cmdline "zram.override" "zram.override=2"
    ;;
    esac
    break
  ;;
  esac
done

write_boot; # use flash_boot to skip ramdisk repack, e.g. for devices with init_boot ramdisk
## end boot install
