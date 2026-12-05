# Surefit Hyrox — Competitor gap analysis

**Repository:** `samayhuf-star/hyrox-coach` (`main` as of merge `ffd7561`)  
**App (store name):** Surefit Hyrox  
**Analysis date:** December 2025  
**Purpose:** Research only — compare shipped/partial features on `main` to the top Hyrox-category competitors on the App Store.

---

## 1. What Surefit Hyrox has today (`main`)

Inventory from source, tests, and `docs/APP_STORE_SUBMISSION.md`. **Stubbed / placeholder / marketing mismatch** called out explicitly.

### Core training

| Area | Status | Notes |
| --- | --- | --- |
| **Onboarding** | **Shipped** | Level, weekly rhythm (1–4 days), time budget (15/25/40 min), equipment toggles, units (metric/imperial), training goal. No race date, division (Open/Pro/Doubles), or weak-station focus. |
| **Starter workouts** | **Shipped** | 14 fixed templates via `WorkoutFactory` (`WorkoutFamily.starters`): engine, strength, stations, circuits, chain, **race rehearsal**, etc. Rebuilt when preferences change; not a progressive multi-week engine. |
| **Today / session pick** | **Shipped** | Shuffle rotation across saved starters, adjust workout (family/time/equipment), workout chooser library. |
| **Workout player** | **Shipped** | Step-by-step player, timers for timed steps, manual complete/skip/undo, pause, early end, rest handling, auto-pause on long idle for rep/distance steps, haptics/sound prefs, per-step actual distance/reps/load logging. |
| **Race rehearsal workout** | **Partial** | `raceRehearsal` runs eight station blocks with a run before each, scaled by **level share** (50%/75%/100% of template distances) and **training loads**, with substitutions when equipment missing. **Not** official Open/Pro weights, not ankle-tracker pacing, not multi-round full race sim. |
| **Six-week “plan” view** | **Partial / display-only** | `TrainingPlanBoard` derives a 6-week calendar from **weekly day offsets + saved sessions**; planned run/strength/race-style colors are **rotational suggestions**, not generated workouts or periodization. Explicitly “not a streak” and not stored as a prescription plan. |
| **Custom workouts** | **Shipped (Plus)** | `CustomWorkoutBuilderView`: build/save custom sessions (Plus entitlement). |
| **Exercise catalog** | **Shipped** | Finite catalog with cues; alternatives when equipment absent. |

### Guidance & media

| Area | Status | Notes |
| --- | --- | --- |
| **Exercise demos** | **Partial** | Bundled **illustration sheets** (`ExercisePoseView` / `ExerciseLoopView`) + text cues — **not** video, **not** live camera pose coaching. |
| **“AI pose demos” label** | **Placeholder / misleading** | `ExerciseGuidesTodayCard` copy says “AI pose demos”; **no** camera/ML pose pipeline in repo. `NSCameraUsageDescription` exists in Info.plist but **no** `AVCapture` usage found — camera path not implemented. |

### Progress & motivation

| Area | Status | Notes |
| --- | --- | --- |
| **Session history** | **Shipped** | Local `SessionRecord` list, edit/delete, effort rating, notes. |
| **Rewards** | **Shipped** | XP, levels, badges; **explicitly no leaderboards** (`RewardsView` copy). Weekly rhythm card from journey settings. |
| **Progress insights** | **Shipped (Plus)** | Charts from **logged session time** only (`TrainingInsights`): weekly minutes, workout-family mix, effort — disclaimer that data is not sensor-measured. |
| **PRs / benchmarks / race times** | **No** | No per-exercise PR tracking, HYROX result import, or benchmark sessions. |

### AI Coach

| Area | Status | Notes |
| --- | --- | --- |
| **AI Coach chat** | **Shipped (account + credits)** | Supabase magic-link sign-in (`hybridcoach` URL scheme), cloud function `ai-coach`, 20 free replies/month + IAP credit packs (RevenueCat). General training Q&A; disclaimers: not medical, not HYROX-affiliated. **Not** plan-driving adaptive coaching. |

### Monetization

| Area | Status | Notes |
| --- | --- |
| **Hybrid Plus** | **Shipped** | RevenueCat offering `hybrid_plus`: weekly, monthly, annual (intro trial when store offers), lifetime. Unlocks custom builder + insights. Post-onboarding paywall gate. |
| **Coach credits** | **Shipped** | Separate IAP for reply packs. |

### Platform & integrations

| Area | Status | Notes |
| --- | --- |
| **Storage** | **Shipped** | Local JSON on device (`LocalTrainingStorage`); optional ephemeral storage for UI tests. **No** cloud backup or cross-device sync for workouts. |
| **Apple Health / HealthKit** | **No** | Stated in onboarding, preferences, paywall, and App Store draft. |
| **Apple Watch** | **No** | Same disclosures. |
| **GPS / outdoor run tracking** | **No** | Runs are prescription timers/reps/distance targets, not GPS-tracked. |
| **Garmin / Strava / Whoop** | **No** | |
| **Push notifications** | **Partial** | OneSignal initialized in `AppDelegate` when App ID configured; no full in-app notification preference UX surfaced in feature list (reminder copy in Info.plist). |
| **Localization** | **No** | English UI; `CFBundleDevelopmentRegion` en only. |
| **Widgets / Live Activity** | **No** | |
| **Offline workouts** | **Yes** | Starters, player, illustrations work offline; Coach requires network. |
| **Social / community** | **No** | No feed, friends, or sharing. |
| **Nutrition / recovery programs** | **No** | Recovery **workout family** and coach/recovery **copy** only. |
| **Accessibility** | **Partial** | Reduce Motion respected in theme/motion; VoiceOver labels on much UI; no App Store accessibility declaration file. |

### Legal / positioning

- **Not affiliated with HYROX** (in-app footer and coach system prompt).
- **TestFlight / signing** documented; distribution separate from this feature list.

---

## 2. Top three competitors (selection)

**Method:** Hyrox-specific or hybrid-race apps on the US App Store **Health & Fitness** chart, **rating volume**, and **review sentiment**, plus [HYROX training partner](https://hyrox.com/) listings. There is **no** separate “official HYROX training app” with comparable plan depth; HYROX promotes partner apps (e.g. [Repz](https://hyrox.com/training-partner/repz/), [Runna](https://hyrox.com/training-partner/runna/)).

| Rank | App | Why included | App Store signal (US, Dec 2025) |
| --- | --- | --- | --- |
| **1** | [**ROXFIT**](https://apps.apple.com/us/app/roxfit-hybrid-race-training/id6476465403) | Largest Hyrox **community + race analytics** footprint | **~4.8K ratings**, **4.8**, chart **#73** Health & Fitness; Apple Watch; Garmin; race splits, predictions, challenges ([listing](https://apps.apple.com/us/app/roxfit-hybrid-race-training/id6476465403), [roxfit.app](https://roxfit.app)). |
| **2** | [**Repz**](https://apps.apple.com/us/app/repz-hyrox-training-plan/id6759493559) | **Official HYROX Online Training Partner**; gold-standard **adaptive race plan** positioning | **~12 ratings**, **4.5** (early but partner-backed); race-date plans, division weights, 200+ videos ([listing](https://apps.apple.com/us/app/repz-hyrox-training-plan/id6759493559), [hyrox.com/training-partner/repz](https://hyrox.com/training-partner/repz/), [repz.app](https://www.repz.app/)). |
| **3** | [**TrainRox**](https://apps.apple.com/us/app/trainrox-hybrid-race-training/id6743495052) | Strong **race-date plan + generator**; watch + Health/Strava calendar | **~65 ratings**, **4.7**; progressive plans, live race tracking on web/app ([listing](https://apps.apple.com/us/app/trainrox-hybrid-race-training/id6743495052), [trainrox.com](https://www.trainrox.com/)). |

**Not in top three (but relevant):** [Runna](https://apps.apple.com/us/app/runna-running-plans-coach/id1594204443) (**~36K ratings**, **4.8**, **#72**, [HYROX partner](https://hyrox.com/training-partner/runna/)) — excellent **running** leg and wearables, but Hyrox plan is **running-focused** (1 km repeats), not full station periodization ([Runna support](https://support.runna.com/en/articles/15443877-how-to-create-a-training-plan-in-runna)).

**“Rez” note:** User research previously matched **Repz** (not a distinct “Rez” listing).

---

## 3. Feature matrix

Legend: **Yes** = core marketed capability · **Partial** = limited or adjacent · **No** · **N/A** (not applicable to product positioning)

| Feature | **Surefit Hyrox** | **ROXFIT** | **Repz** | **TrainRox** |
| --- | --- | --- | --- | --- |
| **Plans & periodization (race-date)** | Partial — 6-week **visual** rhythm, not race-peaked plan | Partial — training + Ultra tools; not same as Repz engine | **Yes** — adaptive blocks to race day ([repz.app](https://www.repz.app/)) | **Yes** — week-by-week to race ([trainrox.com](https://www.trainrox.com/)) |
| **Race simulation** | Partial — single **race rehearsal** template | **Yes** — race workouts, pace vs past self ([App Store](https://apps.apple.com/us/app/roxfit-hybrid-race-training/id6476465403)) | **Yes** — race sim session types | **Yes** — race simulations in plans |
| **Station-specific workouts** | Partial — generic stations + substitutions | **Yes** — hybrid race focus | **Yes** — station focus + weak-point priority | **Yes** — HYROX/DEKA/HYATLON formats |
| **Official division standards (Open/Pro/Doubles)** | No | Partial — division on profile/race data | **Yes** — division prescriptions | Partial — race-format specific |
| **Run pacing (prescribed)** | Partial — distance/time targets only | **Yes** — personalized pacing (Ultra) | **Yes** — threshold runs, pace targets | Partial — intervals in plan |
| **GPS run tracking** | No | Partial — via watch/Health import | Partial — logged pace edits | Partial — Strava/Health calendar |
| **Apple Watch app** | No | **Yes** ([listing](https://apps.apple.com/us/app/roxfit-hybrid-race-training/id6476465403)) | No (iPhone/iPad per listing) | **Yes** ([trainrox.com](https://www.trainrox.com/)) |
| **HealthKit / Apple Health** | No | **Yes** — import/export workouts | Not emphasized on iOS listing | **Yes** — calendar merge |
| **Heart-rate zones** | No | Partial — via wearables | Partial | Partial |
| **Garmin integration** | No | **Yes** | No | Not primary on homepage |
| **Whoop** | No | No | No | No |
| **Strava** | No | Partial | No | **Yes** — calendar ([trainrox.com](https://www.trainrox.com/)) |
| **Progress analytics** | Partial — Plus charts from session logs | **Yes** — race & training insights | **Yes** — progression from logs | **Yes** — volume/consistency |
| **PRs & benchmarks** | No | **Yes** — splits, PBs | **Yes** — benchmark sessions (v2 notes) | Partial — bests/charts in Plus |
| **Race-time predictor** | No | **Yes** (Ultra) | Partial — race history linking | Partial — results focus |
| **AI coaching** | Partial — **chat** coach (credits), not plan engine | **Yes** — AI workouts + assistant hooks | No (human-designed engine) | No |
| **Video exercise demos** | No (illustrations only) | Partial | **Yes** — 200+ videos | **Yes** — tap for demo |
| **Community & leaderboards** | No (anti-leaderboard by design) | **Yes** — challenges, leaderboards, follow | No | **Yes** — friends, feed, live races |
| **Offline training** | **Yes** — local workouts/demos | Partial | Partial — offline logging + sync | Partial |
| **Social sharing** | No | **Yes** | No | **Yes** — share sessions |
| **Nutrition** | No | No | No | No |
| **Recovery programming** | Partial — easy sessions + copy | Partial | **Yes** — active recovery days | Partial |
| **Pricing & trial** | Free + Plus sub/lifetime; trial via Store intro | Free + Ultra (~$15.99/mo, trial) | ~$19.99/mo or $119.99/yr; **7-day trial** | 1st plan week free; Plus |
| **Localization** | No (EN) | EN | **EN, DE, ES, FR** | **EN + 21** ([listing](https://apps.apple.com/us/app/trainrox-hybrid-race-training/id6743495052)) |
| **Widgets / Live Activity** | No | Partial | **Yes** — Live Activity (v2.10 notes) | Unknown |

---

## 4. Missing capabilities (ranked for downloads & conversion)

Impact: **H** = likely strong effect on App Store conversion/retention for Hyrox-intent users · **M** = meaningful · **L** = niche or longer-term.  
Effort: **S** small (weeks) · **M** medium · **L** large (multi-month / platform).

| Priority | Gap | Impact | Effort | Rationale |
| --- | --- | --- | --- | --- |
| 1 | **Race-date adaptive training plan** (true periodization, miss-session logic, peak/taper) | **H** | **L** | Table stakes vs Repz/TrainRox; primary reason athletes pay for Hyrox apps. |
| 2 | **Apple Watch companion** (workout player on wrist) | **H** | **L** | ROXFIT & TrainRox market this heavily; common review theme for hybrid training. |
| 3 | **Apple Health / HealthKit** (write workouts, read runs) | **H** | **M** | Disclosed absence hurts trust; competitors sync runs for hybrid calendar. |
| 4 | **Official station standards & divisions** (Open/Pro/Doubles loads/distances) | **H** | **M** | Credibility for “Hyrox training” ASO; Repz core promise. |
| 5 | **Video movement library** (or licensed HYROX-safe media) | **H** | **M** | Repz/TrainRox set expectation; our illustrations + “AI pose” copy under-delivers. |
| 6 | **HYROX race results import + split/PR history** | **H** | **L** | ROXFIT/TrainRox retention loop; no path today. |
| 7 | **Race-time predictor / benchmarking sessions** | **M** | **M** | Strong Ultra/Repz conversion hook. |
| 8 | **Garmin (and/or Strava) sync** | **M** | **M** | Hyrox athletes often on Garmin; ROXFIT differentiator. |
| 9 | **GPS outdoor run segments** with lap splits | **M** | **M** | TrainRox reviews request round/run splits; we only log manual completion. |
| 10 | **Weak-station / focus preferences** driving plan volume | **M** | **M** | Repz marketing centerpiece. |
| 11 | **Equipment-aware plan engine** (not just per-workout rebuild) | **M** | **M** | We adjust templates; competitors adapt **plans**. |
| 12 | **Social proof loop** (friends, optional leaderboards, share card) | **M** | **L** | ROXFIT/TrainRox growth; conflicts with current “no leaderboards” philosophy — product decision. |
| 13 | **iCloud backup / account for training data** | **M** | **M** | Reduces churn fear; we are device-only. |
| 14 | **Localization (DE/FR/ES minimum)** | **M** | **M** | Repz already ships 4 languages; DACH is core HYROX market. |
| 15 | **Live Activity / lock-screen workout** | **M** | **S** | Repz 2.0.10; improves session UX cheaply vs full Watch app. |
| 16 | **Widgets** (today’s session, plan strip) | **L** | **S** | ASO screenshots / retention nibbles. |
| 17 | **Ticket alerts & live race day tracking** | **M** | **L** | ROXFIT specialty; not required for training-only positioning. |
| 18 | **Heart-rate zone prescriptions** | **L** | **M** | Needs HealthKit/watch first. |
| 19 | **Whoop integration** | **L** | **M** | Smaller addressable segment. |
| 20 | **Nutrition/recovery modules** | **L** | **L** | Competitors mostly weak here too. |
| 21 | **Implement or remove camera / “AI pose”** | **M** (trust) | **S**–**M** | Fix misleading copy or ship real pose assist. |
| 22 | **AI that drives plan changes** (not only chat) | **M** | **L** | Would close gap with Repz adaptivity without copying chatbot positioning. |

---

## 5. Strategic summary

**Surefit Hyrox today** is a polished **local-first hybrid workout coach**: strong **session player**, **starter library**, **race rehearsal template**, **gamified progress**, and **optional AI chat Plus**. It is **not** yet a **race-date Hyrox product** in the same category as Repz or TrainRox, nor a **race analytics / community** product like ROXFIT.

**Highest-leverage product bets** for App Store conversion among Hyrox-search users: **(1) real plan engine**, **(2) watch + Health**, **(3) credible station standards + video**, **(4) race results/PR layer**.

---

## Sources (links)

| Resource | URL |
| --- | --- |
| Surefit Hyrox submission draft (Health/Watch disclosure) | `docs/APP_STORE_SUBMISSION.md` in repo |
| ROXFIT App Store | https://apps.apple.com/us/app/roxfit-hybrid-race-training/id6476465403 |
| Repz App Store | https://apps.apple.com/us/app/repz-hyrox-training-plan/id6759493559 |
| Repz site / pricing | https://www.repz.app/ |
| HYROX × Repz partner | https://hyrox.com/training-partner/repz/ |
| TrainRox App Store | https://apps.apple.com/us/app/trainrox-hybrid-race-training/id6743495052 |
| TrainRox site | https://www.trainrox.com/ |
| Runna App Store (reference) | https://apps.apple.com/us/app/runna-running-plans-coach/id1594204443 |
| HYROX × Runna partner | https://hyrox.com/training-partner/runna/ |
| Runna Hyrox plan help | https://support.runna.com/en/articles/15443877-how-to-create-a-training-plan-in-runna |
| Third-party comparison (methodology) | https://budy.fit/best-hyrox-training-app |
| Hyrox apps compared (Loadcast) | https://www.loadcast.app/compare/hyrox-training-apps-compared |

---

*This document is research output. Competitor features are based on public store listings, websites, and release notes as of December 2025; offerings change frequently.*