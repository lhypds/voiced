#!/bin/zsh

# Build, install and start the app on a real iPhone.
#
#   ./restart.sh                     first connected/paired iPhone
#   ./restart.sh "Heyang's iPhone"   a specific device (name, identifier or UDID)
#
# Environment:
#   CONFIGURATION   Debug (default) or Release
#   DEVICE          same as the argument
#
# The iPhone must be paired, unlocked, and have Developer Mode enabled.

set -euo pipefail

HERE="${0:A:h}"
CONFIGURATION="${CONFIGURATION:-Debug}"
DEVICE="${1:-${DEVICE:-}}"

JSON="$(mktemp -t voiced-devices)"
trap 'rm -f "$JSON"' EXIT
xcrun devicectl list devices --json-output "$JSON" >/dev/null
# Prints "<identifier>\t<name>\t<reachable>" for the device asked for (by identifier, UDID or
# name), or with none asked for, for the paired iPhone or iPad to use: a reachable one first.
# Prints nothing when none matches.
FOUND="$(/usr/bin/python3 - "$JSON" "$DEVICE" <<'PY'
import json, sys
wanted = sys.argv[2].replace("’", "'")
devices = [
    d for d in json.load(open(sys.argv[1]))["result"]["devices"]
    # devicectl lists the simulators too (reality "simulated"); a device build cannot run there.
    if d.get("hardwareProperties", {}).get("reality") == "physical"
    and d.get("hardwareProperties", {}).get("deviceType") in ("iPhone", "iPad")
]
def name(d):
    return d.get("deviceProperties", {}).get("name", d["identifier"]).replace("’", "'")
if wanted:
    devices = [d for d in devices if wanted in (d["identifier"], d.get("hardwareProperties", {}).get("udid"), name(d))]
else:
    devices = [d for d in devices if d.get("connectionProperties", {}).get("pairingState") == "paired"]
# transportType (wired or localNetwork) is missing while the device cannot be reached; tunnelState
# is "disconnected" until a deploy opens a tunnel, so it says nothing.
reachable = lambda d: bool(d.get("connectionProperties", {}).get("transportType"))
devices.sort(key=lambda d: not reachable(d))
if devices:
    d = devices[0]
    print(d["identifier"], name(d), "yes" if reachable(d) else "no", sep="\t")
PY
)"

if [[ -z "$FOUND" ]]; then
    if [[ -n "$DEVICE" ]]; then
        print -u2 "No iPhone named $DEVICE is known to this Mac."
    else
        print -u2 "No paired iPhone found. Connect one, unlock it and trust this Mac."
    fi
    print -u2 "Known devices:"
    xcrun devicectl list devices >&2 || true
    exit 1
fi
IFS=$'\t' read -r DEVICE DEVICE_NAME REACHABLE <<<"$FOUND"
# devicectl would wait for an unreachable iPhone without end, so stop here, before building.
if [[ "$REACHABLE" != yes ]]; then
    print -u2 "$DEVICE_NAME is not connected. Connect it by USB (or put it on this Mac's Wi-Fi), unlock it, and try again."
    exit 1
fi

CONFIGURATION="$CONFIGURATION" "$HERE/build.sh" device

APP="$HERE/.build/device/Build/Products/$CONFIGURATION-iphoneos/Voiced.app"
BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP/Info.plist")"

print "Installing on $DEVICE_NAME..."
xcrun devicectl device install app --device "$DEVICE" "$APP"

print "Starting $BUNDLE_ID..."
xcrun devicectl device process launch --terminate-existing --device "$DEVICE" "$BUNDLE_ID"

print "Deployed Voiced to $DEVICE_NAME."
