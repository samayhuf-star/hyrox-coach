# Tests

| Suite | What it covers | Command |
|---|---|---|
| Workout logic (33 tests) | Plan builder, session timer, pause/undo/skip, auto-pause, storage and recovery, rewards, insights, race workouts | `swift test` (Linux, Swift 6) |
| AI Coach function (32 tests) | Sign-in checks, input validation, credit reserve/refund, purchase sync incl. sandbox switch, Coach reference notes | `deno run --allow-env --allow-read cloud/tests/coach_test.ts` |

`Package.swift` exists only for the logic tests. It compiles `Models/` and two service files with
small stand-ins for UIKit and AudioToolbox (`LogicTests/Stubs`). The iOS app is still built from
`HyroxAllInOneCoach.xcodeproj`. The SwiftUI screens are not covered by these tests.

## Hybrid Plus plans

The paywall reads localized prices from the RevenueCat offering `hybrid_plus` (or the current offering when that one is empty). Product identifiers:

| Plan | Product ID | Fallback price | Trial |
|---|---|---|---|
| Weekly | `hybrid_plus_weekly` | $2.99/week | 7-day free trial |
| Monthly | `hybrid_plus_monthly` | $5.99/month | 7-day free trial |
| Yearly | `hybrid_plus_yearly` | $29.99/year | 7-day free trial |
| Lifetime | `hybrid_plus_lifetime` | $39.99 one-time | None |

Standard RevenueCat package identifiers (`$rc_weekly`, `$rc_monthly`, `$rc_annual`, `$rc_lifetime`) also map onto those plans. A new athlete sees this paywall after onboarding and can close it to use the free app.

## Push

OneSignal starts only when an App ID is present. `EXPO_PUBLIC_ONESIGNAL_APP_ID` wins when it is set; otherwise the app uses `OneSignalAppID` in Info.plist. A missing value or `PENDING` skips initialization. The checked-in App ID is `6ca84499-126b-422c-9694-197cf8bdde2d`. This app is native Swift, so there is no `app.json` or `eas.json`; the Info.plist value is the production fallback. The iOS SDK (`OneSignalFramework`) is used.

## Server switch

`COACH_ALLOW_SANDBOX_PURCHASES=true` on the `ai-coach` function credits sandbox credit-pack
purchases (TestFlight and App Review). Leave it unset to credit production purchases only.

`COACH_KEEP_AUTH_USER=true` makes "Delete account" erase the Coach data but keep the sign-in. Use it
only when the Supabase project's sign-ins are shared with another product.

## Database

`cloud/migrations/001_coach_backend.sql` creates the Coach tables and credit-ledger functions
(20 free replies a month, purchased credits, refunds, pending-reply recovery). It was written to
match the calls the edge function makes; the original database script was never in this repo.
