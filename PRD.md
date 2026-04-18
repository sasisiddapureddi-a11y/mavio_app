# Mavio — Product Requirements Document

**Version:** 1.0  
**Platform:** Android (Flutter)  
**Backend:** Supabase  
**Last updated:** 2026-04-18  

---

## 1. Product Overview

Mavio is a **vernacular content platform** for Indian users. It delivers daily quotes, wishes, festival greetings, and motivational cards in regional languages (Telugu, Hindi, Tamil, Kannada, Malayalam, Marathi, Bengali, English). Users scroll through a vertical feed of visual content cards, personalise them, and share them on WhatsApp and other platforms.

### Core Value Proposition
- Content in the user's own language, every day
- One-tap personalisation and sharing
- No sign-up friction — users can browse as a guest before logging in

---

## 2. Target Users

| Segment | Description |
|---|---|
| Primary | Indian smartphone users aged 18–45 who share wishes and quotes on WhatsApp daily |
| Secondary | Regional language creators and small business owners wanting branded content |

---

## 3. Tech Stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter 3.41.7 / Dart 3.11.5 |
| State management | Riverpod 2.x (StateNotifierProvider, FutureProvider, StreamProvider, Provider) |
| Navigation | GoRouter 13.x with ShellRoute |
| Backend / Auth | Supabase (Postgres + Auth + Edge Functions) |
| Local storage | Hive Flutter (download history) |
| Image caching | cached_network_image |
| Font | Google Fonts — DM Sans |
| Sharing | share_plus |
| Gallery save | gal |
| Image picker | image_picker |
| HTTP client | http (dart) |
| Shimmer loader | shimmer |
| Date formatting | intl |
| Temp file path | path_provider |

### Supabase Edge Functions

| Function | Purpose |
|---|---|
| `send-otp` | Send OTP SMS to the user's phone via Supabase Auth |
| `get-feed` | Return paginated content cards, festival of the day, filtered by category |
| `track-interaction` | Record like / share / download / edit / view events per card per user |

---

## 4. App Architecture

### Navigation (GoRouter)

```
/                  → SplashScreen
/login             → LoginScreen
/otp               → OtpScreen (phone passed as extra)
/language          → LanguageScreen (fromSettings flag via extra)
/interests         → InterestsScreen (fromSettings flag via extra)

ShellRoute (AppShell — persistent bottom nav)
  /home            → HomeScreen
  /home/explore    → ExploreScreen
  /home/downloads  → DownloadsScreen
  /home/profile    → ProfileScreen

/edit              → EditCardScreen (CardModel passed as extra)
```

### Auth Redirect Logic

The router has a central redirect function that runs on every navigation and every auth/preview-mode state change:

1. **No user + preview mode OFF** → any route outside auth screens is redirected to `/login`
2. **No user + preview mode ON** → `/home/*`, `/language`, `/interests` are allowed (guest browsing)
3. **User logged in + on `/login` or `/otp`** → redirected to `/home` (if onboarded) or `/language` (if not)
4. **User logged in + elsewhere** → allowed through

### State that drives the router

| Provider | Type | Purpose |
|---|---|---|
| `authStateProvider` | StreamProvider\<AuthState\> | Supabase auth stream; triggers router re-evaluation on sign-in / sign-out |
| `previewModeProvider` | StateProvider\<bool\> | True when user pressed "Preview without login"; false after sign-out |

---

## 5. Screens & Features

---

### 5.1 Splash Screen (`/`)

**What it does**
- Shows the Mavio logo with a scale + fade animation (2 s)
- Displays a progress bar that fills from 0 → 68 % during the animation
- Shows a pulsing "LOADING" label
- After 2.2 s: checks `supabase.auth.currentUser`
  - If no user → navigate to `/login`
  - If user exists → load user profile → navigate to `/language` (not onboarded) or `/home` (onboarded)
- Falls back to `/login` on any error

**Design tokens**
- Background: `inkDeep` (#0A0714)
- Logo: 88 px, brand gradient saffron (#FF6B00 → #F5A623)
- Tagline: Telugu + English ("మావియో • Your Content, Your Language")
- Ambient orbs (top-right saffron, bottom-left purple)

---

### 5.2 Login Screen (`/login`)

**What it does**
- Phone number entry (10-digit, India `+91` prefix enforced)
- "Send OTP →" button calls the `send-otp` Supabase edge function
- On success: navigates to `/otp` with the phone number as GoRouter `extra`
- Inline error message shown if OTP fails or phone is invalid (< 10 digits)
- Loading spinner inside the button while request is in-flight
- "Preview without login →" link: sets `previewModeProvider = true`, navigates to `/home`

**Validation**
- Accepts digits only (FilteringTextInputFormatter)
- Must be exactly 10 digits before the Send button is active

**Backend call**
```
POST  /functions/v1/send-otp
Headers: Authorization: Bearer <anon-key>, apikey: <anon-key>
Body: { "phone": "+91XXXXXXXXXX" }
Expected response: HTTP 200
```

---

### 5.3 OTP Screen (`/otp`)

**What it does**
- 6-box OTP entry (one digit per box, auto-advances focus)
- Filled boxes highlight in saffron; active box has a soft border glow
- Auto-submits when all 6 digits are entered
- "Verify & Continue" button also submits manually
- Countdown timer: 30 seconds before "Resend" becomes active
- On successful OTP verification:
  - Loads user profile from `user_profiles` table
  - Navigates to `/language` if profile is missing or `is_onboarded = false`
  - Navigates to `/home` if fully onboarded
- Error message shown on invalid OTP
- Back button: navigates to `/login` (uses `context.go`, not `context.pop`, to avoid navigation stack errors)

**Backend call**
```
supabase.auth.verifyOTP(phone, token, type: sms)
```

---

### 5.4 Language Screen (`/language`)

**Two contexts this screen is used in:**

| Context | How opened | Back button | Continue button |
|---|---|---|---|
| Onboarding (step 1 of 2) | Router redirect after OTP | `context.pop()` (goes to OTP or login) | `context.go('/interests')` — moves to step 2 |
| Settings (from Profile) | `context.push('/language', extra: 'settings')` | `context.pop()` → back to Profile | `context.pop()` → back to Profile |

**What it does**
- Loads language list from `languagesProvider` (Supabase `languages` table)
- Single-select: user taps a language tile to select it
- Selected tile highlights in saffron border + glow
- Continue button is disabled until a language is selected
- On continue: calls `userProfileProvider.updateLanguage(selectedId)` which upserts to `user_profiles`

**Supported languages (hard-coded native names)**

| Code | Name | Native |
|---|---|---|
| te | Telugu | తెలుగు |
| hi | Hindi | हिंदी |
| ta | Tamil | தமிழ் |
| kn | Kannada | ಕನ್ನಡ |
| ml | Malayalam | മലയാളം |
| en | English | English |
| mr | Marathi | मराठी |
| bn | Bengali | বাংলা |

---

### 5.5 Interests Screen (`/interests`)

**Two contexts (same pattern as Language Screen):**

| Context | Continue (Enter) behaviour |
|---|---|
| Onboarding (step 2 of 2) | `addInterest` for each selected, `setOnboarded`, navigate to `/home` |
| Settings (from Profile → My Interests) | `addInterest` for each selected, `setOnboarded`, `context.pop()` |

**What it does**
- Loads category list from `categoriesProvider`
- User can select **up to 3 categories**
- 3-segment progress bar fills as selections are made
- Selected category tiles highlighted with the category's brand colour
- Unselected tiles are dimmed to 40 % opacity once 3 are chosen
- "Enter Mavio →" button disabled until at least 1 interest is selected
- On enter: calls `userInterestsProvider.addInterest(catId)` for each, then marks profile as onboarded

---

### 5.6 Home Screen (`/home`)

**Layout**
```
Full-screen stack:
  ┌─────────────────────────────┐
  │  Header (gradient overlay)  │  ← positioned top
  │  ┌──────────────────────┐   │
  │  │ Logo    [🔍] [🔔]    │   │
  │  └──────────────────────┘   │
  │  Category Tabs (scrollable) │
  ├─────────────────────────────┤
  │                             │
  │     PageView (vertical)     │  ← fills screen
  │        Feed Cards           │
  │                             │
  ├─────────────────────────────┤
  │  Progress Rail (right edge) │  ← positioned right-center
  └─────────────────────────────┘
  [Bottom nav — from AppShell]
```

**Feed Loading**
- On mount: `feedProvider.loadFeed()` is called via `addPostFrameCallback`
- Pagination: when user scrolls to the last 3 cards, `loadMore()` is called automatically
- Page change: every new card visible triggers a `trackInteraction(cardId, 'view')` call

**Feed States**

| State | What user sees |
|---|---|
| Loading (empty feed) | Full-screen shimmer placeholder |
| Loaded | PageView with cards |
| Error (no cards) | Error icon + "Couldn't load content" + "Try again" button |
| Empty (no cards, no error) | Empty state icon + "No content yet" message |

**Festival Banner**
- If the backend returns a `today_festival` in the feed meta, a FestivalBanner is inserted as the **first page** of the PageView
- Banner shows: festival name in Telugu + English, a "🎊 Share Wishes" button
- Background: festive gradient (dark red → orange → saffron)

**Header**
- Mavio logo (30 px) + "Mavio" text on the left
- Search icon (🔍): navigates to `/home/explore`
- Bell icon (🔔): opens Notification bottom sheet
- Gradient overlay from top so the header is always readable over any card

**Category Tabs**
- Horizontal scrollable pill tabs below the header
- First two tabs are always static: "For You", "Trending"
- Remaining tabs loaded dynamically from `categoriesProvider`
- Tapping "For You": `feedProvider.filterByCategory(null)` — clears filter, reloads feed
- Tapping "Trending": same as For You (currently maps to null filter; can be updated to trending endpoint)
- Tapping any category tab: `feedProvider.filterByCategory(categoryId)` — reloads feed filtered to that category
- Active tab shown with saffron gradient background; inactive tabs show ghost style

**Progress Rail**
- Vertical column of pill indicators on the right edge
- Shows up to 10 indicators (clamped to max 10)
- Active indicator: saffron, 24 px tall
- Inactive indicators: white 20 % opacity, 5 px tall
- Animates with 300 ms duration on page change

**Notification Sheet (bottom sheet)**
- Opens via `showModalBottomSheet` with `DraggableScrollableSheet`
- Initial height: 55 % of screen; draggable 35 %–85 %
- Contains:
  - Drag handle at top
  - "Notifications" title + "Mark all read" label
  - List of mock notification items (currently static, not wired to real data)
- Notification item fields: icon, colour, title, subtitle, timestamp, unread dot

> **Note:** Notification data is currently static/mock. Real notification integration (FCM/push) is planned for a future release.

---

### 5.7 Feed Card

Each card is a full-screen page in the vertical PageView.

**Card Layers (back to front)**
1. Background image (`CachedNetworkImage`, `BoxFit.cover`)
2. Fallback: if image fails or URL is empty — category-coloured gradient + text content
3. Bottom gradient overlay (300 px, black 80 % → transparent)
4. Festival badge (top-left): shown if `card.isFestival == true`
5. Category tag (top-center): `{emoji}  {CATEGORY NAME}`
6. "mavio" watermark (bottom-right, very faint italic)
7. Right action rail — `CardActions` widget
8. Bottom author strip
9. Scroll hint arrow (first card only, animated bounce)

**Text Content Fallback** (when no image URL)
- Gradient background using category colour
- Pattern overlay (subtle dot grid, 4.5 % opacity)
- Quote text: `card.tags.first` shown in quotes, centred

**Bottom Author Strip**
- Mavio "M" logo badge (brand gradient square)
- "Mavio Official" label
- `{category.name} · {language.name}` sub-label
- "Follow" pill button (currently static, no action — placeholder for creator follow feature)

**Scroll Hint (first card only)**
- "SCROLL UP" label + chevron icon
- Bounces up and down continuously using an animation controller
- Only visible on the first card (index == 0)

---

### 5.8 Card Actions (Right Rail)

Four action buttons stacked vertically on the right side of each card.

| Button | Icon | Action |
|---|---|---|
| Like | Heart (fills red when liked) | Toggle like state locally + `trackInteraction('like'/'unlike')` |
| Share | Share icon | Download image to temp dir → `Share.shareXFiles` (native share sheet); fallback: share URL. Tracks 'share' |
| Save | Download icon | Download image → `Gal.putImage` (save to gallery) + add to `downloadsProvider` + show snackbar. Tracks 'download' |
| Edit | Edit icon | `context.push('/edit', extra: card)` — opens Edit Card screen. Tracks 'edit' |

**Like state** is held in `likedCardsProvider` (a `StateProvider<Set<String>>`) in memory. It is not persisted across app restarts in the current version.

**Save snackbar:** "Saved to gallery!" (saffron background, 2 s). Error snackbar: "Download failed" (red).

**Backend call (all interactions)**
```
POST /functions/v1/track-interaction
Headers: Authorization: Bearer <token or anon-key>, apikey: <anon-key>
Body: { "card_id": "...", "action": "view|like|unlike|share|download|edit" }
```

---

### 5.9 Edit Card Screen (`/edit`)

Reached via `context.push('/edit', extra: card)` from the feed card's Edit button.

**What it does**
- Shows a live preview of the card (280 px tall, rounded corners)
- User can:
  1. Type a **wish message** (pre-filled with first tag from card)
  2. Type their **name** ("From…")
  3. **Upload a friend's photo** from the device gallery — displayed as a circular overlay on the card preview
  4. **Download** the card image to the device gallery
  5. **Share on WhatsApp** (or any app) — downloads image to temp dir, opens native share sheet with message text; falls back to URL share

**Live preview updates** as the user types — the message and name appear on the card preview in real time.

**Watermark** — "mavio" italic text appears faintly in the bottom-right of the card preview (branding).

**Back button** — `Navigator.of(context).pop()` (standard pop; Edit screen is pushed, not go'd)

---

### 5.10 Explore Screen (`/home/explore`)

**Layout**
```
Header: "Explore" title + search bar
Body: 
  If query empty → DefaultContent (Occasions + Category grid)
  If query typed → SearchResults (matched occasions + categories + related)
  If no matches → NoResults (all categories shown below message)
```

**Search Behaviour**

| Scenario | What shows |
|---|---|
| Query is empty | Default view: Occasions section + Browse Categories grid |
| Query matches occasion label | Matching occasion chips shown first |
| Query matches category name | Matching category tiles shown |
| Query matches some words (fuzzy) | "Related Content" section: categories whose name contains any word from the query |
| No matches at all | "No results for '…'" + all categories listed below |

- Search is **live** — filters on every keystroke (no submit needed)
- Clear (×) button appears when query is non-empty
- All matching results are tappable → calls `feedProvider.filterByCategory(categoryId)` + `context.go('/home')`

**Occasions (12 static chips)**
Birthday, Wedding, Good Morning, Good Night, Graduation, Anniversary, Success, Love, Devotional, Funny, Motivation, Friendship

Tapping any occasion chip navigates to home (currently with no category filter; future: map occasion to category).

**Category Grid**
- 2-column grid, 1.5 aspect ratio per tile
- Each tile: emoji (26 px) + category name, coloured border matching category colour
- Tapping: filters feed and navigates home

---

### 5.11 Downloads Screen (`/home/downloads`)

**What it does**
- Displays all cards the user has saved to the gallery via the Save action
- Cards stored locally in **Hive** (key: `downloads`, `CardModel` serialised)
- Loaded on mount via `downloadsProvider.loadDownloads()`

**Filter tabs (3-segment animated toggle)**

| Tab | Filter |
|---|---|
| All | All downloaded cards |
| Today | Cards whose `createdAt` date matches today |
| This Week | Cards downloaded in the last 7 days |

**Grid display**
- 2-column grid, 0.75 aspect ratio (portrait thumbnails)
- Each tile: `CachedNetworkImage` thumbnail, gradient overlay, category name + formatted date (`MMM d, h:mm a`)
- Fallback: category emoji centred on a dark card background

**Delete a download**
- Long press on any tile → confirmation dialog: "Remove download?"
- Confirm: calls `downloadsProvider.removeDownload(cardId)` (removes from Hive)

**Empty state**
- Download icon + "No downloads yet" + "Save cards from your feed to access them offline"

---

### 5.12 Profile Screen (`/home/profile`)

**What it shows**
- Avatar: circular gradient (brand colours), initial letter derived from the user's phone number (last digit, uppercased)
- Phone number displayed below avatar
- Settings list

**Settings Rows**

| Row | Value | Action |
|---|---|---|
| Language | Current language name from `languagesProvider` | `context.push('/language', extra: 'settings')` |
| My Interests | "{n} selected" or "None selected" | `context.push('/interests', extra: 'settings')` |
| Notifications | Toggle switch | Toggles `_notifications` boolean locally (UI state only; not wired to push notification preferences in current version) |
| About Mavio | — | Placeholder; no action currently |

**Sign Out**
1. Confirmation dialog: "Sign Out?" → Cancel / Sign Out
2. On confirm:
   - Sets `previewModeProvider = false`
   - Calls `supabase.auth.signOut()`
   - Router redirect automatically fires, sees user=null + previewMode=false → redirects to `/login`
3. No explicit `context.go` call needed — the router handles it

---

## 6. Data Models

### CardModel

| Field | Type | Source |
|---|---|---|
| id | String | `id` |
| imageUrl | String | `image_url` |
| thumbUrl | String | `thumb_url` or `image_url` |
| category | CategoryModel | `category` (nested object) |
| language | LanguageModel | `language` (nested object) |
| festival | FestivalModel? | `festival` (nested object, nullable) |
| occasions | List\<String\> | `occasions` array |
| tags | List\<String\> | `tags` array |
| priority | int | `priority` |
| stats | CardStats | root-level `like_count`, `share_count`, etc. |
| isLiked | bool | `is_liked` |
| isFestival | bool | `is_festival` or festival != null |
| createdAt | DateTime | `created_at` |

### CategoryModel

| Field | Type |
|---|---|
| id | String |
| slug | String |
| name | String |
| emoji | String |
| colorHex | String |
| color | Color (derived from colorHex) |

### LanguageModel

| Field | Type |
|---|---|
| id | String |
| code | String (ISO 639-1) |
| name | String |

### FestivalModel

| Field | Type |
|---|---|
| id | String |
| name | String (English) |
| teluguName | String |
| date | String |
| imageUrl | String |

### UserProfileModel

| Field | Type |
|---|---|
| id | String (Supabase user UUID) |
| phone | String |
| languageId | String? |
| isOnboarded | bool |

---

## 7. Backend Integration

### Authentication — Supabase OTP

- All edge function calls include both `Authorization: Bearer <token>` and `apikey: <anon-key>` headers
- Authenticated users send their session `accessToken`
- Unauthenticated / guest calls use the anon key as the Bearer token
- `signOut()` uses Supabase's local scope — clears the local session immediately

### Feed API (`get-feed` edge function)

**Request**
```
GET /functions/v1/get-feed?page=0&limit=20&category_id=<optional>
```

**Response shape**
```json
{
  "data": [ ...CardModel objects... ],
  "meta": {
    "has_more": true,
    "today_festival": { ...FestivalModel... } | null
  }
}
```

**Pagination:** `page` starts at 0 and increments; `limit` defaults to 20.

### Interaction Tracking (`track-interaction` edge function)

```
POST /functions/v1/track-interaction
Body: { "card_id": "...", "action": "view|like|unlike|share|download|edit" }
```

Currently called fire-and-forget (errors are silently swallowed). The data is used to personalise the feed in future versions.

---

## 8. Design System

### Colours

| Token | Hex | Usage |
|---|---|---|
| `saffron` | #FF6B00 | Primary action colour, active states |
| `gold` | #FFB800 | Secondary accent, festival badge |
| `inkDeep` | #0A0714 | App background |
| `inkSurf` | #1C1730 | Card surfaces, dialog backgrounds |
| `inkCard` | #241F3A | Elevated card backgrounds |
| `glass` | white 6 % | Frosted glass panels |
| `glassBorder` | white 9 % | Frosted glass borders |
| `textSecondary` | white 60 % | Secondary labels |
| `textMuted` | white 35 % | Placeholder / hint text |
| `saffronDim` | saffron 18 % | Active tab / liked button background |

### Typography
- Font: **DM Sans** (Google Fonts)
- Scale: 9 px (tiny labels) → 44 px (splash title)
- Weight range: 400 (body) → 700 (headings, CTAs)

### Gradients
- `brand`: saffron → amber (top-left → bottom-right) — used on all primary CTAs
- `festive`: dark-red → crimson → orange → saffron — festival banner
- `inkDeep`: deep purple gradient — backgrounds
- `c1–c6`: category-specific dark gradients — card fallback backgrounds

---

## 9. Navigation Button Reference

A complete map of every tappable element and what it does.

### Splash
| Element | Action |
|---|---|
| (auto) | After 2.2 s → `/login` or `/language` or `/home` |

### Login
| Element | Action |
|---|---|
| Send OTP → | POST to `send-otp`, navigate to `/otp` |
| Preview without login → | `previewModeProvider = true`, go to `/home` |

### OTP
| Element | Action |
|---|---|
| ← Back | `context.go('/login')` |
| Digit boxes | Auto-submit when all 6 filled |
| Verify & Continue | `supabase.auth.verifyOTP` → go to `/language` or `/home` |
| Resend (after 30 s) | Re-calls `sendOtp`, resets countdown |

### Language (Onboarding / Settings)
| Element | Action |
|---|---|
| ← Back | `context.pop()` |
| Language tile | Select language |
| Continue → | Save language → go to `/interests` (onboarding) or `pop()` (settings) |

### Interests (Onboarding / Settings)
| Element | Action |
|---|---|
| ← Back | `context.pop()` |
| Category tile | Toggle selection (max 3) |
| Enter Mavio → | Save interests + mark onboarded → go to `/home` (onboarding) or `pop()` (settings) |

### Home
| Element | Action |
|---|---|
| 🔍 Search button | `context.go('/home/explore')` |
| 🔔 Bell button | Opens Notification bottom sheet |
| Category tab | Reload feed filtered to that category |
| Swipe up on feed | Go to next card (PageView) |
| Progress rail | Visual only |

### Feed Card (right rail)
| Element | Action |
|---|---|
| Like ♥ | Toggle like + track interaction |
| Share | Download image → native share sheet |
| Save ⬇ | Download image → gallery + add to Hive + snackbar |
| Edit ✏ | `context.push('/edit', extra: card)` |

### Edit Card
| Element | Action |
|---|---|
| ← Back | `Navigator.pop()` |
| Card preview (circle area) | Open gallery picker for friend photo |
| Wish message field | Live preview update |
| Name field | Live preview update |
| Upload from gallery | `ImagePicker.pickImage` |
| ⬇ Download | Download original image to gallery |
| 💬 Share on WhatsApp | Download image → native share sheet |

### Explore
| Element | Action |
|---|---|
| Search bar | Live-filter occasions and categories |
| × Clear button | Clear query |
| Occasion chip | Go to `/home` (category filter cleared) |
| Category tile | `feedProvider.filterByCategory(id)` + go to `/home` |

### Downloads
| Element | Action |
|---|---|
| All / Today / This Week tabs | Filter local downloads list |
| Long press on tile | Confirm delete dialog |

### Profile
| Element | Action |
|---|---|
| Language row | `context.push('/language', extra: 'settings')` |
| My Interests row | `context.push('/interests', extra: 'settings')` |
| Notifications toggle | Toggle UI state (local only) |
| About Mavio row | No action (placeholder) |
| Sign Out | Confirm dialog → `signOut()` → router redirects to `/login` |

### AppShell (persistent bottom nav)
| Tab | Route |
|---|---|
| Home | `/home` |
| Explore | `/home/explore` |
| Downloads | `/home/downloads` |
| Profile | `/home/profile` |

---

## 10. Current Limitations & Placeholder Features

The following items are implemented as UI/stubs and need backend or product decisions before they are fully functional.

| Feature | Current State | What's Needed |
|---|---|---|
| Notifications | Static mock data (4 hard-coded items) | FCM token registration, Supabase notification table, push delivery |
| "Mark all read" | Label only, no tap action | Backend read/unread state per user |
| "Trending" tab | Maps to null filter (same as For You) | Separate trending algorithm / endpoint |
| "Follow" button on feed card | Static label, no action | Creator follow / user system |
| "About Mavio" in Profile | Empty tap handler | Content / web view for legal + about page |
| Notification toggle in Profile | UI toggle, not wired to push | Push permission request + Supabase preference save |
| Like state persistence | In-memory only; resets on restart | Persist to `user_interactions` table |
| Occasion chips → feed | Navigates to home, no filter applied | Map occasion keywords to category IDs |
| Festival "Share Wishes" button | No tap action | Navigate to filtered festival card feed |
| "Edit & Download" (friend photo) | Local image overlay (not composited) | Server-side or client-side image compositing |

---

## 11. Error Handling

| Error | Behaviour |
|---|---|
| Supabase / Hive init failure | App shows a simple error screen with the error message; never crashes silently |
| Feed load failure | Shows `_ErrorFeed` with "Try again" retry button |
| OTP send failure | Inline error: "Failed to send OTP. Please try again." |
| OTP verification failure | Inline error: "Invalid OTP. Please try again." |
| Image load failure (feed card) | Category-gradient placeholder with emoji |
| Image load failure (downloads) | Category emoji centred on dark background |
| Download/share failure | Snackbar: "Download failed" |
| Gallery save failure | Snackbar: "Download failed" |
| Navigation errors | GoRouter error builder: "Page not found" on dark background |
| Any unhandled platform error | `PlatformDispatcher.onError` catches and logs; returns `true` to suppress crash |

---

## 12. Key Files Reference

```
lib/
├── main.dart                        # App entry, Supabase + Hive init
├── config/
│   ├── env.dart                     # Supabase URL + anon key + edge function URLs
│   ├── router.dart                  # GoRouter config, redirect logic
│   ├── supabase_config.dart         # Supabase singleton
│   └── theme.dart                   # Colors, gradients, typography
├── models/
│   ├── card_model.dart
│   ├── category_model.dart
│   ├── festival_model.dart
│   ├── language_model.dart
│   └── user_profile_model.dart
├── providers/
│   ├── app_state_provider.dart      # previewModeProvider
│   ├── auth_provider.dart           # authStateProvider, currentUserProvider
│   ├── categories_provider.dart
│   ├── downloads_provider.dart
│   ├── feed_provider.dart           # FeedState, FeedNotifier
│   ├── interactions_provider.dart   # likedCardsProvider
│   ├── languages_provider.dart
│   └── user_provider.dart           # userProfileProvider, userInterestsProvider
├── services/
│   ├── auth_service.dart            # sendOtp, verifyOtp, signOut
│   ├── download_service.dart        # Hive read/write for saved cards
│   ├── feed_service.dart            # getFeed (GET edge function)
│   ├── interaction_service.dart     # trackInteraction (POST edge function)
│   └── notification_service.dart    # No-op stub (Firebase removed)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── otp_screen.dart
│   ├── downloads/downloads_screen.dart
│   ├── edit/edit_card_screen.dart
│   ├── explore/explore_screen.dart
│   ├── home/
│   │   ├── app_shell.dart           # ShellRoute wrapper + bottom nav
│   │   ├── home_screen.dart
│   │   └── widgets/
│   │       ├── card_actions.dart
│   │       ├── category_tabs.dart
│   │       ├── feed_card.dart
│   │       └── festival_banner.dart
│   ├── onboarding/
│   │   ├── interests_screen.dart
│   │   └── language_screen.dart
│   ├── profile/profile_screen.dart
│   └── splash/splash_screen.dart
└── widgets/
    └── common/
        ├── error_widget.dart        # MavioErrorWidget (icon + message + retry)
        ├── mavio_button.dart        # Reusable branded CTA button
        ├── mavio_loader.dart        # Animated logo + MavioLogoWidget
        └── pattern_overlay.dart     # Subtle dot-grid background texture
```

---

## 13. Build & Release Notes

- **Min SDK:** Android 21 (Lollipop)
- **Target SDK:** Android 36
- **Java requirement:** Java 17 (not 25+) — use `JAVA_HOME=/opt/homebrew/opt/openjdk@17/...` when building locally
- **Build command (debug):** `JAVA_HOME=... flutter build apk --debug`
- **Build command (release):** `JAVA_HOME=... flutter build apk --release` (requires signing config)
- **Firebase:** Removed — not used. No `google-services.json` needed.
- **Push notifications:** Currently a no-op stub. When re-integrating, add `firebase_core` + `firebase_messaging` back to `pubspec.yaml` and provide `google-services.json`.

---

*This document reflects the current implemented state of the Mavio codebase as of version 1.0. Update this PRD whenever a feature is added, changed, or removed.*
