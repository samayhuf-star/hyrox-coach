# Redesign screenshots (to capture on a Mac)

These were not captured. The redesign was built on a Linux VM with no Xcode and no iOS Simulator,
so the app could not be run there. Capture these on a Mac and drop the PNGs into this folder.

**Setup:** iPhone 16 Pro simulator (6.3"), plus iPhone 16 Pro Max (6.9") for App Store sizes.
Use dark appearance unless the row says light. Seed a few saved sessions first, so Progress and Plan
have data. A quick way is to finish two or three short workouts.

| # | File name | Screen | How to get there |
|---|-----------|--------|------------------|
| 1 | `01-launch.png` | Launch screen (gold 8 on black) | Cold launch |
| 2 | `02-onboarding-level.png` | Onboarding question 1 with intro header | Fresh install |
| 3 | `03-onboarding-race.png` | Race question with date picker | Question 3, choose "I have a race date" |
| 4 | `04-onboarding-constraints.png` | Constraints (multi-select) | Question 9 |
| 5 | `05-paywall-onboarding.png` | Full-screen Hybrid Plus paywall, all four plans | After question 10 or Skip |
| 6 | `06-today.png` | Today dashboard: next session, week rings, up next | Today tab |
| 7 | `07-today-race-countdown.png` | Today header with race countdown pill | Set a race date in onboarding |
| 8 | `08-plan-week.png` | Six-week plan, current week, day detail | Plan tab, tap a planned day |
| 9 | `09-stations.png` | Stations library (run card plus 8 tiles) | Stations tab |
| 10 | `10-station-detail.png` | Station detail: demo, focus, pacing, substitutions | Stations, tap Sled push |
| 11 | `11-player-work.png` | Workout player, work step (huge target, next-up, controls) | Start any workout |
| 12 | `12-player-timed.png` | Workout player, timed step countdown | A timed step, such as a run interval |
| 13 | `13-player-rest.png` | Workout player, rest state (cool tint) | Reach a rest step |
| 14 | `14-player-paused.png` | Workout player, paused (neutral) | Tap Pause |
| 15 | `15-summary-recap.png` | Workout summary recap card with XP and Share | Finish a workout |
| 16 | `16-share-image.png` | The shared recap image | Summary, tap Share, then Save Image |
| 17 | `17-progress.png` | Progress: rings, block chart, mix, level, badges | Progress tab |
| 18 | `18-profile.png` | Profile: setup, membership, settings groups | Profile tab |
| 19 | `19-paywall-sheet.png` | Paywall as a sheet | Profile, tap Try Hybrid Plus |
| 20 | `20-today-light.png` | Today in light mode (contrast check) | Profile, set Appearance to Light |
| 21 | `21-player-light.png` | Player in light mode | Light mode, start a workout |
| 22 | `22-dynamic-type.png` | Today at accessibility XL text | Settings → Accessibility → Larger Text |

## Checks while capturing

- [ ] The in-app 8 (Today header, Profile, recap card) matches the app icon.
- [ ] No "Hyrox Coach" or "Hyroxxy" text anywhere.
- [ ] The paywall shows store prices, not the fallback guide prices, when StoreKit is configured.
- [ ] The paywall headline leads with the 7-day trial only where the store offers one.
- [ ] VoiceOver reads the player clock as "Time remaining …" and the step progress as "x of y steps recorded".
- [ ] With Reduce Motion on, there are no slide transitions in the player or tabs.
