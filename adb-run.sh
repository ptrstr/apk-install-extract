#!/usr/bin/env bash
pkg=$(aapt dump badging "$1" | awk -F" " '/package/ {print $2}' | awk -F"'" '/name=/ {print $2}')
ver=$(aapt dump badging "$1" | awk -F " " '/package/ {print $4}' | awk -F "'" '/versionName=/ {print $2}')
act=$(aapt dump badging "$1" | awk -F" " '/launchable-activity/ {print $2}' | awk -F"'" '/name=/ {print $2}')
echo "Running package: $pkg ver: $ver with activity: $act"
if [ -n "$act" ]; then
  adb shell am start -n "$pkg/$act"
else
  # some APKs (e.g. Facebook) don't advertise a launchable activity in badging
  echo "No launchable activity found, launching monkey"
  adb shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1
fi

# give the app a moment to start and write its data
for i in $(seq 1 30); do
  if adb shell pidof "$pkg" >/dev/null 2>&1; then
    echo "Process $pkg is running"
    sleep 10
    break
  fi
  sleep 2
done
