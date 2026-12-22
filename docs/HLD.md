# Budget — High-Level Design

**App:** Budget (बजट) — personal expense tracker for iOS
**Stack:** SwiftUI (iOS 17+), Swift Charts, Metal shaders, Vision/AVFoundation · Go (Gin + GORM) backend · Neon Postgres
**Repos:** `Budget/` (iOS app) · `expense-api/` (backend)

---

## 1. System Overview

Budget is a client–server expense tracker. The iOS app is the only client; it talks to a Go REST API over HTTP (JSON), authenticated with JWT bearer tokens. The backend persists users, wallets, and expenses in Postgres (Neon, via GORM) and computes analytics server-side.

```
┌─────────────────────────────┐          ┌──────────────────┐        ┌──────────┐
│  iOS App (SwiftUI, MVVM)    │  HTTPS   │  expense-api     │  GORM  │  Neon    │
│  Views ─ ViewModels ─       │ ───────► │  Go + Gin        │ ─────► │ Postgres │
│  Services ─ AuthService     │  JSON    │  JWT middleware  │        │          │
└─────────────────────────────┘          └──────────────────┘        └──────────┘
```

---

## 2. iOS App Architecture

### 2.1 Pattern — MVVM + singleton services

- **Views** (`Core/<Feature>/View`) are SwiftUI; each feature owns its screen plus a `Components/` folder for feature-local pieces. Shared pieces live in `Components/` at the top level (`TransactionView`, `GlassButton`, `GlassStyles`).
- **ViewModels** (`Core/<Feature>/ViewModel`) are `@MainActor ObservableObject`s owned by their screens as `@StateObject`. Each fetches its own data via the service layer (`HomeViewModel`, `InsightsViewModel`, `WalletsViewModel`, `AddWalletViewModel`, `CreateTransactionViewModel`).
- **Services** (`Services/`) are thin, stateless API clients per domain: `ExpenseService`, `WalletService`, `InsightsService`. All of them build and execute requests through **`AuthService`**.
- **`AuthService` (singleton)** is the networking + session hub: it stores the access token and expiry (UserDefaults), exposes `createAuthorizedRequest` / `executeRequest` (the single request pipeline every service funnels through), performs login / register / refresh, and publishes `isAuthenticated`, which drives the root navigation switch.
- **Cross-cutting singletons:** `ThemeManager` (light/dark/follow-system, persisted via `@AppStorage`) and `ScannerCoordinator` (presents the receipt scanner from any entry point, carries the parsed-receipt prefill and the confirmation toast message).

### 2.2 App shell & navigation

```
BudgetApp (@main)
 └─ ContentView ── SplashView (4 s, Metal "sinebow" shader)
        └─ authenticated? ── AuthView (login/signup)
                          └─ BudgetTabView
                               ├─ HomeView        (tab 1)
                               ├─ InsightsView    (tab 2)
                               ├─ [＋]            → CreateTransactionView (.sheet)
                               ├─ WalletsView     (tab 3)
                               └─ ProfileView     (tab 4)
                               ├─ ReceiptScannerView (.fullScreenCover, via ScannerCoordinator)
                               └─ Confirmation toast (conditional overlay)
```

Navigation is state-driven, not `NavigationStack`-driven: `BudgetTabView` switches the visible screen on a `selectedTab` enum and hosts a custom floating glass capsule tab bar. The center ＋ is an action (opens the Add Expense sheet), not a tab. `AuthService.isAuthenticated` flipping to false (logout / failed refresh) returns the user to `AuthView`.

### 2.3 Theming & design system

- `Utils/DesignTokens.swift` is the single token sheet (plane gradients, ink hierarchy, glass/surface opacities, category gradients + glows, radii, shadows) with light/dark variants resolved from `colorScheme` — the "Utopian Glass" design language.
- `ThemeManager.resolvedColorScheme` feeds `.preferredColorScheme` at the root; `nil` means follow-system. Profile's two toggles (Follow System / Dark Mode) write straight to it via `@AppStorage`.
- Glass chrome (`GlassStyles.glassCard`, `glassCapsule`, `GlassButton`) wraps materials + hairline strokes + highlights used across cards, chips, tab bar, and sheets.

### 2.4 Rendering & motion subsystem

The app's signature visuals are GPU/animation-heavy and concentrated in three places:

| Effect | Implementation | Where |
|---|---|---|
| Splash "sinebow" waves | Metal `sinebow` fragment shader via `ShaderLibrary` + `.colorEffect`, driven by `TimelineView(.animation)` | `SplashView` |
| Wallet card stack | `ZStack` with per-index `offset/scale/zIndex`, 3-D tilt from **CoreMotion** (`CMMotionManager` → `tiltX/tiltY`), drag-to-cycle gesture | `CardStackView` |
| Holographic sheen (credit/debit) | `TimelineView` + `Canvas` rainbow bands composited with `.colorDodge` (a Metal `holographicSheen` shader also exists but is not wired) | `WalletCardView` |
| Leather cash wallet | Procedural `Canvas` grain + stitching overlays | `WalletCardView` |
| Scanner aurora / laser line / reading ring | SwiftUI gradient + animation layers | `ReceiptScannerView` |

### 2.5 Data flow (read & write paths)

**Read:** screen appears → its ViewModel's `.task` fetches via its Service → `AuthService.createAuthorizedRequest` attaches `Authorization: Bearer <token>` → `executeRequest` decodes the typed response (ISO-8601 dates, string IDs) → `@Published` state updates the view. Each ViewModel owns an independent copy of what it needs (wallets are fetched separately by Home, Insights, Wallets, and Create Transaction).

**Write:** Add Expense / Add Wallet sheets call their ViewModel's save → POST to the API → on success the sheet dismisses and the owning screen refetches its own data. (Cross-screen invalidation is a known gap — see §6.)

**Session:** tokens persist in UserDefaults; on launch `AuthService` checks expiry, on foregrounding (`scenePhase` → `.active`) it proactively refreshes tokens expiring within an hour via `POST /refreshToken`.

---

## 3. Features

### 3.1 Authentication
Full-screen `AuthView` with login/signup modes (name + confirm-password fields appear for signup), show/hide password, ambient animated glow. Submits to `/login` / `/register`; on success stores the token and flips `isAuthenticated`. Logout (from Profile) clears the session and returns here.

### 3.2 Home — monthly spend & recent activity
- Header: greeting + owner name, "SPENT THIS MONTH" total, scan button (opens the Receipt Scanner).
- **Category distribution**: proportional gradient pill bar + per-category rows (top categories + "Others" rollup), computed from the current month's distribution returned by `GET /expenses`.
- **Draggable sheet** ("Recent Activities"): drag progress collapses the header into a compact variant (name + amount + 3-segment mini bar) while the month-grouped transaction list expands; snaps at the halfway threshold. Filter chips for wallet/category sit atop the list.

### 3.3 Insights — analytics
- Daily / Monthly / Yearly segmented ranges, plus wallet and category filter chips with inline dropdown pickers (opening one closes the other).
- **Chart card**: Swift Charts capsule-bar chart with a dashed average rule and a highlighted current-period bar carrying a floating value chip; total + trend badge in the header.
- **Top Transactions**: ranked list for the selected period/filters.
- Data comes from `POST /analytics` (`InsightsService`), which returns per-period totals and top-5 transactions; the client maps these into `chartData` + list rows.

### 3.4 Wallets — the signature screen
- Sticky header with aggregate "Total balance" and a "+" button → **Add Wallet sheet**.
- **Card stack**: wallets rendered as physical cards (leather cash wallet, holographic credit/debit cards with bank, masked number, expiry, network mark), stacked with 3-D depth, tilting with device motion; drag cycles the deck. Position dots track the front card.
- **RECENT list**: transactions for the front card, fetched per wallet (`GET /expenses?wallet_id=`), updating as the stack cycles.
- **Add Wallet sheet**: live card preview; type segmented control (Cash / Debit / Credit); name, balance (cash), bank / holder / number / expiry (cards); color swatches and provider picker (Visa, Mastercard, RuPay, Amex) rendering live on the preview. Saves via `POST /wallets`.

### 3.5 Add Expense (Create Transaction)
Bottom sheet from the tab-bar ＋: "Scan a receipt" shortcut row, amount + description entry, category picker (10 backend-validated categories with color/icon mapping), wallet picker, date/time pills, Add Transaction button → `POST /expenses`. Also serves as the **edit target for scanned receipts**, pre-filled via `ScannerCoordinator.pendingPrefill`.

### 3.6 Receipt Scanner
Three-state flow (`camera → reading → result`) presented full-screen from two entry points (Home header scan button, Add Expense shortcut row), coordinated by `ScannerCoordinator`:
1. **Camera** — live capture (`ReceiptCameraController`) inside a bracketed viewfinder with aurora background and sweeping laser line; capture or import from Photos.
2. **Reading** — Vision OCR (`VNRecognizeTextRequest`) behind a spinning-ring UI; `ReceiptParser` extracts merchant, date, line items, subtotal/tax/total, and guesses a category.
3. **Result** — parsed receipt rendered as torn-edge paper on the azure plane, with Back (re-shoot), Edit (dismiss + open Add Expense pre-filled), and Confirm (create the expense, dismiss to Home, show a 2.6 s confirmation toast).

### 3.7 Profile
Identity card (fetched from `GET /me`), stat tiles (spend / wallets / transactions), Update Profile and Change Password sheets, appearance toggles (Follow System / Dark Mode), Log Out.

---

## 4. Backend (expense-api)

### 4.1 Stack & structure
Go + Gin, GORM over Neon Postgres (DSN currently hardcoded in `config/database.go`; auto-migrates `User`, `Wallet`, `Expense` on boot). JWT auth middleware guards everything except register/login/refresh/health. Runs on `:8080`; the app's `APIConfig` points to `localhost:8080` for the simulator.

### 4.2 API surface

| Method & path | Purpose | Notes |
|---|---|---|
| `POST /register`, `POST /login`, `POST /refreshToken` | Auth | bcrypt password hashing; returns `{token}` (login/register) — expiry not included |
| `GET /me` | Profile | |
| `GET /expenses` | Monthly-grouped expenses + current-month category distribution; `?wallet_id=` returns a flat list | Powers Home and the Wallets RECENT list |
| `POST /expenses`, `PUT /expenses/:id`, `DELETE /expense/:id` | Expense CRUD | category must be one of 10 validated values; amount `> 0`; **delete route is singular** (`/expense/:id`) |
| `GET /wallets`, `POST /wallets`, `PUT /wallets/:id`, `DELETE /wallets/:id` | Wallet CRUD | wallet types: Cash / Debit Card / Credit Card; DTO serializes IDs as strings |
| `POST /analytics` | Per-period totals, chart data, top transactions for daily/monthly/yearly ranges with optional wallet/category filters | Powers Insights |
| `GET /health` | Liveness | |

### 4.3 Domain model

```
User 1 ──── * Wallet 1 ──── * Expense
                               • description, amount (>0), category (enum of 10), date
Wallet: name, currency, balance, type, card_no, expiry, bank, company, color
```

Creating an expense decrements the owning wallet's stored balance server-side.

---

## 5. Key design decisions

1. **Single request pipeline.** All authorized traffic flows through `AuthService.createAuthorizedRequest/executeRequest`, making it the natural seat for auth headers, decoding policy, and (future) 401-refresh-retry and telemetry.
2. **Server-computed aggregates.** Month grouping, category distribution, and analytics are computed in the API, keeping the client a renderer and keeping totals consistent across screens.
3. **Token-driven theming.** One token sheet + `ThemeManager` gives light/dark/follow-system across every screen without per-view branching.
4. **Coordinator for the scanner.** The scanner is reachable from two entry points, so presentation, the parsed-receipt handoff, and the toast live in one shared `ScannerCoordinator` instead of being duplicated per entry point.
5. **GPU for signature effects.** Always-moving visuals (splash, holographic sheen) are built on `TimelineView` + shaders/Canvas rather than view-property animations, keeping per-frame work off the view tree (partially realized — see gaps).

---

## 6. Known gaps & current-state audit (as of 2026-10-06)

> Summary of the full-app audit (8 review angles + verification). Severity-ordered detail is in the accompanying code-review findings; this section records the thematic picture.

- **HIG restyle not started.** The newest design PROMPT (Apple HIG / Health-app look: system semantic colors, opaque 22 pt content cards, flat accents, native `NavigationStack`/`List`/`Picker`, official provider logo assets, folded-leather cash wallet, tilt-only holographic sheen, restyled chart) is essentially unimplemented — the app remains on the previous "Utopian Glass" spec, and the PROMPT's referenced inputs (`assets/providers/`, `Expense Tracker Apple.dc.html`) are absent from the repo.
- **New-user paths break on decode.** Backend list endpoints marshal `null` for empty sets; client models expect non-optional arrays.
- **Session robustness.** No 401 → refresh → retry in the shared pipeline; client guesses a 24 h token lifetime that the API never confirms.
- **Fabricated figures in UI.** Profile stat tiles, the "12% vs May" trend badges, and Top-Transaction "0%" deltas are hardcoded or default-filled rather than computed.
- **Data staleness.** Four ViewModels keep independent wallet/expense copies with no shared store or invalidation; tab switches recreate state and refetch.
- **Balance integrity.** Wallet balance adjusts only on expense create (before insert success), never on update/delete; credit-card debt is summed into "Total balance".
- **Spec behaviors missing.** Home filter chips inert; card-stack tap interactions absent; Change Password is a no-op; header morph snaps at 0.5 instead of tracking the drag; wallet color doesn't round-trip.
- **Performance debt.** Whole-stack 60 Hz re-render from CoreMotion + per-frame Canvas sheen with `colorDodge` + per-frame re-randomized leather grain; `DateFormatter`s allocated in row bodies.
- **Dead/duplicated code.** `LoopingStack`/`LoopingCard`, empty `CreateWalletVM.swift`, two unreferenced `.metal` shaders, ~20 divergent inline currency formatters.
