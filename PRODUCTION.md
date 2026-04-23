# Mavio — Production PRD (Current Build)

This document describes the **current production-level features**, the **dynamic behavior**, and **every backend endpoint / table** that the app uses.

## APK vs browser prototype (read this first)

| What you edit | Ships in `app-release.apk`? | Notes |
|----------------|-----------------------------|--------|
| **`lib/**` (Dart)** | **Yes** | Only code under `lib/` is compiled into the Flutter app. |
| **`pubspec.yaml`**, **`android/**`**, **`ios/**`**, assets declared in pubspec | **Yes** | Native config + bundled assets. |
| **Standalone HTML/JSX at repo root** (none in repo currently) | **No** | If you add a browser-only prototype later, it still **will not** ship in the APK unless you port it to **`lib/`**. |
| **`UI_PRD.md`**, other root markdown | **No** | Documentation only. |

**HTTP endpoints used by the real app** are defined in **`lib/config/env.dart`** (`sendOtpUrl`, `getFeedUrl`, `trackInteractionUrl`) and consumed from **`lib/services/auth_service.dart`**, **`lib/providers/feed_provider.dart`**, **`lib/services/feed_service.dart`**, **`lib/services/interaction_service.dart`** (see **Backend integrations** below).

**Image prompt / image-gen flows** are not in this repo unless implemented under **`lib/`** (and optionally wired to a real image API).

## Core product

- **3-tab app shell**: Home, Explore, Profile
- **Telugu-first UX**: typography + content discovery optimized for Indian languages
- **Authentication**: phone OTP (Supabase Auth), with a **debug QA path** for a single test number (see below)
- **Session routing**: cold start uses `supabase.auth.currentSession` on the splash screen; router respects **profile hydration** and **onboarding** so logged-in users are not bounced incorrectly
- **Personalization**: language selection + interest categories (onboarding, max 3 interests)
- **Content feed**: primary experience is a **section-based Home hub** (horizontal previews + “View All” full-screen vertical feed); optional **category / trending / search overlay** filters driven from Explore
- **Engagement actions**: like, share, download/save, wallpaper, edit (where applicable) — **card UI and right-side action rail are stable product surfaces**
- **Settings**: language + interests management, sign out

## Screens & dynamic behavior

### Splash

- Animated brand splash with progress bar.
- **End-of-splash routing** (source of truth for first paint after splash):
  - **`supabase.auth.currentSession` present** → `userProfileProvider.loadProfile()` then:
    - **Onboarded** → `/home`
    - **Not onboarded** (or no profile row yet) → `/language`
  - **No session** + **preview mode** → `/home` (browse without account)
  - **No session** + not preview → `/login`
- GoRouter still enforces auth/onboarding on deep links and tab switches; see **Router** below.

### Router (GoRouter)

- Listens to: **auth state**, **preview mode**, **`UserProfileSession`** (profile + `loadAttempted`).
- **Logged out**: only `/`, `/login`, `/otp` unless **preview** is on (then `/home`, `/language`, `/interests`, `/wallpaper`, `/edit` allowed without session).
- **Logged in on `/login` or `/otp`**: after `loadAttempted`, send to `/language` if not onboarded else `/home`.
- **Logged in on `/language` or `/interests`**: if onboarded and `extra != 'settings'`, redirect to `/home` (prevents redoing onboarding).
- **Shell routes** (`/home`, `/home/explore`, `/home/profile`): if `loadAttempted` and user is **not** onboarded (or profile missing), redirect to `/language`.
- **`/language` and `/interests`** use a **fade** page transition.

### Login (Phone)

- Validates Indian 10-digit mobile numbers.
- **Release build** sends OTP via backend (Supabase edge function).
- UI matches the prototype (glow, spacing, typography).

### OTP

- Auto-advances through 6 digit boxes.
- Supports paste of 6 digits.
- Auto-verifies when 6 digits are complete.
- Resend countdown and resend action.
- **Real OTP success**: clears **preview mode** so QA preview never overrides a real session, then `loadProfile()` and navigates to `/language` or `/home` based on onboarding.

**QA test path (non-production auth bypass)**

- Only for phone: `9999999999`
- Only for OTP: `000000` (from `AppConstants.testOtpBypass`)
- Sets **preview mode** and goes to `/home` **without** a Supabase session (session flow above still applies on next cold start).

### Onboarding

- **Flow**: Splash → Login → OTP → **Language** → **Interests** → Home (no separate “religion” step in app).
- **Language**: saved to `user_profiles.language_id`.
- **Interests**: **max 3** categories → `user_interests` (upsert/delete as user changes selection).
- **Finish**: `user_profiles.is_onboarded = true`, then **`loadProfile()`** again so router/session state match, then navigate to `/home` (or pop if `source == 'settings'`).

### Home

- **Not** a single vertical tabbed feed by default: **structured hub** with up to **five** sections (only sections with content / policy are shown):
  1. **Time-based** (morning / afternoon fun / evening calm) — client-side tagging on cached cards
  2. **Trending** — prefers `is_trending` from API when enough flags exist; else engagement-ranked slice of the same cache
  3. **Based on your interests** — matches `user_interests` category IDs; if none, shows a generic slice + copy nudging users to pick interests
  4. **Festivals** — `isFestival` / festival meta from cards (section omitted if empty)
  5. **Entertainment** — merged signal for cinema / heroes / heroines / dialogues (slug + tags); section omitted if empty
- **Greeting** (top): time-of-day buckets (e.g. morning, breakfast/lunch prompts, break, evening, relax) via `GreetingWidget` / `mavioTimeBucketGreeting()`.
- Each section: **title**, **horizontal preview** (same card preview component family as before), **“View All”** → full-screen **vertical `PageView`** reusing **`FeedCard`** (snapping, same action rail).
- **Pull-to-refresh**: reloads feed and **clears** the optional **search overlay** (see Explore → Home).
- **Slow / offline / empty**: shimmer while first load; dedicated empty and error states with retry.
- **Explore → Home**: `exploreNavIntentProvider` + optional `homeSearchOverlayProvider` (client substring match on category/tags/occasions for “search” intents). Applied on first Home open **and** via **`ref.listen`** when user returns from Explore so filters still apply if the Home route remounts.

### Explore

- Sticky header + **search** (`TextInputAction.search`, **`onSubmitted`** → navigates Home with a **search overlay** intent; structure ready for richer / fuzzy search later).
- **Jump in** intent chips: Good Morning, Love, Motivation, Devotional, Festivals — resolve to **category** when slug/name match loaded `categories`, else **search overlay** on Home.
- **Occasion chips**: same pattern — “All” clears feed filters + overlay and goes Home; others map to category or search.
- **Trending this week**: horizontal mini-cards; **See all** → trending feed intent; each mini-card tap → **search** from tag/category.
- **Trending searches**: dynamic chips from **recent feed tags** (with fallback list); tap → Home with search overlay.
- **Festivals rail** + **suggestions**: every row/chip performs **navigate + filter/search** (no dead UI).
- **Category grid**: sets `category_id` filter on the feed notifier and opens Home.

### Profile

- Dynamic stats (liked count, saved count, etc).
- Segmented content grids:
  - Liked: derived from `user_likes` set + current feed cards
  - Saved: derived from local downloads store (Hive)
  - Shared: placeholder UI (tracking is recorded, but dedicated shared list is not yet implemented)
- Settings sheet:
  - Language → navigates to language screen (`extra: 'settings'`)
  - Interests → navigates to interests screen (`extra: 'settings'`)
  - Downloads → switches to Saved segment
  - Sign out → Supabase sign out, **preview mode off**, **`userProfileProvider.reset()`** (clears profile cache until next load)

## Backend integrations (ALL endpoints & data sources)

### Supabase Edge Functions (HTTP)

1) **Send OTP**

- **URL**: `Env.sendOtpUrl`
- **Method**: `POST`
- **Body**: `{ "phone": "+91XXXXXXXXXX" }`
- **Used by**: `AuthService.sendOtp()`

2) **Get Feed**

- **URL**: `Env.getFeedUrl` (and `FeedNotifier` invokes function **`get-feed`** via Supabase client)
- **Method**: `GET`
- **Query params**:
  - `page` (int)
  - `limit` (int)
  - `category_id` (optional string; omitted when cleared)
  - `sort=trending` (sent when app feed state is in **trending** mode — align with your edge function if the param name differs)
  - `occasion` (optional string, if used by backend)
- **Response meta**: may include `today_festival` etc.; cards may include **`is_trending` / `trending`** for the Trending section logic
- **Used by**: `FeedService.getFeed()` (`feed_service.dart`), called from `FeedNotifier` (`feed_provider.dart`) — single HTTP path with **`AppConstants.networkTimeout`**

3) **Track Interaction**

- **URL**: `Env.trackInteractionUrl`
- **Method**: `POST`
- **Headers**: `Authorization: Bearer <user_jwt>`, `apikey`
- **Body**: `{ "card_id": "<id>", "action": "view|like|unlike|share|download|edit" }`
- **Used by**: `lib/services/interaction_service.dart` (`InteractionService.trackInteraction`)

### Supabase Auth (SDK)

- **Verify OTP**: `supabase.auth.verifyOTP(...)`
- **Sign out**: `supabase.auth.signOut()`
- **Auth state**: `supabase.auth.onAuthStateChange`
- **Session check**: `supabase.auth.currentSession` (splash + ongoing session behavior)

### Supabase Postgres tables (direct queries via SDK)

1) `languages`

- **Read**: list active languages for onboarding/profile display.
- **Used by**: `languagesProvider`

2) `categories`

- **Read**: list active categories for Explore + Interests.
- **Used by**: `categoriesProvider`

3) `user_profiles`

- **Read**: load profile after login / splash (`UserProfileSession`: `profile` + `loadAttempted`).
- **Write**: update language, set onboarded.
- **Used by**: `userProfileProvider` notifier

4) `user_interests`

- **Upsert/Delete**: store up to 3 category IDs.
- **Used by**: `userInterestsProvider` notifier

5) `user_likes`

- **Select/Upsert/Delete**: like state per user/card.
- **Used by**: `likedCardsProvider` notifier

### Local persistence

- **Downloads (Saved cards)**: Hive box `AppConstants.downloadsBox`
- Stores a JSON blob per saved card with downloaded timestamp.
- Used by `DownloadService` + `downloadsProvider`.

### In-app navigation state (not server)

- **`exploreNavIntentProvider`**: one-shot **trending / category / search** when leaving Explore for Home.
- **`homeSearchOverlayProvider`**: optional **client-side substring filter** on the cached Home card list (cleared on refresh / explicit clear).

## Production build outputs

- **Android APK (release)**: `build/app/outputs/flutter-apk/app-release.apk` — built with `flutter build apk --release` from **`lib/`** + platform folders above.
- **Web (release)**: `build/web` — also Flutter-compiled output, not the standalone HTML shell.
