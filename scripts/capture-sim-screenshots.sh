#!/usr/bin/env bash
# Build Hybrid Trainer for the iOS Simulator and capture the redesign's main screens.
# No signing, no EAS, no TestFlight. Intended for GitHub-hosted macOS runners.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${OUT:-$ROOT/screenshot-out}"
SCHEME="${SCHEME:-HyroxAllInOneCoach}"
PROJECT="${PROJECT:-HyroxAllInOneCoach.xcodeproj}"
BUNDLE_ID="${BUNDLE_ID:-com.superapp.hyroxallinonecoachyzr40}"
DERIVED="${DERIVED_DATA:-$ROOT/ios/DerivedData-shots}"
mkdir -p "$OUT"
xcodebuild -version | tee "$OUT/xcode-version.txt"

pick_udid() {
  xcrun simctl list devices available -j | python3 -c '
import json, sys
data = json.load(sys.stdin)["devices"]
rows = []
for runtime, devices in data.items():
    if "iOS" not in runtime:
        continue
    for device in devices:
        if device.get("isAvailable") is False:
            continue
        rows.append((runtime, device["name"], device["udid"]))
pref = ["iPhone 16 Pro", "iPhone 15 Pro", "iPhone 16", "iPhone 15", "iPhone 17 Pro", "iPhone 17"]
rows.sort(key=lambda r: (pref.index(r[1]) if r[1] in pref else 99, r[0]))
if not rows:
    sys.exit("no available iPhone simulator")
runtime, name, udid = rows[0]
print(udid)
sys.stderr.write("simulator: %s (%s)\n" % (name, runtime))
'
}

UDID="$(pick_udid)"
echo "UDID=$UDID" | tee -a "$OUT/xcode-version.txt"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl ui "$UDID" appearance dark || true
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularMode active || true

echo "Building for simulator…"
set -o pipefail
xcodebuild build \
  -project "$ROOT/ios/$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -sdk iphonesimulator \
  -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath "$DERIVED" \
  CODE_SIGNING_ALLOWED=NO \
  | tee "$OUT/build.log" \
  | tail -n 30

APP="$(find "$DERIVED" -name "${SCHEME}.app" -type d | head -n 1)"
if [ -z "$APP" ]; then
  echo "Built app not found under $DERIVED" >&2
  tail -n 80 "$OUT/build.log" >&2
  exit 1
fi
echo "APP=$APP" | tee -a "$OUT/xcode-version.txt"

# name -> launch argument
SCREENS=(
  "01-onboarding-first:onboarding"
  "02-onboarding-question:onboarding-question"
  "03-paywall:paywall"
  "04-today:today"
  "05-plan:plan"
  "06-timer:timer"
  "07-stations:stations"
  "08-progress:progress"
  "09-profile:profile"
)

for entry in "${SCREENS[@]}"; do
  file="${entry%%:*}"
  screen="${entry##*:}"
  echo "=== capturing $file ($screen) ==="
  xcrun simctl uninstall "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
  xcrun simctl install "$UDID" "$APP"
  # Fresh install each time so ScreenshotLaunch can write a clean snapshot.
  xcrun simctl launch "$UDID" "$BUNDLE_ID" -UIScreenshot "$screen"
  # Let SwiftUI settle (launch screen, layout, paywall store refresh).
  sleep 6
  xcrun simctl io "$UDID" screenshot "$OUT/${file}.png"
  xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
  ls -la "$OUT/${file}.png"
done

echo "Captured:" | tee "$OUT/manifest.txt"
ls -la "$OUT"/*.png | tee -a "$OUT/manifest.txt"
