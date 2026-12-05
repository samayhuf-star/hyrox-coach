# Hybrid Trainer — complete UI/layout redesign (Dec 2026)

This is the brief for a **UI-only** (plus small UX) redesign of Hybrid Trainer, Samay Vashsht's HYROX race-training iOS app. Implement everything in this document on branch `redesign/2026-12-modern`, then open a pull request and write `REDESIGN_DONE` in the project root when finished.

## App identity (do not confuse with other apps)

- **App name:** Hybrid Trainer: Race Workouts (store / home name: **Hybrid Trainer**). Older names Hyrox Coach and Hyroxxy are retired — do not put them in the UI.
- **Repo:** https://github.com/samayhuf-star/hyrox-coach
- **Bundle ID:** `com.superapp.hyroxallinonecoachyzr40`
- **ASC app id:** 6837461149
- **Expo EAS wrapper only:** `@krosz/hybrid-trainer` / project `4ef62d79-cb2b-4dfc-9002-d6196893bad8`. This is a **native SwiftUI** app (scheme `HyroxAllInOneCoach`). `package.json` exists only so EAS will accept the project. It is **not** a React Native / Expo UI app. Do not migrate it to Expo.
- **Base this work on** the tip of this branch (was `origin/aso/metadata-2026-11-27`, commit `9846cf7` plus this brief). **Do not rebase onto `main`** — `main` is stale (pre-redesign, pre-EAS, pre-10-screen onboarding).
- **Not this app:** Momentum / Womentum (`men-workout`, `women-workout`) are separate gym apps. Leave them alone.

## Hard rules

1. **Do not start an EAS build, Xcode archive, TestFlight upload, or store submission.** Samay allows only one final build per app, after everything is finished. This redesign is not that build.
2. Keep all existing functionality and data: training repository, workout session engine, RevenueCat / Hybrid Plus, OneSignal (with consent), Coach account, rewards/XP, exercise demo clips, plan generation, substitutions, preferences, units, Health/Watch disclaimer.
3. UI + small UX only. Do not invent a new backend, do not remove features, do not change product IDs or RevenueCat entitlements.
4. Typecheck as far as this Linux host allows: run `LogicTests` with Swift if you can install the Swift toolchain (`swift test` from the package). The iOS target cannot be compiled here (no Xcode). Do not use that as a reason to call EAS. If Swift is not installed, install it only if it is quick; otherwise note it in `REDESIGN_DONE`.
5. Screenshots: if an iOS Simulator or a Mac is **not** available (this VM is Ubuntu), skip live captures and say so in `REDESIGN_DONE`. Do **not** start an EAS simulator build to get them. Optional: add a `/screenshots-redesign/README.md` listing the main screens that should be captured later on a Mac, and any static assets you generate. If you somehow have a simulator, put PNGs in `/screenshots-redesign`.
6. When the redesign is done: commit, **push this branch**, **open a pull request into `aso/metadata-2026-11-27`** (not `main`), and write `REDESIGN_DONE` at the repo root (summary of what changed, how to review, typecheck results, screenshot status, PR URL).

## Current state (what you are replacing)

A previous "approved redesign" (violet / mint on navy, condensed display type, pill buttons, floating capsule tab bar, six-week plan) already shipped on this branch. Samay has now asked for a **complete** modern redesign of the UI and layout — treat the current look as the baseline to replace, not as a constraint.

**Palette mismatch to fix:** in-app theme is violet (`#554BE3` / `#A69FFF`) and navy, but the **App Store icon is a gold-yellow stylized “8” with motion streaks on black**. They do not match. Unify the product around the icon.

**Information architecture now:**
- Root is either `OnboardingView` or `TodayView`.
- Custom floating `TrainingTabBar` has only two real tabs (Today, Plan). Coach and Progress are buttons that open sheets.
- Screens live under `ios/HyroxAllInOneCoach/Features/` (Today, Plan, Onboarding, Workout, ExerciseGuides, Plus, Rewards, Coach) and shared design tokens in `ios/HyroxAllInOneCoach/Design/` (`TrainingTheme.swift`, `EditorialSurfaces.swift`, `TrainingMotion.swift`).

**Onboarding now:** `ONBOARDING_SCREENS = 10`, but several are marketing (welcome, what you get, coach intro, “ready”) and only about six are real questions (level, goal, rhythm/time, equipment, units, reminder opt-in). The last screen is “Let’s train” — **there is no full-screen paywall immediately after onboarding**. That must change (see below).

## Visual direction — modern, premium, race-day

Dark mode first, light mode still supported and correct.

### Colour (lock to the existing icon)

- Background: near-black `#0A0A0C`, slightly elevated `#121214`.
- Cards / surfaces: `#16161A` with a hairline `#2A2A32` border. Very soft shadow, no heavy glow soup.
- Primary text: `#F5F5F2`. Secondary: `#A3A39A`.
- **Accent (primary):** electric gold / amber matching the icon — gradient roughly `#F5C044` → `#FF8A00`. Use this for CTAs, selected states, the mark, and key highlights.
- **Secondary accent:** sharp lime `#C6F135` for “done”, completed stations, rest-complete, positive progress. Do not make every chip gold.
- Destructive / rest / warning: a clear red / amber, used sparingly.
- Light mode: paper off-white, ink text, the same gold accent (darken slightly for contrast). Contrast must meet WCAG AA.

### Type and layout

- Big, confident type. Keep (or refine) the condensed display font already in the project for hero titles and the workout clock. Numeric typography on the timer must be tabular / monospaced.
- Tight tracking on display titles, generous line-height on body.
- Card layouts with 20–24 pt corner radius, consistent 16–20 pt gutters, plenty of breathing room.
- Clear visual hierarchy: one primary action per screen.
- Smooth, short animations (200–350 ms springs). Honor `accessibilityReduceMotion`. Haptics on start / complete / station change already exist — keep them, don’t overdo new ones.
- Safe areas, Dynamic Type, VoiceOver labels, and large-tap targets (min 44 pt) throughout.

### Mark / “mascot” and App Icon

There is **no character mascot**. The brand mark is the **gold stylized “8”** (HYROX’s eight stations) with motion streaks on black, already in `AppIcon.appiconset/AppIcon.png`.

- Use a simplified version of that “8” in the app (launch, onboarding header, profile, empty states). Do not introduce a cartoon mascot.
- Because the new palette is built around this icon, you may **keep the current App Icon** if it still matches exactly. If you change colours, weights, or background, **update `AppIcon.appiconset`** so the App Store icon and in-app mark stay identical.
- Do not use generic SF Symbol “H” or the old red/gold “H + bolt” from the unmerged `icon-update` branch.

### Inspiration (Mobbin was unavailable)

The Mobbin connector requires a paid plan, so there are no Mobbin links. Aim for the craft of: Apple Fitness (rings, dark, glanceable), Strong / Hevy (big mid-set numbers, rest timer), Peloton (premium cards, clear next-up), and race-day scoreboard typography. Do not copy a trademarked logo or a specific screen pixel-for-pixel.

## Screens to redesign (every one)

### 1. Onboarding — 8–10 real questions, then a full-screen paywall

Restructure. Marketing copy can appear as a short header on a question page, but the flow itself must be **8–10 real questions** that save into `TrainingPreferences` / journey (extend the model lightly if needed), and then a **full-screen paywall** with no other chrome.

Suggested question set (adjust to existing enums where you can; keep answers persisted):

1. Experience / starting level (existing `AthleteLevel`).
2. Primary goal (existing journey goal).
3. Race intent: first HYROX date / “racing soon” / “training only”.
4. Days per week they can train.
5. Session length / time budget (existing).
6. Equipment they have (existing, multi-select, bodyweight if none).
7. Units (existing).
8. Division or load preference (Open vs heavier; or “keep it light”).
9. Constraints / injuries (optional note or simple choices; safety copy stays).
10. Reminders / notification opt-in (existing OneSignal consent — do not request permission before they say yes).

Then: **full-screen paywall** (same component as the in-app paywall). After purchase, restore, or a clearly labeled dismiss/skip (if the current product allows skip, keep that behaviour), land on Today. Do not add a “what you get” or “ready” dead-end after the questions; the paywall is the closer.

### 2. Home / Today (dashboard)

- Hero: greeting + next session card (name, duration, station mix, big Start / Resume).
- Week strip or rings: sessions done, minutes, current streak.
- Up-next plan peek.
- Shortcuts: stations library, coach, plus tools — as cards, not a junk drawer.
- Persistent, clear tab bar (see IA).

### 3. Training plan

- Six-week (or current) plan as a modern calendar / week pager, colour-coded Run / Strength / Race-style / Rest.
- Day detail: workout title, estimated time, stations, start button.
- Easy to swap or adjust a day (existing adjust / chooser flows, restyled).

### 4. Workout session / timer (most important screen)

Must be **legible mid-set, mid-station, sweat and glare**.

- Huge remaining time or remaining reps, high contrast, gold or white on black.
- Current station name in large type; short cue line; demo available but never covering the clock.
- Next-up panel (station + target) always visible.
- Step / station progress bar (existing player already has a step bar — keep the idea, restyle).
- Giant, easy Start / Pause / Skip / Done / emergency-exit controls. No tiny icons.
- Rest states visually distinct (lime or cool tone, not the same as work).
- Summary screen after: time, stations completed, XP, share-worthy recap, done CTA.

### 5. HYROX stations library

A dedicated, beautiful library (tab or first-class section) for all eight race stations, plus run:

1. SkiErg  
2. Sled push  
3. Sled pull  
4. Burpee broad jump  
5. Row  
6. Farmer’s carry  
7. Sandbag lunge  
8. Wall ball  
+ 1 km run between stations  

Each station page: mark or demo clip already in the app, cues, equipment, common substitutions already in `ExerciseCatalog`, and a way to start a station-focused session if that flow exists. Do not drop substitutions.

### 6. Progress / stats

Promote Progress from a sheet-button to a real tab.

- Rings / charts for week and block (minutes, sessions, run vs strength vs race-style).
- Streak, XP, badges (existing rewards).
- History list with session detail (existing summary).
- Insights already in Plus stay behind Plus, but the shell looks consistent.

### 7. Profile / settings

A real Profile tab (today some of this is scattered: preferences, journey settings, plus, coach account).

- The “8” mark, name/journey summary, Hybrid Plus status.
- Training preferences, units, reminders, coach sign-in, restore purchases, legal / privacy / Health disclaimer.
- Keep every existing setting; just group them cleanly.

### 8. Paywall (Hybrid Plus)

Full-screen, premium, honest.

**Keep exact RevenueCat plans and trial (do not hardcode fake prices if the store returns real ones; fallback copy may show these):**

- Weekly **$2.99**
- Monthly **$5.99**
- Yearly **$29.99**
- Lifetime **$39.99**
- **7-day free trial** where the store offers one

Headline should lead with the trial when one is offered (this is already the rule — keep it). Show all four plans, the legal auto-renew / cancel copy already in `PlusPaywallView`, restore, and no fake “discount” claims. Test-store behaviour stays.

## Information architecture

Replace the two-tab bar with a clear, always-visible tab bar (floating capsule is fine if it stays readable and thumb-reachable):

1. **Today** — dashboard  
2. **Plan** — training plan  
3. **Stations** — station library / guides  
4. **Progress** — stats, history, rewards  
5. **Profile** — settings, Plus, coach account  

Coach can live as a prominent card on Today plus an entry on Profile; it does not need its own tab if five is tighter. Workout player stays a full-screen cover, not a tab.

## Implementation notes

- Centralise the new palette and typography in `TrainingTheme.swift` (and related Design files) so every screen picks it up. Then restyle each feature view; do not leave stray violet/mint hardcodes.
- Prefer refactoring existing views over a ground-up rewrite of services and models.
- Keep `LogicTests` passing (update fixtures if you add preference fields).
- Accessibility: VoiceOver, Dynamic Type, Reduce Motion, contrast.
- Commit in logical chunks (theme → tab IA → onboarding/paywall → today/plan → player → stations → progress/profile → icon if needed).
- Push to `origin/redesign/2026-12-modern`. Open the PR against `aso/metadata-2026-11-27`.

## Done checklist

- [ ] Every screen listed above is redesigned in the new dark-first gold/black system
- [ ] Onboarding is 8–10 real questions followed by a full-screen paywall
- [ ] Paywall shows all four plans and the 7-day trial
- [ ] Tab bar has Today, Plan, Stations, Progress, Profile (or the IA above)
- [ ] Workout timer is glanceable mid-workout
- [ ] All eight HYROX stations have a proper page
- [ ] App Icon matches in-app mark and palette
- [ ] Existing features and data still work
- [ ] LogicTests run if Swift is available
- [ ] No EAS / TestFlight / archive
- [ ] PR opened, `REDESIGN_DONE` written
