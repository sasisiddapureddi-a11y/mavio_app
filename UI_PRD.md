# Mavio UI PRD — Screen-by-screen UI + State + Storage Inventory

This is the **single source of truth** for what the current UI does and what it stores.

Use it to:
- audit UX and conversion flow
- plan redesigns
- ensure refactors don’t break behavior
- coordinate improvements with other design discussions

> **Current repo layout:** Standalone **`Mavio App.html`** / **`mavio-*.jsx`** files were **removed** so there is a single place to ship UI: the Flutter app under **`lib/`** (`lib/screens/`, `lib/config/router.dart`, etc.). Section **0** below still describes the **old browser prototype** model for design reference only.

---

## 0) Runtime architecture (prototype — historical)

### 0.1 Files that defined UI behavior (removed from repo)
Formerly: HTML shell + JSX modules for Splash/Login/OTP, onboarding, Home, Explore, Profile, shared shell/data. **Live equivalents:** see **`lib/screens/`** and **`lib/widgets/`**.

### 0.2 Navigation model

#### A) Router state
(Historical) The HTML shell owned:
- **React state**: `screen` (string)  
  Values include: `splash`, `login`, `otp`, `language`, `religion`, `interests`, `home`, `explore`, `profile`

#### B) Global navigation event (no prop drilling)
Any screen can navigate by dispatching:

```js
window.dispatchEvent(new CustomEvent('mavio:navigate', { detail: 'explore' }))
```

Runtime listens to `mavio:navigate` and updates `screen`.

### 0.3 Theme system
Implemented in the historical prototype shell module:
- **`ensureMavioTheme()`**: sets CSS variables on `:root` based on `MAVIO` tokens.
- Injected CSS helpers:
  - `.mavio-grain` (noise overlay)
  - `.mavio-motif` (spiritual geometric motif)
  - keyframes: `mavioPulse`, `mavioBar`
  - `.mavio-tone-*` classes for Home card backdrops

### 0.4 Required UI primitives (non-negotiable system)
All onboarding/auth screens use:
- **`AppBackground`**: single background system (mesh lighting + motif + grain + vignette)
- **`Screen`**: fade + slight slide in/out (Framer Motion if present)
- **`Pressable`**: micro-interaction press scale (Framer Motion if present)
- **`PrimaryButton`**: gold gradient CTA button
- **`OnboardingProgress`**: progress bar (step/total)
- **`SelectableGlassCard`** + **`SelectionGrid`** + **`SkeletonCard`**: selection cards + loading skeletons

---

## 1) Storage inventory (what we persist)

### 1.1 `localStorage` keys

#### Navigation / app shell
- **`mavio-screen`** (string)  
  - set by the HTML shell to persist current screen in the prototype.

#### Session / user
- **`mavio_session`** (JSON string)
  - written by mock `supabase.auth.verifyOtp()` success paths in the prototype auth module
  - shape (prototype):
    - `{ access_token: "mock_token", user: { id: "...", phone: "+91..." } }`

- **`mavio_user_profile`** (JSON string)
  - written by mock `supabase.auth.verifyOtp()` to simulate a “profile”.
  - shape varies by mocked scenario (existing user / new user / QA user):
    - `id`, `phone`, `name`, `language`, `languageEn`, `joined`, `stats`, `interests`

#### Interactions
- **`mavio_liked_cards`** (JSON array of card IDs)
  - maintained by Home like toggles (prototype).

- **`mavio_shared_cards`** (JSON array of card IDs) *(prototype / legacy path)*
  - some older share handlers may write this.

#### Downloads (prototype / legacy)
- **`mavio_downloads`** (JSON array of card objects)
  - some older download handlers may write this.

---

## 2) Auth + Onboarding flow (screens)

### 2.1 Splash Screen (`SplashScreen`)

#### Purpose
- Establish brand mood, increase trust, reduce perceived loading time.

#### UI elements
- Background: `AppBackground`
- Center: logo mark + app name + Telugu tagline
- Bottom: animated “sweep” progress bar + “Made in Hyderabad”

#### State (in-memory)
- `progress` (number) for internal timer.  
  *Note*: UI currently uses an **indeterminate sweep**; internal progress is still computed but not visualized as width.

#### Storage writes
- None.

#### Navigation
- Auto transition via `onDone()` callback to runtime:
  - Splash → Login (`setScreen('login')`)

---

### 2.2 Login Screen (`LoginScreen`)

#### Purpose
- Maximize conversion: phone entry → OTP send.

#### UI elements
- Brand mark (small)
- Title + supportive copy (English + Telugu)
- Phone input field:
  - country flag block (IN) + dial code `+91`
  - numeric input
  - floating label
  - focus glow
- Trust indicator (“We’ll send an OTP…”)
- Error surface (if send OTP fails)
- CTA: **Send OTP →**

#### State (in-memory)
- `phone` (string): digits only, length ≤ 10
- `country` (object): `{ code: 'IN', dial: '+91' }` (prototype heuristic)
- `focused` (bool): for input glow + label state
- `loading` (bool): disables CTA, shows “Sending…”
- `error` (string | null): send OTP errors

#### Validation
- `valid`: `phone.length === 10 && /^[6-9]/.test(phone)`

#### Storage writes
- None directly.

#### Network / auth mock behavior
Calls `supabase.auth.signInWithOtp({ phone: '+91xxxxxxxxxx' })`
- QA: `+919999999999` **always succeeds** (so QA can enter OTP and reach onboarding)
- Error test number: `+919111111111` **always fails** (to validate error UI)

#### Navigation
- On OTP send success:
  - Login → OTP (`setScreen('otp')`) and passes `phone` to OTP screen via parent state.

#### Known UX issue (noted by you)
- **Phone number input field “is not good”** (your observation)
  - Track what to evaluate:
    - spacing and dial-code affordance
    - numeric tracking/kerning readability
    - accessibility (label/aria + error)
    - country auto-detect (currently only a stub)
    - paste handling and formatting

---

### 2.3 OTP Screen (`OtpScreen`)

#### Purpose
- Maximize OTP completion rate while minimizing friction.

#### UI elements
- Back button + “Secure sign-in” label
- Title + phone recap + “Edit”
- 6 OTP digit boxes:
  - auto-focus
  - auto-advance
  - backspace navigation
  - paste full OTP into any box
  - error shake animation
- Resend timer + resend CTA
- Demo/QA hint card (bottom)
- CTA: **Verify & Continue**

#### State (in-memory)
- `digits` (array length 6, strings)
- `loading` (bool)
- `error` (string | null)
- `resend` (number seconds)
- `shake` (number): incremented to trigger shake animation
- `refs` (array): input references for focus management

#### Storage writes
On successful verification (mock):
- writes `localStorage.mavio_session`
- writes `localStorage.mavio_user_profile`

#### Auth mock rules
`supabase.auth.verifyOtp({ phone, token })`:
- **QA path**:
  - Phone `+919999999999` + OTP `000000` → success, creates `qa_user_999` session + profile.
- **Invalid OTP**:
  - OTP `000000` on non-QA numbers → error `Invalid OTP.`
- **Existing user**:
  - OTP `123456` → success, creates `user_123` session + profile (already onboard-ish in mock).
- **New user**:
  - any other 6 digits (not 000000) → success, creates `new_user_456` session + profile.

#### Navigation
- On success: calls `onSuccess()` → runtime routes:
  - OTP → Language (`setScreen('language')`)

---

### 2.4 Language Screen (`LanguageScreen`)

#### Purpose
- Personalization 1: language selection for content.

#### UI elements
- Step header: “Step 1 of 3”
- `OnboardingProgress(step=1,total=3)`
- Title + guidance copy
- 2-column grid of language glass cards (`SelectableGlassCard`)
- Skeleton grid during initial simulated delay
- CTA: Continue → (disabled if no selection / loading)

#### State (in-memory)
- `loading` (bool): skeleton state (simulated delay ~420ms)
- `sel` (string | null): selected language ID (e.g. `te`, `hi`, `en`, ...)

#### Smart default
Uses `navigator.language`:
- suggests `te`, `hi`, `ta`, `kn`, `ml` else fallback `en`

#### Storage writes
- **Currently none** (prototype).  
  *Planned production behavior*: store to profile (Supabase `user_profiles.language_id`) and keep as settings-editable.

#### Navigation
- On continue:
  - Language → Religion (`setScreen('religion')`)

---

### 2.5 Religion Screen (`ReligionScreen`)

#### Purpose
- Personalization 2: “tone” selection for spiritual content.

#### UI elements
- Back button
- Step header: “Step 2 of 3”
- `OnboardingProgress(step=2,total=3)`
- Title + calming guidance
- 1-column list of larger glass cards (`SelectableGlassCard tone="soft", align="left"`)
- Skeleton placeholders during simulated delay (~460ms)
- CTA: Continue → (disabled if loading / no selection)

#### State (in-memory)
- `loading` (bool)
- `sel` (string | null): religion ID (e.g. `hindu`, `muslim`, `spiritual`, ...)

#### Storage writes
- **Currently none** (prototype).  
  *Planned production behavior*: store to profile preference (table TBD).

#### Navigation
- Back: Religion → Language
- Continue: Religion → Interests

---

### 2.6 Interests Screen (`InterestsScreen`)

#### Purpose
- Personalization 3: interest categories (max 3) to tailor Home.

#### UI elements
- Back button
- Step header: “Step 3 of 3”
- `OnboardingProgress(step=3,total=3)`
- Title + copy
- Selection count indicator + “Max reached”
- 2-column grid of interest glass cards (`SelectableGlassCard`)
- Skeleton grid during simulated delay (~420ms)
- CTA: Finish & enter Mavio (disabled until ≥1 selected)

#### State (in-memory)
- `loading` (bool)
- `sel` (Set<string>): selected interest keys (max 3)

#### Selection rules
- Toggle:
  - If already selected → remove
  - Else add only if `sel.size < 3`
- Disable unselected cards when `sel.size === 3`

#### Storage writes
- **Currently none** (prototype).  
  *Planned production behavior*: store to `user_interests` (Supabase) and keep editable via settings.

#### Navigation
- Back: Interests → Religion
- Finish: Interests → Home

---

## 3) Home / Feed (`HomeScreen`)

#### Purpose
- Primary retention surface: vertical snap feed of “cards” with action rail.

#### UI elements
- Background: `AppBackground`
- Floating header:
  - small logo + “mavio”
  - search icon → navigates to Explore
  - bell icon → notifications (placeholder)
- Category tabs (horizontal)
- Festival banner (glass)
- Vertical snap feed:
  - each card: tone background, quote, meta, author
  - right action rail (like/share/download/edit/wallpaper)
- Swipe dots indicator (bottom)
- Skeleton feed while loading (no blank screen)

#### State (in-memory)
- `cat` (string): active tab key
- `cards` (array): current feed cards (prototype uses `window.FEED_CARDS` if present, else empty)
- `loading` (bool)
- `error` (string | null) *(currently unused in mock fetch; reserved)*
- `idx` (number): current snapped index
- `likedCardIds` (Set<number|string>): hydrated from `localStorage.mavio_liked_cards`

#### Storage writes
- **`localStorage.mavio_liked_cards`** updated on like toggle

#### Navigation
- Home search icon dispatches:
  - `mavio:navigate` → `explore`

---

## 4) Build / QA behaviors

### QA login to onboarding (expected)
- Phone: **`9999999999`**
- OTP: **`000000`**
- Result: enters onboarding flow: Language → Religion → Interests → Home

### Error testing
- Send OTP error: **`+919111111111`** (Login screen)
- OTP error: `000000` on non-QA number

---

## 5) Known gaps / TODOs for productionization

These items are intentionally tracked here for future work:

### 5.1 Persist onboarding selections
Currently Language/Religion/Interests selections are not written to `localStorage` or backend.
- **Production target**:
  - Language → `user_profiles.language_id`
  - Interests → `user_interests` (max 3)
  - Religion → profile preference table/field (TBD)

### 5.2 Phone input UX improvements (your note)
Audit and improve:
- dial-code/country selection
- copy and trust indicators
- accessibility: label semantics + error announcements
- formatting/paste
- “continue” conversion micro-copy

### 5.3 Explore/Profile parity
If needed, align Explore/Profile Flutter widgets with the same primitives as Home (`lib/screens/`).

---

## 6) Change log (why this doc exists)
- Keep a durable record of **what is stored, where, and why** for each screen.
- Use this as a checklist before/after UI redesigns to prevent regressions.

