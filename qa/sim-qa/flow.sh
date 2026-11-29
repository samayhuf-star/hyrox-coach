#!/usr/bin/env bash
# Hybrid Trainer (hyrox-coach) sim-qa (test-only): screenshot every onboarding
# screen, the full-screen paywall after "Let's train", then the main tabs.
# Driven by AI-Samay/sim-qa-runner native-sim-qa.yml. No EAS, signing, or ASC writes.
set -uo pipefail
: "${UDID:?}" "${BUNDLE_ID:?}" "${DERIVED_DATA:?}" "${OUT:?}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
mkdir -p "$OUT/maestro"
RES="$OUT/results.txt"; : > "$RES"; touch "$OUT/.start"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b

APP="$(find "$DERIVED_DATA/Build/Products" -maxdepth 3 -path '*iphonesimulator/*.app' ! -name '*-Runner.app' ! -name '*Tests*.app' | head -n1)"
[ -n "$APP" ] || { echo "FAIL no .app" | tee -a "$RES"; exit 1; }
echo "app: $APP" | tee -a "$RES"
xcrun simctl install "$UDID" "$APP"

if ! command -v maestro >/dev/null 2>&1; then
  curl -Ls "https://get.maestro.mobile.dev" | bash
  export PATH="$HOME/.maestro/bin:$PATH"
fi

shot() { xcrun simctl io "$UDID" screenshot "$OUT/$1.png" >/dev/null && echo "screenshot $1" | tee -a "$RES"; }

step() {
  local name="$1" f="$OUT/maestro/$1.yaml"
  { echo "appId: $BUNDLE_ID"; echo "---"; cat; } > "$f"
  if maestro test --debug-output "$OUT/maestro/$name" "$f" > "$OUT/maestro/$name.log" 2>&1; then
    echo "PASS $name" | tee -a "$RES"
  else
    echo "FAIL $name" | tee -a "$RES"; tail -n 20 "$OUT/maestro/$name.log" || true
  fi
  sleep 1
}

step 00_launch <<'Y'
- launchApp:
    clearState: true
- extendedWaitUntil:
    visible: "No account needed"
    timeout: 90000
Y
sleep 1; shot 01-onboarding-1

step 01_welcome <<'Y'
- tapOn: "Build my plan"
- extendedWaitUntil:
    visible: "Train like a hybrid athlete"
    timeout: 15000
Y
sleep 1; shot 02-onboarding-2

advance() {
  local n="$1" expect="$2" file
  file=$(printf "%02d" "$n")
  step "${file}_continue" <<Y
- tapOn: "Continue"
- extendedWaitUntil:
    visible: "$expect"
    timeout: 15000
Y
  sleep 1
  shot "${file}-onboarding-$n"
}

advance 3 "Start where you are"
advance 4 "What brings you here"
advance 5 "Find your rhythm"
advance 6 "Use what you have"
advance 7 "Pick your measurements"
advance 8 "Meet your coach"
advance 9 "Want a nudge on training days"

# Avoid the notification permission prompt.
step 09b_not_now <<'Y'
- tapOn: "Not now"
Y
sleep 1

advance 10 "Made for your momentum"

# Last CTA uses a typographic apostrophe in "Let's train".
step 11_lets_train <<'Y'
- tapOn: "Let.s train"
- extendedWaitUntil:
    visible: "Close"
    timeout: 30000
Y
sleep 2; shot paywall

step 12_close_paywall <<'Y'
- tapOn: "Close"
- extendedWaitUntil:
    visible: "Today"
    timeout: 20000
Y
sleep 1; shot main-home

step 13_plan <<'Y'
- tapOn: "Plan"
- waitForAnimationToEnd
Y
sleep 1; shot main-plan

step 14_coach <<'Y'
- tapOn: "Coach"
- waitForAnimationToEnd
Y
sleep 1; shot main-coach

step 15_close_coach <<'Y'
- runFlow:
    when:
      visible: "Close"
    commands:
      - tapOn: "Close"
- runFlow:
    when:
      visible: "Done"
    commands:
      - tapOn: "Done"
- extendedWaitUntil:
    visible: "Today"
    timeout: 20000
Y

step 16_progress <<'Y'
- tapOn: "Progress"
- waitForAnimationToEnd
Y
sleep 1; shot main-progress

step 17_prefs <<'Y'
- runFlow:
    when:
      visible: "Close"
    commands:
      - tapOn: "Close"
- runFlow:
    when:
      visible: "Done"
    commands:
      - tapOn: "Done"
- tapOn: "Today"
- waitForAnimationToEnd
- tapOn: "Training preferences"
- waitForAnimationToEnd
Y
sleep 1; shot main-preferences

{ echo "## Hybrid Trainer sim-qa"; echo; echo '```'; cat "$RES"; echo '```'; } > "$OUT/summary.md"
grep -q "^FAIL 00_launch" "$RES" && exit 1
exit 0
