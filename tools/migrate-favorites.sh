#!/bin/sh
# Copy launcher settings (favorites, grid columns, language, animation) from an
# upstream E-ink Minimal Launcher install into this fork. The preference file
# format and key names are the same, so the file is copied as is.
#
# Order matters:
#   1. adb install the fork APK, but do not open it or set it as home yet
#   2. run this script
#   3. set the fork as home, then uninstall the upstream launcher
#
# Needs root in `adb shell` for the write (AOSP-style `su 0`, as on a userdebug
# build). On Viwoods devices, run viwoods-unlock.sh first.
#
# Usage: tools/migrate-favorites.sh [-s serial] [old.package.name]
set -eu

NEW=io.github.drkm.einkminimal_viwoods
ADB="adb"
if [ "${1:-}" = "-s" ]; then ADB="adb -s $2"; shift 2; fi
OLD="${1:-}"

has_pkg() { $ADB shell pm path "$1" 2>/dev/null | grep -q '^package:'; }

if [ -z "$OLD" ]; then
  for p in com.palma.minimal.launcher io.github.bc1qwerty.minimal.launcher; do
    if has_pkg "$p"; then OLD=$p; break; fi
  done
fi
[ -n "$OLD" ] || { echo "No upstream launcher found. Pass its package name."; exit 1; }
has_pkg "$NEW" || { echo "$NEW is not installed. adb install the fork APK first."; exit 1; }

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT

# Debuggable upstream builds (v1.4.0 was one) can be read with run-as; otherwise use root.
if ! $ADB exec-out run-as "$OLD" cat shared_prefs/LauncherPrefs.xml > "$TMP" 2>/dev/null \
   || ! grep -q '<map' "$TMP"; then
  $ADB exec-out su 0 cat "/data/data/$OLD/shared_prefs/LauncherPrefs.xml" > "$TMP"
fi
grep -q '<map' "$TMP" || { echo "Could not read settings from $OLD."; exit 1; }
echo "Read settings from $OLD:"
cat "$TMP"

$ADB push "$TMP" /data/local/tmp/LauncherPrefs.xml >/dev/null
# Owner, mode and SELinux label are copied from the app's own data directory,
# so the app can read the file as if it had written it.
$ADB shell "su 0 sh -c '
  D=/data/data/$NEW
  U=\$(stat -c %u \$D)
  CTX=\$(ls -Zd \$D | cut -d\" \" -f1)
  am force-stop $NEW
  mkdir -p \$D/shared_prefs
  cp /data/local/tmp/LauncherPrefs.xml \$D/shared_prefs/LauncherPrefs.xml
  rm /data/local/tmp/LauncherPrefs.xml
  chown -R \$U:\$U \$D/shared_prefs
  chmod 771 \$D/shared_prefs
  chmod 660 \$D/shared_prefs/LauncherPrefs.xml
  chcon -R \$CTX \$D/shared_prefs
  ls -lZ \$D/shared_prefs
'"
echo "Copied to $NEW. Now set it as home:"
echo "  adb shell cmd package set-home-activity $NEW/io.github.bc1qwerty.minimal.launcher.MainActivity"
