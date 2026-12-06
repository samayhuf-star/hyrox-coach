# Surefit Hyrox — App Store submission draft

**Marketing title (your full brand line):** Surefit Hyrox — Hyrox Training & Gym  
*(App Store **Name** is capped at 30 characters; use **Surefit Hyrox** on the store listing and home screen. Put **Hyrox Training & Gym** in **Subtitle**.)*

**Bundle ID:** `com.superapp.hyroxallinonecoachyzr40`  
**SKU:** (create in App Store Connect; e.g. `hybrid-trainer-ios`)  
**Support / marketing URL:** https://klenzer.online/hyrox-coach/

## App information

| Field | Draft |
| --- | --- |
| **Name** (≤30 chars) | Surefit Hyrox |
| **Subtitle** (≤30 chars) | Hyrox Training & Gym |
| **Promotional text** (170 chars) | Build hybrid fitness with guided workouts, a six-week plan, progress insights, and an AI coach. Start free; upgrade for custom sessions and deeper analytics. |
| **Description** | Surefit Hyrox — Hyrox Training & Gym helps you train for hybrid racing and everyday fitness with clear, coach-style sessions on your iPhone.\n\n• Today tab — pick a ready-made hybrid workout, adjust equipment and time, and follow step-by-step guidance with illustrated demos (offline).\n• Plan — see a six-week structure with run and strength lanes; optional race countdown.\n• Progress — badges, levels, session history, and personal records from logged work.\n• Hybrid Plus — custom workout builder, deeper insights, and saved templates (weekly, monthly, yearly with free trial, or lifetime).\n• AI Coach — optional sign-in for training questions; credits apply per reply.\n• Widgets & Live Activity — today’s session and weekly plan on the Home Screen; workout timer on the Lock Screen during sessions.\n• Apple Health — optional write-only export of completed workouts (Settings).\n\nWorkouts are general training ideas, not medical advice. Not affiliated with HYROX®. |

## Keywords (100 characters max)

```
hyrox,hybrid,training,workout,running,strength,coach,fitness,plan,intervals,gym,program
```
(96 characters)

## Category

- **Primary:** Health & Fitness  
- **Secondary:** Sports  

`LSApplicationCategoryType`: `public.app-category.healthcare-fitness`

## Age rating (questionnaire hints)

- Cartoon / fantasy violence: None  
- Realistic violence: None  
- Sexual content: None  
- Profanity: Infrequent/mild (user-generated coach chat possible)  
- Medical / treatment info: None (general fitness disclaimer in-app)  
- Unrestricted web access: No  
- Made for Kids: No  

Likely **4+** with fitness disclaimer.

## Privacy nutrition labels (draft)

Declare in App Store Connect to match `PrivacyInfo.xcprivacy` and runtime behavior:

| Data type | Linked to user | Used for tracking | Purpose |
| --- | --- | --- | --- |
| Email address | Yes | No | App functionality (Coach sign-in) |
| User ID | Yes | No | App functionality |
| Other user content | Yes | No | App functionality (workouts, coach messages) |
| Purchase history | Yes | No | App functionality (RevenueCat / Plus) |

**Tracking:** No (`NSPrivacyTracking` = false)

**Required-reason APIs:** UserDefaults — CA92.1 (app-only preferences)

Third parties: RevenueCat (subscriptions), OneSignal (optional push), Supabase (Coach backend when signed in).

## Review notes (for App Review)

```
Surefit Hyrox is a fitness coaching app (Hyrox Training & Gym). Apple Health is optional write-only (completed workouts) when enabled in Settings.

Sign-in is optional and only required for the AI Coach tab (Supabase magic link, URL scheme hybridcoach).

RevenueCat Test Store is used in the simulator only; production builds use the live App Store offering "hybrid_plus" (weekly, monthly, annual with introductory offer, lifetime).

To test Plus without purchasing: use a Sandbox Apple ID. Coach requires a signed-in account and credits.

Support: https://klenzer.online/hyrox-coach/
```

## Screenshots (required sizes)

Upload for **iPhone 6.9"** (e.g. iPhone 16 Pro Max) and **6.5"** (e.g. iPhone 11 Pro Max) — Apple’s current primary phone sizes in App Store Connect.

Suggested captures: onboarding welcome, Today workout card, Plan six-week view, workout player in session, paywall (trial headline), Coach conversation.

**iPad:** Target is iPhone-only (`TARGETED_DEVICE_FAMILY: 1`). iPad screenshots not required unless iPad support is added.

## Versioning

| Field | Value |
| --- | --- |
| Marketing version (`CFBundleShortVersionString`) | 1.0 |
| Build (`CFBundleVersion`) | Increment for each TestFlight upload (CI `workflow_dispatch` input) |
| Encryption | `ITSAppUsesNonExemptEncryption` = false |

## TestFlight / CI secrets (GitHub Actions)

Repository → **Settings → Secrets and variables → Actions**:

| Secret | Description |
| --- | --- |
| `ASC_KEY_ID` | App Store Connect API key ID |
| `ASC_ISSUER_ID` | Issuer ID from Users and Access → Integrations (e.g. `c0c1fcaf-fffc-4623-ab2f-5e2c41779bf5`) |
| `ASC_KEY_P8` | Full contents of `AuthKey_XXXX.p8` |
| `APPLE_TEAM_ID` | 10-character Apple Developer Team ID (e.g. `PGLT2QZX88`) |

The API key must be **Admin** (or Account Holder) with access to **Certificates, Identifiers & Profiles** so `-allowProvisioningUpdates` can create **Apple Distribution** certs and **App Store** profiles for both `com.superapp.hyroxallinonecoachyzr40` and `com.superapp.hyroxallinonecoachyzr40.widgets`. An App Manager–only key often archives with a development cert but fails export with `Cloud signing permission error` / `No signing certificate "iOS Distribution" found`.

Create the API key: **App Store Connect → Users and Access → Integrations → App Store Connect API** — role **App Manager** or **Admin** (must allow cloud signing for the bundle ID).

Register the app in ASC with bundle ID `com.superapp.hyroxallinonecoachyzr40` before the first upload.

## App ID capabilities (manual Developer Portal)

Enable on the **main app** identifier `com.superapp.hyroxallinonecoachyzr40`:

- **HealthKit** (workout export only; no clinical health records)
- **App Groups**: `group.com.superapp.hyroxallinonecoachyzr40.shared`

Register **Widget extension** `com.superapp.hyroxallinonecoachyzr40.widgets` with the **same App Group**. Embed the extension in the app target (XcodeGen already links `TrainingWidgets`).

Provisioning profiles for TestFlight must include both targets when distribution signing runs.

## Submission checklist

- [ ] App record created in App Store Connect with correct bundle ID  
- [ ] Privacy policy URL live at marketing site  
- [ ] TestFlight build processed (internal testing)  
- [ ] Screenshots and metadata filled in  
- [ ] Age rating questionnaire completed  
- [ ] Privacy nutrition labels match manifest + third parties  
- [ ] Submit for review when ready (out of scope for automated CI)