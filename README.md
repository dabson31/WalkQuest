# WalkQuest

**Walk more, earn rewards, compete together.**

WalkQuest is a step-tracking app that turns walking into a game. Every step earns
points you can spend on partner rewards. You can compete in a free monthly public
tournament, take part in brand-sponsored challenges, and join private company leagues.

This repository is an **MVP (minimum viable product)** built with Flutter.

- **On a phone (Android / iOS)** it counts your **real steps** with the phone's
  hardware step counter and saves your progress on the device.
- **On web, desktop or in demo mode** it simulates steps and loads demo history, so
  you can show the full experience anywhere.

Tournaments, leagues and other walkers are demo data (there is no backend yet).

## Layout

```
lib/
├── features/       # the screens. they show data and handle taps, they own no state
│                   #   shell/ · dashboard/ (Today) · tournaments/ (Compete) · leagues/ · rewards/ · profile/
├── core/           # what every screen shares: the one controller and the design system
│                   #   state/ AppState · design/ Android M3 Expressive + iOS Liquid Glass · theme/ · widgets/ · utils/
├── services/       # logic with no UI: point rules, company insights, step tracking
│                   #   points/ · insights/ · step_tracking/
├── data/           # models, the storage interface and its implementations, the demo seed
│                   #   models/ · repositories/ · seed/
├── main.dart       # entry point
├── bootstrap.dart  # picks live mode (real steps, saved on the phone) or demo mode
└── app.dart        # theme, light/dark, dynamic color, which design language
android/            # WalkQuestActivity.kt: the native "Physical activity" permission channel
scripts/            # create the release key, build and install WalkQuest.apk
test/               # one file per piece of logic: points, streaks, steps, saving, insights, boot
```

Dependencies point one way: `features/ → core/state → services/ + data/`. Screens never
import storage, the sensor plugin or `shared_preferences`; they only talk to `AppState`.
Each tab is one folder in `features/`, and every rule lives in exactly one place, so a
change maps to one folder: a new point rule is `services/points/`, a new screen is a
folder in `features/`, a real backend is one class in `data/repositories/`, Health
Connect steps are one class in `services/step_tracking/` (each swapped in with one line
in `bootstrap.dart`). Section 4 has the full file tree and how a step travels through
these layers.

---

## 1. Business overview

| | |
|---|---|
| **Target customer** | Unathletic people who want to start getting fit, and people who already enjoy walking. Second customer: **companies** that want healthier, more engaged employees. |
| **Customer problem** | Obesity and low activity; knee problems that make running or gym work hard; no simple way to track walking and stay motivated. |
| **Value proposition** | A low-impact, beginner-friendly way to get active: WalkQuest tracks your steps and rewards progress with points, prizes and friendly competition. |
| **Key difference** | Step-reward apps already exist (e.g. Sweatcoin, WeWard, CashWalk), but they are built for individuals and mostly pay small marketplace rewards. WalkQuest adds **company leagues** (businesses buy a plan and run challenges for employees) and **brand-sponsored tournaments** with real prizes, and it is designed for beginners (gentle goals, no running required). |
| **Brand promise** | *Our customers can consistently expect **visible progress and real rewards for every step they take**.* |
| **Brand personality** | **Friendly** (welcoming to beginners, never judgmental) · **Simple** (one number to care about: today's steps) · **Trustworthy** (fair rules, honest rewards, careful with health data). |

### How WalkQuest makes money

1. **Company league plans (B2B).** Companies pay a monthly fee to host a private league
   for employees. Tiers in the MVP (prices in Bahraini dinars, to be validated):

   | Tier | Price | Members | Active challenges | Extras |
   |---|---|---|---|---|
   | Starter | BD 18 / month | 25 | 1 | Weekly leaderboard |
   | Business | BD 75 / month | 250 | 5 | Custom company rewards |
   | Enterprise | Custom | Unlimited | 20 | Brand-sponsored prizes, reporting |

2. **Tournament sponsorship.** Athletic and lifestyle brands buy a sponsor slot on the
   free monthly public tournament for BD 40 a month and supply the prizes. Several
   brands can sponsor the same month; they get brand exposure to an active audience
   and can add their own sponsored challenge.
3. **Reward partners.** Partners list rewards in the catalog to bring customers into
   their stores (a voucher redeemed is a customer acquired).

Walkers always use the app for free.

---

## 2. How the app works (user flow)

```mermaid
flowchart LR
    A[Walk] --> B[Steps counted]
    B --> C[Points engine]
    C -->|1 pt / 100 steps + goal & streak bonus| D[Points balance]
    D --> E[Rewards catalog]
    E --> F[Redeem: get a code for the partner]

    B --> G[Monthly public tournament]
    B --> H[Sponsored challenges]
    B --> I[Company league]
    G & H --> J[Leaderboards & prizes]
    I --> K[Weekly board & company challenges]
```

### The four tabs

| Tab | What the user does |
|---|---|
| **Today** | Sees today's steps vs. daily goal (ring), distance, calories, points earned today, streak, balance, a 7-day chart, and their rank in this month's tournament. On a phone a status line shows the step sensor is live (or asks for permission). In demo mode, *Start walk* / *+1,000* simulate steps. Tap the avatar for **Profile**. |
| **Compete** | The free **Monthly Walk Cup** (ranked by total steps this month, resets on the 1st) and **sponsored challenges**: either a step target ("100K in two weeks") or a short ranked sprint. Open one to see prizes, join, and view the leaderboard or your progress. |
| **Leagues** | Private company leagues. **Join** with an invite code (demo: `ACME-2026`) or **Host a league**: enter company and league name, pick a plan, and create it. You become the admin, get an invite code to share, and can add challenges up to your plan's limit. Members see active challenges and a weekly leaderboard. Admins also get the **Company dashboard** (below). |
| **Rewards** | Points balance, the partner catalog, and **Redeem**: confirm, points are deducted, and you get a code (e.g. `WQ-7KQ2-M9XA`) to show the partner. Redeemed rewards are listed under *My rewards*. |

### Company dashboard (for league admins / HR)

This is what the company pays for: proof that the team is actually walking more.
Open a league you host (demo: **Northwind Steps League**) → **Company dashboard**.

| Section | What it shows |
|---|---|
| Participation | % of members who walked this week, with the change in team steps vs last week |
| Key numbers | Team steps (7 days), average steps per person per day, most improved member, seats used vs plan limit |
| Team steps per week | Bar chart of the last few weeks, so HR can see the trend |
| Engagement | Regular (5+ active days) / occasional (1–4) / inactive (0) members |
| Suggested action | E.g. "2 members haven't walked this week" → start a beginner-friendly challenge in one tap |
| Copy weekly report | A plain-text summary HR can paste into an email or chat |

Privacy by design: the company sees team-level numbers. Individual names appear only
for positive recognition ("most improved") and on the opt-in leaderboard. All
calculations live in `lib/services/insights/league_insights.dart` (pure Dart, unit tested).

**Profile** lets the user choose a daily goal: *Gentle* (3,000), *Active* (6,000) or
*Athlete* (10,000). The gentle option exists for the target customer: people new to
exercise or with knee problems.

### Points rules

All rules live in one file, `lib/services/points/points_engine.dart`:

- **1 point per 100 steps.**
- **+50** when the daily goal is reached.
- **+10 per streak day** (consecutive days the goal was met before today), up to **+50**.

Example: 7,000 steps, goal 6,000, 1-day streak → 70 + 50 + 10 = **130 points**.

### Demo walkthrough (2 minutes, for a presentation)

1. **Today:** on a phone, walk around the room and watch the ring and points go up. In demo mode, tap **Start walk**, then **+1,000** until the goal is reached: the streak goes up and the bonus is added.
2. **Compete:** open **Monthly Walk Cup** to show the leaderboard (you are highlighted). Open **Decathlon Weekend Sprint** and tap **Join for free**.
3. **Leagues:** open **Northwind Steps League** → **Company dashboard**: show
   participation, the weekly trend and the suggested action, then tap **Copy weekly
   report**. Back on Leagues, tap **Join** and enter `ACME-2026`. Then tap **Host a league**, pick *Starter*, create it, copy the invite code, and add a challenge. Try to add a second one: the Starter plan limit blocks it (the upsell).
4. **Rewards:** redeem the free Starbucks drink and show the code.
5. **Profile → Appearance:** pick a color theme (try *Dusk*), switch **Design**
   from *iOS* to *Android* on the same phone to show both design languages, and try *Dark*.

---

## 3. Design: one app, two native-feeling designs

WalkQuest follows **Material 3 Expressive** on Android and the **iOS 26 Liquid
Glass** design language on iPhone. Screens are written once; a small design layer
(`lib/core/design/`) renders the right version. **The iOS look is the standard
one**: the app opens in it on every phone, and *Profile → Appearance → Design*
switches to Android (or *Device* to follow the phone).

**Color themes** (*Profile → Appearance → Colors*, saved on the phone). Each is up
to three key colors; the full scheme, containers and dark mode are generated from
them so contrast stays right:

| Theme | Primary | Secondary | Tertiary |
|---|---|---|---|
| **WalkQuest** (default) | brand green `#0E9F6E` | derived | derived |
| **Dusk** | moody purple `#6B4E9B` | charcoal `#36393F` | gold `#E8B931` |
| **Lagoon** | deep teal `#0E7C86` | navy `#1F3A5F` | coral `#FF7F50` |
| **Rosewood** | berry rose `#B5485D` | slate indigo `#3D405B` | sage `#81B29A` |

On Android 12+ the WalkQuest theme uses your wallpaper colors (Material You); a
theme you pick yourself always wins.

| | Android: Material 3 Expressive | iOS: Liquid Glass style |
|---|---|---|
| **Navigation** | Navigation bar with pill indicator (secondary-colored labels); navigation rail ≥ 600dp, extended ≥ 840dp | Floating glass tab bar that **shrinks to icons when you scroll down**; inset glass sidebar on iPad widths |
| **Top of page** | Large top app bar that collapses | Bold left-aligned large title; glass toolbar buttons; blur fades in as content scrolls under (scroll-edge effect) |
| **Motion** | Critically damped springs everywhere (`AppMotion.expressive`), nothing bounces or loops; speed matched to element size | Slightly softer springs (`AppMotion.cupertino`) |
| **Shapes** | Controls 12, cards 16, the one hero card 20; no pills on buttons, no decorative badge shapes | The same radii as continuous "squircle" corners (`RoundedSuperellipseBorder`) |
| **Color** | Picked color theme, or wallpaper-based **dynamic color** on Android 12+ for the WalkQuest theme, used as one accent; surfaces stay neutral grey | One accent on grouped neutral backgrounds (#F2F2F7 / black) |
| **Choices** | Connected **button group**, selected button morphs to a pill | Sliding segmented control |
| **Sheets & dialogs** | M3 bottom sheet with drag handle; M3 dialog | Half-sheet inset from the edges on glass; Cupertino alert |
| **Back** | Predictive back gesture | Swipe-back Cupertino transitions |
| **Progress** | Wavy progress ring / bars | Smooth ring / bars |

**Moments** (the chrome stays quiet so these read instantly):
- **Today ring:** the one bright thing on Today, one accent on a neutral track. It
  springs to each new step count, and on reaching the goal the badge fills with the
  accent and a haptic fires.
- **Rewards:** the gold balance card, and the redeemed code drawn as a paper voucher
  with a perforated tear line and the code in mono.
- **Signature detail:** a dashed goal line on the 7-day chart, the one place the
  daily goal is drawn.
- Everything else uses one accent: your own row on a leaderboard, today's bar, the
  current week, the primary action. Stat cards are plain numbers with a label and a
  comparison, no icon tiles.

**Glass rules (iOS):** glass is only used on the controls layer (tab bar, toolbar
buttons, sidebar, sheets). Content cards stay opaque, and glass is never stacked on
glass. Nearby controls share one glass capsule (like `GlassEffectContainer`).

**Accessibility, both platforms:**
- Light and dark themes; text colors chosen for 4.5:1 contrast (including the gold
  reward text).
- *Remove animations* (Android) / *Reduce Motion* (iOS): every spring snaps to its end.
- *Increase/high contrast*: glass becomes opaque with outlines; cards get borders.
- Touch targets ≥ 48dp; screen-reader labels on the ring, charts, leaderboards and
  tabs; tab bar text scaling is capped so it never breaks layout.
- Edge-to-edge: content draws behind system bars and pads itself with the insets.
- Haptics: selection ticks on tabs/choices, light on sheets/joins, medium on
  goal reached and redemptions.

**What Flutter can't do exactly** (it draws its own UI instead of using the native
SwiftUI / Compose components):
- Real Liquid Glass refraction and lensing. `Glass` is a blur + translucent
  surface + specular highlight, which is close but not identical.
- Compose's `ButtonGroup` and `MotionScheme`. They're recreated with springs and
  custom widgets.
- SF Symbols 7 animations. The app uses static Cupertino icons.
- A *Reduce Transparency* flag (Flutter doesn't expose it). Increase Contrast
  triggers the opaque fallback instead.
- Action sheets that spring out of the tapped button; sheets rise from the bottom.

---

## 4. Architecture and code walkthrough

The app is built in layers. Each layer only talks to the one below it, so any part
can be replaced without touching the rest. Screens never talk to storage or sensors
directly. They only talk to `AppState`.

```mermaid
flowchart TB
    subgraph UI["features/  (screens)"]
      T[Today] --- C[Compete] --- L[Leagues] --- RW[Rewards] --- PF[Profile]
    end
    D["core/design + core/widgets<br/>(adaptive look: Android M3 Expressive / iOS Liquid Glass)"]
    S["AppState<br/>core/state/app_state.dart<br/>(the one controller: rules + actions)"]
    subgraph SV["services/  (logic, no UI)"]
      PE[PointsEngine] --- LI[LeagueInsights] --- AS[ActivityStats]
    end
    subgraph EDGE["Swappable edges (interfaces)"]
      R[WalkQuestRepository<br/>storage] --- SS[StepSource<br/>steps]
    end
    SESSION["AppSession (bootstrap.dart)<br/>builds AppState: live or demo"]

    UI -->|read values, call methods| S
    S -->|notifyListeners → rebuild| UI
    UI --> D
    S --> SV
    S --> EDGE
    SESSION -->|creates / swaps| S
    R -.demo / web.-> IM[InMemoryRepository + seed data]
    R -.phone.-> PR[PersistentRepository → shared_preferences]
    R -.later.-> API[(Real backend)]
    SS -.demo / web.-> SIM[SimulatedStepSource]
    SS -.phone.-> PED[PedometerStepSource → step counter chip]
```

### 4.1 Layers and the rules between them

| Layer | Folder | Job | May import | Must not import |
|---|---|---|---|---|
| Screens | `features/` | Show data, handle taps | `core/state`, `core/design`, `core/widgets`, models, pure helpers | Storage, sensor plugins, `shared_preferences` |
| Design system | `core/design`, `core/theme`, `core/widgets` | How things look and move on each platform | Flutter, other design files | App state, data, services (no business logic) |
| State | `core/state` | Holds the app's data, applies the rules, saves changes | Services, repository + step source *interfaces*, models | Screens |
| Services | `services/` | Calculations and device adapters | Models, `core/utils` | Screens, state |
| Data | `data/` | Models, storage interface + implementations, demo seed | `core/utils`, `shared_preferences` (persistent repo only) | Screens, state |
| Startup | `main.dart`, `bootstrap.dart`, `app.dart` | Choose implementations, wire everything | Everything | — |

These rules are followed in the code (checked from the imports). Models, `PointsEngine`
and `LeagueInsights` are **plain Dart with no Flutter imports**, which is why they're
easy to unit test. The only exception: Profile reads `AppSession` from `bootstrap.dart`
for the live/demo switch.

### 4.2 What happens when the app starts

```mermaid
sequenceDiagram
    participant M as main.dart
    participant B as AppSession (bootstrap.dart)
    participant S as AppState
    participant A as WalkQuestApp (app.dart)
    participant H as HomeShell
    M->>M: edge-to-edge system bars
    M->>B: AppSession.start()
    B->>B: phone? read saved "demo mode" flag
    alt Phone in live mode
        B->>S: AppState(PersistentRepository, PedometerStepSource)
    else Web / desktop / demo mode
        B->>S: AppState(InMemoryRepository.seeded(), SimulatedStepSource)
    end
    B->>S: init() → listen to steps (real sensor starts + asks permission)
    M->>A: runApp(WalkQuestApp(session))
    A->>A: theme: light/dark, Android or iOS design, dynamic color
    A->>H: home screen with adaptive navigation
```

Switching **Profile → Presentation → Demo data** asks `AppSession` to build a new
`AppState` and swap it in. Your theme settings carry over, and the old state is
disposed after the switch.

### 4.3 The life of a step

```mermaid
sequenceDiagram
    participant Chip as Phone step-counter chip
    participant P as PedometerStepSource
    participant D as stepDelta()
    participant S as AppState
    participant R as Repository
    participant E as PointsEngine
    participant UI as Screens
    Chip->>P: running total since boot (e.g. 48,247)
    P->>D: previous total (saved) + new total
    D-->>P: new steps = 37 (handles first launch & reboots)
    P->>S: stepDeltas stream emits 37
    S->>R: save today's total (+37)
    S->>E: points for today now vs before
    E-->>S: +1 point (and goal/streak bonus if reached)
    S->>R: save new balance
    S->>UI: notifyListeners()
    UI->>UI: ring, points badge, leaderboards, challenges, company dashboard rebuild
```

In demo mode, `SimulatedStepSource` emits the steps instead (every second while
*Start walk* is on, or +1,000 on tap). Everything after `AppState` is identical.

### 4.4 Screen map

```mermaid
flowchart LR
    Shell[HomeShell<br/>nav bar / rail / glass tab bar] --> Today
    Shell --> Compete
    Shell --> Leagues
    Shell --> Rewards
    Today -->|avatar| Profile
    Today -->|This month card| TD[Tournament detail]
    Compete --> TD
    Leagues -->|Host a league| Create[Create league] --> LD
    Leagues -->|Join with code| JoinSheet[[Join sheet]]
    Leagues --> LD[League detail]
    LD -->|admins| Dash[Company dashboard]
    LD -->|+| ChallengeSheet[[New challenge sheet]]
    Dash -->|Start a challenge| ChallengeSheet
    Rewards -->|Redeem| Confirm{{Confirm dialog}} --> Code[[Reward code sheet]]
```

### 4.5 Feature walkthrough (where to look)

| Feature | Files | Uses from `AppState` | Logic lives in |
|---|---|---|---|
| **Today** | `features/dashboard/dashboard_screen.dart`, `widgets/step_ring.dart`, `weekly_chart.dart`, `tracking_status.dart` | `todaySteps`, `todayPoints`, `currentStreak`, `lastDays`, `toggleWalk`, `addSteps`, `trackingStatus`, `retryTracking` | `PointsEngine`, `ActivityStats`, `StepSource` |
| **Compete** | `features/tournaments/tournaments_screen.dart`, `tournament_detail_screen.dart`, `widgets/tournament_card.dart` | `monthlyTournament`, `sponsoredTournaments`, `joinTournament`, `tournamentSteps`, `tournamentLeaderboard`, `tournamentRank` | `AppState` (ranking) |
| **Leagues** | `features/leagues/leagues_screen.dart`, `create_league_screen.dart`, `league_detail_screen.dart`, `widgets/` (tier card, join + challenge sheets) | `leagues`, `joinLeague`, `hostLeague`, `addChallenge`, `canAddChallenge`, `activeChallenges`, `challengeSteps`, `leagueLeaderboard` | `LeagueTier` limits in `data/models/league.dart` |
| **Company dashboard** | `features/leagues/company_dashboard_screen.dart` | `leagueInsights` | `services/insights/league_insights.dart` |
| **Rewards** | `features/rewards/rewards_screen.dart` | `rewards`, `canAfford`, `redeem`, `redemptions` | `AppState.redeem` (code generation) |
| **Profile** | `features/profile/profile_screen.dart` | `setDailyGoal`, `weekSteps`, `settings`, `setThemeMode`, `setPlatformStyle`, `setPalette` | `AppSession` (live/demo, reset) |
| **Navigation** | `features/shell/home_shell.dart` | — | `core/design/glass_tab_bar.dart` (iOS) |
| **Step tracking** | `services/step_tracking/*`, `android/.../WalkQuestActivity.kt` | `addSteps` (via stream) | `step_delta.dart`, native permission channel |
| **Saving** | `data/repositories/persistent_repository.dart` | (behind the interface) | `shared_preferences` |

### 4.6 How modular is it? What you'd change for common tasks

| You want to… | Change | Untouched |
|---|---|---|
| Use a real backend (Firebase, Supabase, a Go API) | Write one class implementing `WalkQuestRepository`; pass it in `bootstrap.dart` | All screens, rules, design |
| Use Health Connect / Apple Health instead of the pedometer | Write one class implementing `StepSource` | Everything else |
| Change how points are earned | `services/points/points_engine.dart` (and its test) | Screens update automatically |
| Add a dashboard metric | `services/insights/league_insights.dart` + one widget | State, data |
| Add a new tab or screen | A folder in `features/`, one entry in `home_shell.dart` | Existing features |
| Change colors, shapes or motion | `core/theme`, `core/design` tokens | Screens (they use tokens) |
| Add or edit demo content | `data/seed/seed_data.dart` | Everything else |

### Full file tree

```
lib/
├── main.dart                     # entry: edge-to-edge, start AppSession, runApp
├── bootstrap.dart                # AppSession: live (real steps) vs demo, reset data
├── app.dart                      # root widget: theme, dark mode, dynamic color
├── core/
│   ├── design/                   # the adaptive design layer (see section 3)
│   │   ├── platform.dart         # context.isCupertino, Design setting (iOS default)
│   │   ├── motion.dart           # spring tokens, SpringBuilder, PressableScale
│   │   ├── glass.dart            # Liquid Glass surface (iOS controls only)
│   │   ├── glass_tab_bar.dart    # floating, shrinking iOS tab bar
│   │   ├── adaptive_page.dart    # large-title page (M3 app bar / glass toolbar)
│   │   ├── adaptive_widgets.dart # AppCard, SectionHeader, segmented, sheets, dialogs
│   │   ├── progress.dart         # wavy (Android) / smooth (iOS) progress bar
│   │   ├── shapes.dart           # corner radii (controls 12, cards 16, hero 20)
│   │   ├── typography.dart       # emphasized type styles, tabular numbers
│   │   └── app_icons.dart        # Material vs Cupertino icons
│   ├── state/
│   │   ├── app_state.dart        # the single controller: business logic + rules
│   │   ├── app_scope.dart        # gives AppState to every screen (InheritedNotifier)
│   │   ├── app_settings.dart     # theme mode, color theme, design language
│   │   └── settings_store.dart   # saves appearance on the phone
│   ├── theme/
│   │   ├── app_theme.dart        # light/dark themes for both design languages
│   │   ├── app_palette.dart      # color themes: WalkQuest, Dusk, Lagoon, Rosewood
│   │   └── brand_colors.dart     # reward gold & streak colors (contrast-checked)
│   ├── utils/                    # date + number formatting helpers (plain Dart)
│   └── widgets/                  # shared UI: leaderboard, stat tile, progress bar...
├── data/
│   ├── models/                   # UserProfile, StepDay, Tournament, League, Reward... (plain Dart)
│   ├── repositories/
│   │   ├── walkquest_repository.dart   # storage interface
│   │   ├── in_memory_repository.dart   # holds data in memory (+ demo seed)
│   │   └── persistent_repository.dart  # saves steps/points/rewards on the phone
│   └── seed/seed_data.dart       # demo users, tournaments, leagues, rewards
├── services/
│   ├── points/                   # PointsEngine (rules), ActivityStats (km, kcal)
│   ├── insights/                 # LeagueInsights: company dashboard numbers + report
│   └── step_tracking/
│       ├── step_source.dart            # interface + tracking status
│       ├── pedometer_step_source.dart  # real sensor (package: pedometer)
│       ├── simulated_step_source.dart  # fake steps for demos
│       ├── step_delta.dart             # sensor totals -> new steps (pure, tested)
│       └── activity_permission.dart    # Android "Physical activity" permission (platform channel)
└── features/                     # one folder per area of the app
    ├── shell/                    # adaptive navigation (bar / rail / glass tab bar / sidebar)
    ├── dashboard/                # Today tab (+ step ring, weekly chart, sensor status)
    ├── tournaments/              # Compete tab + tournament detail
    ├── leagues/                  # Leagues tab, host league, league detail, company dashboard, sheets
    ├── rewards/                  # Rewards tab
    └── profile/                  # goal, stats, appearance (+ palette picker), presentation
android/app/src/main/kotlin/io/github/dabson31/walkquest/WalkQuestActivity.kt  # Android activity + permission channel
scripts/
├── create_keystore.ps1           # one-time release signing key
└── build_release.ps1             # test + build WalkQuest.apk (+ optional install)
test/
├── points_engine_test.dart       # rules
├── app_state_test.dart           # points, streak, redeeming, leagues, tier limits
├── step_delta_test.dart          # first launch, app closed, phone reboot
├── persistent_repository_test.dart # data survives a restart
├── league_insights_test.dart     # participation, trend, most improved, report
├── app_palette_test.dart         # iOS default, every theme builds, Dusk keeps its colors
└── widget_test.dart              # app boots in the iOS look and tabs switch
```

### Design choices

- **Few packages.** Three, all for the phone: `pedometer` (steps),
  `shared_preferences` (saving), `dynamic_color` (Android wallpaper colors). The
  Android "Physical activity" permission is requested with a small native platform
  channel (`android/app/src/main/kotlin/io/github/dabson31/walkquest/WalkQuestActivity.kt`) instead of a plugin.
- **Design tokens, not magic numbers.** Springs, shapes, type and colors come from
  `core/design` and the theme, so both platforms stay consistent.
- **One controller (`AppState`).** Easy to follow for an MVP. If it grows, split it per
  feature (e.g. `RewardsController`) behind the same pattern.
- **Interfaces at the edges.** `WalkQuestRepository` (storage) and `StepSource`
  (sensor) are the two seams where real implementations plug in.
- **Demo data uses real brand names (adidas, Nike, Decathlon, Starbucks, Fitness First, JBL, One Tree Planted) for illustration only.** WalkQuest is not affiliated with or endorsed by them; the employer companies in leagues (Northwind Co., Acme Health) are fictional. The same note is shown under the Rewards catalog.

---

## 5. Running it

Requires the Flutter SDK (Dart 3.12+).

```bash
flutter pub get
flutter test           # unit + widget tests
flutter analyze        # lints

flutter run            # pick a device
```

| Where you run it | What you get |
|---|---|
| Real Android / iPhone (USB or wireless debugging) | **Real step counting**, data saved on the phone; switch to demo data in Profile → Presentation |
| Android emulator / iOS simulator | Phone mode, but emulators have no step sensor: the status says *not available*. Use the *+1,000 test steps* button (debug builds only) or demo mode |
| Chrome / Windows / macOS | Demo mode (simulated steps, demo history) |
| Any device with `flutter run --dart-define=WALKQUEST_DEMO=true` | Demo mode, handy for presentations |

**On first launch on a phone:** Android asks for *Physical activity* permission, iOS
asks for *Motion & Fitness* access. Allow it, then walk. Steps start from **0 at
install time**: the app never claims steps you took before installing it.

---

## Install on your phone (release build)

The app is set up for a real release: app ID `io.github.dabson31.walkquest`, the
WalkQuest icon (adaptive, with a themed-icon layer for Android 13+), a branded launch
screen, and release signing.

### Android (from Windows)

1. **One-time: create your signing key** (keeps future updates installable):
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\create_keystore.ps1
   ```
   This creates `android/app/upload-keystore.jks` and `android/key.properties`
   (both git-ignored). Back them up with the password. Skip this step and the build
   uses the debug key, which is fine for a quick demo.
2. **On the phone:** Settings → About phone → tap *Build number* 7 times → Developer
   options → turn on **USB debugging**. Connect by USB and accept the prompt.
3. **Build and install:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\build_release.ps1 -Install
   ```
   It runs the tests, builds `WalkQuest.apk` in the project folder and installs it.
   No cable? Send `WalkQuest.apk` to the phone and open it (allow *Install unknown apps*).
4. **First launch:** allow **Physical activity**, then walk. Steps count from 0.

If you installed a debug build before, uninstall it first: the release build has a
new app ID (and a different signing key), so Android treats it as a separate app.

### iPhone

iOS builds need a Mac with Xcode (Apple doesn't allow building iOS apps on Windows).
On a Mac: open `ios/Runner.xcworkspace`, set your Apple ID team and a bundle ID under
*Signing & Capabilities*, connect the iPhone and run `flutter run --release`. With a
free Apple ID the app works for 7 days before it needs reinstalling.

### Demo-day checklist

- **Profile → Presentation → Demo data:** on = simulated steps, *Start walk* /
  *+1,000* buttons and two weeks of sample history (best for showing every screen);
  off = live step counting with your phone's sensor. Switching is instant.
- **Reset my data** (live mode) clears your steps, points and reward codes for a clean start.
- Want a build that's *always* in demo mode (e.g. a phone you hand to judges)?
  `scripts\build_release.ps1 -Demo`
- Pick your look in **Profile → Appearance**: light/dark, a color theme, and
  *Design* iOS / Android to show both design languages on one phone.
- Suggested flow: Today → Compete (Monthly Walk Cup) → Leagues → **Northwind → Company
  dashboard** → Copy weekly report → Rewards → redeem a reward.
- Turn on Do Not Disturb, set the screen timeout to 10 minutes, and charge the phone.

---

## 6. Extending the MVP

### Real step tracking (how it works)

**Package choice: [`pedometer`](https://pub.dev/packages/pedometer).** It reads the
phone's built-in step counter chip (Android `TYPE_STEP_COUNTER`, iOS CoreMotion),
works on both platforms, and is the most established option. Alternatives looked at:
`accurate_step_counter` and `steps_count` (Android only), `step_sync` (an
accelerometer algorithm, less accurate than the hardware counter).

**The sensor gives a running total since the phone booted**, not "steps today". So
`PedometerStepSource` saves the last total it saw and turns each new reading into
*new steps* with `stepDelta()`:

| Situation | Saved total | New reading | Steps credited |
|---|---|---|---|
| First launch | none | 48,210 | 0 (just remembers 48,210) |
| Walking with the app open | 48,210 | 48,247 | 37 |
| App was closed during a walk | 48,247 | 51,447 | 3,200 when you reopen |
| Phone rebooted | 51,447 | 150 | 150 |

Those new steps go through the same `AppState.addSteps()` as demo steps, so points,
streaks, tournaments and league challenges all update the same way.

**Saved on the phone** (`PersistentRepository`, via `shared_preferences`): the last
90 days of steps, your name, daily goal and points, and redeemed reward codes. It
wraps the in-memory repository, so swapping in a real backend later is still one class.

**Permissions** (already set up in this repo):
- Android: `ACTIVITY_RECOGNITION` in `android/app/src/main/AndroidManifest.xml`,
  requested at runtime through a small platform channel (`WalkQuestActivity.kt` ↔
  `activity_permission.dart`). If the user blocked it for good,
  tapping *Allow* opens the app's settings.
- iOS: `NSMotionUsageDescription` in `ios/Runner/Info.plist`. iOS shows its own prompt.

**Known limits of the hardware-counter approach:**
- Steps walked while the app is closed are credited to the day you **reopen** it. If
  you walk at night and open the app the next morning, they count for the new day.
  Reading per-day history from **Health Connect / Apple Health** (`health` package)
  would fix this. That's the next upgrade.
- Some phones (e.g. certain Samsung models) don't expose the step counter to apps.
- Steps aren't verified server-side yet, so they could be faked on a modified phone.
  Real prize tournaments would need that check.

### Adding a backend

Write a class that implements `WalkQuestRepository` (Firebase, Supabase, or your own
Go/REST API) and pass it to `AppState` in `app.dart`. Screens don't change. A real
backend would also handle accounts, verifying steps server-side (anti-cheat), real
leaderboards, payments for league plans, and partner reward codes.

### MVP limitations

- Your steps, points and rewards are saved on the phone only (no account or sync).
  Joined tournaments and hosted/joined leagues reset when the app restarts.
- Other walkers on leaderboards are demo data.
- League payments are simulated (no checkout).
- No sign-in or notifications.

### Roadmap ideas

Accounts and sync → Health Connect / Apple Health history → server-side step verification →
Stripe checkout for league plans → company admin web dashboard → push notifications
and reminders → partner portal for sponsors to create tournaments.
