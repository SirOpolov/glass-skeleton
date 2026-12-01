#!/usr/bin/env bash
set -euo pipefail

find_device() {
    xcrun simctl list devices available | grep -E '^\s+iPhone [0-9]+ \(' | tail -1 | grep -oE '[0-9A-F]{8}-[0-9A-F-]{27}' || true
}

id=""
for attempt in $(seq 1 30); do
    id=$(find_device)
    [ -n "$id" ] && break
    echo "Waiting for simulators ($attempt)"
    sleep 10
done

if [ -z "$id" ]; then
    runtime=$(xcrun simctl list runtimes available | grep -oE 'com\.apple\.CoreSimulator\.SimRuntime\.iOS-[0-9-]+' | tail -1)
    type=$(xcrun simctl list devicetypes | grep -oE 'com\.apple\.CoreSimulator\.SimDeviceType\.iPhone-[0-9]+' | tail -1)
    id=$(xcrun simctl create "CI iPhone" "$type" "$runtime")
fi

xcrun simctl boot "$id" 2>/dev/null || true
echo "Simulator $id"
echo "SIMULATOR=platform=iOS Simulator,id=$id" >> "$GITHUB_ENV"
