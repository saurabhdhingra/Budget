# Handoff: Expense Tracker — iOS Redesign (Utopian Glass)

> Implementing with an AI coding agent? Start with **`PROMPT.md`** — it's the instruction set; this file is the spec it references.

## Overview
A personal finance / expense-tracker iOS app. Five primary areas — **Home (Expenses Distribution)**, **Insights**, **Wallets**, **Add Expense**, **Profile** — plus a **Receipt Scanner** flow, an **Authentication flow**, and two utility bottom sheets (**Add New Wallet**, **Edit Profile / Change Password**). The visual language is a **utopian glass** system: an almost-neutral content plane (soft off-white by day, graphite by night) with **fully translucent, blurred glass** chrome and cards, an **azure→cyan** accent, and **gradient-filled** category graphics with coloured glow. Both themes are first-class (light / dark / follow-system). The signature moments are the **Wallets** screen — a physical, tiltable **stack of cards** with a photoreal leather cash wallet and holographic credit/debit cards — the **Home** screen's draggable sheet that morphs a category distribution between two states, and the **Receipt Scanner**.

## About the Design Files
The files in this bundle are **design references created in HTML** (`Expense Tracker.dc.html` + its `support.js` runtime). They are an interactive prototype demonstrating the intended look, motion, and behavior — **not production code to copy**. Your task is to **recreate these designs natively in SwiftUI** (the target environment), using idiomatic SwiftUI patterns and Apple frameworks. Where the HTML fakes an effect (holographic tilt via pointer, leather via SVG filters), the notes below give the native SwiftUI/Metal/CoreMotion equivalent to implement instead.

To view the reference: open `Expense Tracker.dc.html` in a browser. It is a single self-contained component; `support.js` is its runtime (no build step, no network).

## Fidelity
**High-fidelity (hifi).** Final colors, typography, spacing, radii, and interactions are all specified. Recreate the UI faithfully using SwiftUI's native components and the exact tokens listed under **Design Tokens**. Match motion timing where noted.

---

## Theming (NEW — read first)
The app ships **light and dark** themes plus **Follow System**; every surface is token-driven. Implement as a semantic colour set (Asset Catalog colours with Any/Dark appearances, or an `@Environment(\.colorScheme)`-driven token struct) and read tokens everywhere — no hard-coded greys.

Key principle: **surfaces are translucent, not solid.** Cards, sheets, filter pickers, chips and the tab bar are all materials over the page plane, with a hairline top highlight. Only the receipt paper and the leather/holo card faces are opaque.

| Token | Light | Dark |
|---|---|---|
| `plane` (page background) | `#F7F9FD → #F2F5FB → #EDF1F8` vertical | `#14161C → #101218 → #0B0D12` vertical |
| `planeFlat` | `#F3F6FB` | `#0C0E13` |
| `ink` / `ink2` / `ink3` | `#081737` / `#5B76A6` / `#8698BE` | `#F2F7FF` / `#93A8CE` / `#66799F` |
| `surface` (cards) | `white 74%` | `white 5.5%` |
| `surface2` | `white 52%` | `white 10%` |
| `glass` / `glassStrong` | `white 55%` / `white 82%` | `white 7%` / `white 14%` |
| `glassBorder` / `glassHighlight` | `white 70%` / `white 92%` | `white 13%` / `white 20%` |
| `border` / `divider` | `#081737` @ 9% / 8% | `white 10%` / `white 7%` |
| `positive` / `negative` | `#0E9E5C` / `#E1344C` | `#45E39B` / `#FF6B82` |
| `shadowCard` | `0 12 28 −16 rgba(8,23,55,.30)` | `0 18 34 −20 rgba(0,0,0,.80)` + inner white 6% |

**Accent (replaces the old green):** gradient `#2F6BFF → #43D2FF` at 135°; flat accent `#2F6BFF`. Used for the tab-bar ＋, primary buttons, active tab icon, the active chart bar, and the scanner capture button. Glow: `0 0 26 −4 rgba(67,190,255,.9)`.

**Category gradients (replace flat category fills).** Each category has a 135° gradient + a glow colour used under pills and legend dots:

| Category | Gradient | Glow |
|---|---|---|
| Rent | `#3B6BFF → #8FB6FF` | `rgba(59,107,255,.55)` (dark: .9) |
| Groceries | `#FF9F12 → #FFDE72` | `rgba(255,159,18,.5)` (dark: .75) |
| Electronics | `#10C0FF → #8CF3FF` | `rgba(16,192,255,.5)` (dark: .8) |
| Leisure | `#8B5CF6 → #D0B4FF` | `rgba(139,92,246,.5)` (dark: .8) |
| Others | `#4E6689 → #96ABC7` | `rgba(78,102,137,.45)` |

Text-colour variants for category names (WCAG-safe on the plane): light `#2F5FE0 · #C77D05 · #0090B5 · #7A4FE8 · #5A6C87`; dark `#93B4FF · #FFC868 · #7CE8FF · #C6ADFF · #A3B6D0`.

⚠️ **No moving sheen on the distribution pills.** An animated specular sweep was tried and explicitly removed — the pills are static gradient capsules with glow. The only always-moving effects in the app are the holographic card sheen, the scanner's aurora + laser line, and the "Reading receipt" ring.

---

## Global Chrome

### Device / canvas
- Designed for iPhone (notch/Dynamic Island class). Reference frame is a 412×892 pt screen; use standard safe-area insets on device.
- Status bar time shown as `9:41`. Use the system status bar on device.

### Tab Bar (Liquid Glass, floating)
- **Floating capsule** inset from screen edges: `left/right: 18pt`, `bottom: 20pt`, `height: 66pt`, fully rounded (`cornerRadius: 33`).
- Material: translucent + blur (both themes) — in SwiftUI use `.background(.ultraThinMaterial, in: Capsule())` (or `.regularMaterial`) plus a hairline white top highlight (`.overlay(Capsule().strokeBorder(.white.opacity(0.6)))`) and a soft drop shadow (`color: black 30%, radius 15, y 8`).
- 5 slots: **Home, Insights, [＋], Wallets, Profile**.
- **Active tab** sits inside its own inner glass pill: 48×48, `cornerRadius 16`, `background: glassStrong`, inner top highlight + subtle shadow. Icon tint switches to the accent (`#2F6BFF`).
- Inactive icon tint: `ink3`. Active tint: `#2F6BFF`.
- **Center ＋** is an accent-**gradient** rounded square 52×52 (`#2F6BFF → #43D2FF`, 135°), `cornerRadius 16`, white glyph, azure glow shadow + inner top highlight. Tapping it opens the **Add Expense** bottom sheet (it is an action, not a tab).
- Icons are SF-Symbol equivalents: `house`, `chart.bar`, `plus`, `wallet.pass`/`creditcard`, `person`.

### Sticky page headers
- On **Insights, Wallets, Profile**, the title bar is **sticky** (pinned while content scrolls). Implement as a translucent blurred bar over the plane (`glassPlane`: light `rgba(236,243,255,.70)`, dark `rgba(5,9,22,.66)`) + `blur(18) saturate(180%)` → SwiftUI `.background(.regularMaterial)` on a pinned header (e.g. `Section` header in a `List`/`ScrollView` with `.pinnedViews`, or a `safeAreaInset(edge: .top)`).
- Title type: 32pt / weight 800 / letter-spacing −0.6. Content scrolls underneath and shows through the blur.

---

## Screens / Views

### 1. Home — Expenses Distribution
**Purpose:** At-a-glance monthly spend, category distribution, and a draggable sheet of recent activity.

**Layout (top → bottom):**
- Background is the shared `plane` gradient — **there is no longer a separate warm/cream Home plane**; Home, Insights, Wallets and Profile all sit on the same plane.
- **Header (fixed):** "Welcome back" (14/600, `ink2`), owner name (30/700, `ink`) **with a glass circular Scan button (44pt) trailing it** — see Receipt Scanner. Then "SPENT THIS MONTH" (13/600, `ink2`) + amount `₹38,400` (42/800, `ink`, tabular) and a positive pill badge "▼ 12% vs May" (`positive` on `positiveBG`).
- **Category distribution** — a horizontal proportional **bar** (segments sized by % of spend, each filled with its **category gradient** + its glow shadow and a 1pt inner white top highlight, fully rounded, gap 5pt, height 40pt) followed by **gradient-dot text rows** (dot + category name in its color, amount, and % right-aligned). **Capped at 5 entries**: top 4 categories + an **"Others"** rollup. Rows: 9pt dot filled with the category gradient and a 10pt glow, name 16/700 in the category **text** colour, amount 16/700 `ink`, % 13/700 in the category text colour.
- **Draggable sheet** (`surface` material, `cornerRadius 16` top corners, hairline `border` top edge) containing **"Recent Activities"**, grouped by month ("May 2026" subheader `#B3ADA0`), with **wallet + category filter chips** at the top (see Filters), and transaction rows (46pt colored icon tile + merchant + `category · wallet · date` + signed amount).

**The two distribution states (KEY interaction):**
- **Collapsed (sheet low):** the full distribution bar + 5 detail rows are shown in the header area (more room, more detail).
- **Expanded (sheet dragged up):** the header **compacts** — "Welcome back" and the "SPENT THIS MONTH" label collapse away (height + opacity → 0), leaving **name + amount + a compact 3-segment distribution bar** (top 2 categories + Others) beside it. The sheet rises so the list dominates.
- Both transitions are **driven continuously by the sheet drag position** (a 0→1 progress value), not a toggle. In SwiftUI: a `DragGesture` updating a `@State progress`, with the header elements interpolating opacity/height and the two bar variants cross-fading. `matchedGeometryEffect` can tie the collapsed↔expanded bars together.
- Sheet snaps to collapsed/expanded on release (threshold 0.5), spring/`cubic-bezier(.32,.72,0,1)`-like easing, ~0.45s.

### 2. Insights
**Purpose:** Spending over time with filters.
**Layout:** Sticky "Insights" header → **segmented control** (Daily / Monthly / Yearly) → **filter chips** (Wallet, Category) → **chart card** → **Top Transactions** list.
- **Segmented control (glass):** track `segTrack` (light `#081737` @ 7%, dark `white 7%`) + blur, `cornerRadius 13`, 4pt padding. Selected segment: `segThumb` lozenge (white / `white 16%`), `cornerRadius 9`, shadow `0 2 5 -1 rgba(20,20,40,.18)` + inner top highlight. → SwiftUI `Picker(...).pickerStyle(.segmented)` restyled, or a custom capsule segmented control.
- **Chart card:** `surface`, `cornerRadius 14`, hairline `border`, `shadowCard`. Header: "Total · {range}" (13/600 `ink2`) + `₹38,400` (26/800) + a `positive` "▼ 12%" pill.
  **Bar chart (updated):** 190pt tall, 6 **fully-rounded** (`cornerRadius 999`) pillar bars (Jan–Jun), gap 9pt. Inactive fill `inert` (light `#081737` @ 10%, dark `white 9%`) + inner top highlight. A **dashed average rule** (1pt, `ink4` @ 55%) crosses the plot at 28% from the top. The current month is an **accent-gradient** bar with a top white-to-clear inner sheen and a `0 0 28 −4 rgba(67,190,255,.85)` glow, and carries a **floating glass value chip** above it (`₹38.4k`, 12/800, capsule, `glassStrong` + blur + `glassBorder`). Labels 12/600 `ink2`; active label 12/800 `ink`. → SwiftUI `Charts` `BarMark(...).clipShape(Capsule())` + `RuleMark` + `.annotation` for the chip.
- **Filters (see Filters section).** Only one open at a time.
- **Top Transactions:** `surface` card, rows = category-gradient icon tile (44pt, `cornerRadius 13`) + merchant (16/600) + `category · date` (13 `ink2`) + amount (16/700) **with a period-over-period delta beneath it** (12/700: `0%` in `ink2`, increases in `negative`, decreases in `positive` — e.g. `+36%`, `−26%`). Dividers `divider`.

### 3. Wallets  ★ signature screen
**Purpose:** View wallets/cards as physical objects; flip through them; see the front card's transactions.
**Unchanged by the utopian pass** — the leather + holographic card faces, the stack geometry and the shuffle animation are exactly as previously specified. Only the surrounding chrome picks up the new tokens.
**Layout:** Sticky header ("Wallets" + "Total balance" + amount `₹30,850` + a glass "+" button) → **card stack** → front-card caption + position dots → "RECENT" transactions for the front card.

**Card stack (KEY interaction):**
- **Landscape** cards (aspect ~1.586, reference 336×212), stacked with 3D depth. Container uses perspective (~1300) and the whole stack tilts with device motion: `rotateX(gy·-4°) rotateY(gx·7°)`.
- Cards peek **downward**: card at stack position `p` is offset `translateY(p·26pt)`, pushed back in Z (`translateZ(-p·60)`), and scaled `1 − p·0.045`, with `brightness(1 − p·0.1)` and descending `zIndex`.
- **Tap the top card** → it animates **to the back of the deck**: it lifts up and forward clear of the stack, then changes depth while raised above the others, then descends into the back slot (so it never intersects the other cards). Meanwhile the remaining cards rise one slot. Total ~0.58s, easing ~`cubic-bezier(.42,.02,.32,1)`. Tapping a **back** card brings it straight to front.
- **Position dots** below: active dot is an elongated pill (22pt) in the front card's color; others are 7pt at 35% opacity.
- Caption: front card name (17/700) + a per-type line: Cash/Debit → "Balance ₹…", **Credit → "Outstanding ₹…" (credit cards have NO balance)**.

**Card faces:**
- **Cash — realistic leather.** Base `#3A2613`; must read as *uneven* leather. In the HTML this is faked with SVG `feTurbulence` grain + a low-frequency mottle + directional lighting, worn dark edges, embossed monogram "SD", thread stitching, and a sheen that follows the light. **In SwiftUI, implement with a Metal `ShaderLibrary` fragment shader** (fractal/Perlin noise for grain + mottle, distant-light diffuse term) applied via `.colorEffect`/`.layerEffect`, plus an inner shadow for worn edges. Label "CASH" (13pt, 4px tracking, `#ECD6B3`, embossed text shadow). Balance 32/800 `#F6E9D2`.
- **Credit (HDFC Sapphire) & Debit (ICICI Platinum) — holographic.** Base gradients: Sapphire `#403585 → #2A2363 → #171243`; Platinum `#6A727F → #3A4049 → #202329`. Over it, a **continuously hue-rotating rainbow sheen** (`color-dodge` blend, ~9–10s loop, **seamless — no wipe/reset**) whose intensity increases with tilt (`opacity 0.28–0.4 + tilt`). Chip is a gold/silver rounded rect with its own shimmer. Card number `#### •••• •••• ####` (14pt, tabular, one line), "CARD HOLDER" + name, and the network mark. **On device, drive the sheen + 3D tilt from CoreMotion** (`CMMotionManager` roll/pitch → shader uniforms / rotation), and implement the holographic gradient as a Metal shader for best effect. Do **not** re-add a diagonal stripe "wipe" or a white specular glare (explicitly removed per design).
- Network marks: **Visa** (italic wordmark), **Mastercard** (two overlapping circles `#EB001B` / `#F79E1B` screen-blended), **RuPay** (Ru + green Pay), **Amex**.

### 4. Add Expense (bottom sheet)
**Purpose:** Log a transaction. Opens from the tab-bar ＋.
- Bottom sheet over a dimmed scrim; slides up ~0.42s. Grabber, header "New Expense" with a **glass "Cancel"** capsule.
- **Scan a receipt** entry card at the very top of the sheet body (above "TRANSACTION DETAILS"): a full-width glass row, `cornerRadius 18`, with a 42pt accent-gradient rounded-square icon (scan-frame glyph), title "Scan a receipt" (16/700) + subtitle "Fills everything in for you" (13 `ink2`), and a trailing chevron. Tapping it dismisses the sheet and presents the **Receipt Scanner**.
- **Transaction Details** card: large `₹ 0.00` amount (44/800, placeholder `ink4`) + "Sent to (e.g. Landlord, Starbucks, Netflix)" field.
- **Wallet & Category** card: rows for **Category** (colored tile + name + chevron), **Wallet** (color swatch + name + chevron), **Date** (two `#EFEFF2` pills: date + time).
- Primary button "Add Transaction" — accent gradient, `cornerRadius 12`.
- SwiftUI: `.sheet` with `.presentationDetents([.large])` (or a custom height), `.presentationCornerRadius(16)`.

### 5. Profile
**Purpose:** Account, security, appearance.
- Sticky "Profile" header → identity card (62pt accent-gradient avatar "SD", name 20/700, email 14 `ink2`, chevron) → 3 stat tiles (Spent ₹38.4k / Wallets 3 / Txns 42) → **ACCOUNT** group (Update Profile → opens Edit Profile sheet; Change Password → opens Change Password sheet) → **APPEARANCE** group (Follow System Theme toggle, Dark Mode toggle) → **Log Out** button (white card, red text) → opens the Auth flow.
- Section headers 13/700 `ink2` tracked. Grouped rows in `surface` cards, `cornerRadius 12`, hairline `border`, dividers `divider`. → SwiftUI `List` with `.insetGrouped` restyled, or `Form`.

### 6. Add New Wallet (bottom sheet)
**Purpose:** Create a wallet/card. Opens from the Wallets "+".
- Header "Add New Wallet" with glass **Cancel** / **Save** capsules.
- **Live preview** card at top (188pt) that updates instantly with the selections below.
- **Type segmented (glass):** Cash / Debit / Credit, each with an icon.
- **Wallet Details** card: name field + **Initial Balance** row — **the balance row shows ONLY for Cash** (credit/debit have no balance).
- **Cash-only:** "WALLET LEATHER" choice — two swatches, **Black `#1C1C1E`** and **Brown `#3A2A1A`**. Cash preview shows a plain leather wallet with **no card number and no network mark**.
- **Card-only (Debit/Credit):** "CARD COLOUR" — 8 preset swatches (`#4F46E5, #3A4049, #0E7C5A, #B3123C, #1E3A8A, #9A6B1F, #A21CAF, #0D6E6E`). The preview gradient is **computed from the chosen base color**: `lighten(base, 28%) 0% → base 45% → darken(base, 42%) 100%`, at 150°. "CARD PROVIDER" — Visa / Mastercard / RuPay / Amex, whose mark renders live on the preview. Then a "CARD DETAILS" card (Bank Name, Holder Name, Card Number, Expiry MM/YY, CVV).

### 7. Authentication flow (full screen, shown on Log Out)
**Purpose:** Sign in / create account.
- Uses the shared `plane` (both themes) with an ambient **azure/cyan conic glow** blurred in the top-right corner (`rgba(47,107,255,.35) → rgba(67,210,255,.30) → rgba(120,160,255,.28)`, blur 50, opacity .6, slow 16s drift). The old rainbow glow is gone.
- **No screen-local status bar** — the app has exactly one status bar, owned by the shell; the auth content starts 78pt below the top.
- **Brand mark:** 78pt rounded square, `#1E48B8 → #08123A` at 150° with a cyan/azure specular **sweep** (4.2s loop, `#7FE7FF` → `#2F6BFF`), white "₹" glyph; wordmark "LEDGER" (15/700, 3px tracking, `ink2`).
- Title (30/800) + subtitle (15 `#9A9AA0`) that swap between "Welcome back / Sign in…" and "Create account / Start tracking…".
- **Login:** Email, Password (with show/hide eye). **Signup adds:** Full Name (top) and Confirm Password. Fields are white, `cornerRadius 12`, hairline border, with a leading SF-Symbol icon.
- "Forgot password?" link (accent). Primary button (accent gradient) = "Sign In" / "Create Account". Divider "or continue with" → **Apple** + **Google** buttons (white, hairline). Footer toggles between modes.

### 8. Receipt Scanner  ★ NEW
**Purpose:** Photograph or pick a receipt, have it read, review the parsed result, and add it as a transaction in one pass.
**Entry points:** the glass **Scan** button in the Home header (44pt circle, scan-frame glyph), and the **"Scan a receipt"** card at the top of the Add Expense sheet. Presented **full-screen** (`.fullScreenCover`) — it owns the whole frame including the tab bar area.

The flow is three states: `camera → reading → result`.

**8a. Camera / viewfinder** (theme-aware)
- Background: a radial camera plane, `camera1 → camera2 → camera3` at 90%/60% from 26%/14%. Light: `#EEF1F8 → #CCD5E6 → #A9B4CB`. Dark: `#333B4C → #181C26 → #080A10`.
- **Aurora layer:** a slow conic gradient (from 210° at 68%/78%) in accent blues, `blur(28)`, drifting on a 15s ease-in-out loop (translate ≤5% + scale to 1.18). On device prefer a **Metal shader** (`.layerEffect`) or a `TimelineView`-driven gradient over a CPU animation.
- **Vignette:** radial `clear 40% → cameraVignette 100%` (light `rgba(120,134,160,.42)`, dark `rgba(0,0,0,.72)`).
- **Detected-document frame:** 252×340pt. Four **corner brackets** (46pt arms, 3pt stroke, `cameraBracket` — light `rgba(10,16,36,.80)`, dark `white 92%`, 14pt outer radius). A **laser scan line** sweeps top→bottom on a 2.6s ease-in-out loop, fading in/out at the ends: 2pt tall, `transparent → #2F6BFF → #7FE7FF → #2F6BFF → transparent`, glow `0 0 24 5 rgba(67,150,255,.55)`.
- Inside the frame sits the live camera feed; the prototype shows a representative monospaced thermal receipt rotated −1.2° with a paper shadow (use `AVCaptureVideoPreviewLayer` on device).
- **Headline** below the frame: "Scan & Add / Your Receipt!" 36/800, −1.2 tracking, filled with a vertical gradient `cameraTitle1 → cameraTitle2` (light `ink 92% → ink 45%`; dark `white 96% → white 42%`). Sub: "Hold steady — edges snap automatically" 13 `cameraInk2`.
- **Controls row:** leading glass 52pt circle = back/dismiss. Centre = a glass capsule holding two buttons — a 60×52 **accent-gradient Capture** button (scan glyph, azure glow) and a 56×52 transparent **import from Photos** button (up-arrow glyph). Chrome uses `cameraChrome` / `cameraChromeBorder` (light `white 70%` / `ink 10%`; dark `white 10%` / `white 16%`).

**8b. Reading** (~1.3s, replace with real OCR duration)
- Full-bleed `plane`. Centred 112pt **spinning conic ring** (`clear → #43D2FF → #2F6BFF → clear`, 1.1s linear loop) with a `planeFlat` 7pt-inset disc holding a receipt glyph tinted `categoryElectronicsText` that **breathes** (scale 1→1.06, 1.6s).
- Copy: "Reading receipt…" (22/800 `ink`) + "Merchant, items and total" (14 `ink2`).
- On device: run `VNRecognizeTextRequest` (Vision) / `VNDocumentCameraViewController` for capture + perspective correction; this state is the request's in-flight UI.

**8c. Result — receipt paper**
- Background: a **bright azure plane** `#5C86FF → #8CA7FF → #BDCDFF → #DCE5FF` (radial, 120%/90% at 50%/−6%) — the one intentionally saturated surface in the app. The word "Receipt" is set 76/800 in `white 16%` as a watermark behind the paper.
- **The receipt is opaque paper** (`paper`: `#FFFFFF` light / `#FBFCFF` dark, ink `#0A1024`), no corner radius, with **torn zig-zag top and bottom edges** (12pt tall, 24pt tooth pitch — a triangle-wave mask; in SwiftUI use a custom `Shape` with a zig-zag path, not a mask). Shadow `0 30 60 −26 rgba(12,26,70,.55)`.
- Contents: merchant 34/800 + category 15 `#6C7488`; a **Date / Payment Method** pair; divider; **line items** (label `#414A60` / amount 600); divider; **Subtotal / Tax**; divider; **Total** with the amount at 30/800 tabular.
- **Action bar** (floating capsule, `white 90%` + blur, bottom 26pt, inset 20pt): 48pt circular **Back** (returns to camera), a text **Edit** button (pencil + label, dismisses the scanner and opens the Add Expense sheet pre-filled), and a 52pt near-black circular **Confirm** (checkmark) that commits the transaction.
- On confirm: dismiss to **Home** and show the **toast**.

**8d. Confirmation toast**
- Glass capsule pinned bottom-centre, 106pt above the bottom (clears the tab bar), `glassStrong` + blur + `glassBorder`, 14/600 `ink`: a 22pt accent-gradient check badge + "Starbucks ₹3,802 added". Auto-dismisses after **2.6s**.
- ⚠️ Implementation note from the prototype: animate it **in with a keyframe/transition on insertion** and gate visibility on presence in the hierarchy — do not leave it mounted at zero opacity relying on a property transition to reveal it.

---

## Interactions & Behavior
- **Tab navigation:** Home / Insights / Wallets / Profile switch the active view; ＋ opens the Add Expense sheet.
- **Home sheet drag:** continuous progress 0→1 drives header collapse + distribution bar morph; snaps on release.
- **Card stack:** tap top → send-to-back arc (~0.58s); tap back card → bring to front; whole stack tilts with device motion.
- **Holographic sheen:** always-on seamless hue rotation (~9–10s); intensity + card 3D rotation react to device tilt (CoreMotion on device).
- **Filters (Insights + Home):** tapping Wallet or Category chip expands an inline picker; **opening one closes the other**; selecting an item collapses the picker and updates the chip label.
- **Bottom sheets** (Add Expense, Add Wallet, Edit Profile, Change Password): slide up ~0.42s over a fading scrim; tap scrim or Cancel to dismiss.
- **Add Wallet preview** updates live with type/color/provider.
- **Auth:** toggle login↔signup; submit returns to Home (authenticated); Log Out shows the Auth flow.
- **Password fields:** eye toggles masked ↔ visible.
- **Receipt scan:** Scan button (Home header) or "Scan a receipt" (Add Expense sheet) → full-screen camera; **Capture** or **import** → `reading` (~1.3s / real OCR) → `result`. From the result: **Back** → camera, **Edit** → dismiss + Add Expense sheet pre-filled with the parsed values, **Confirm** → dismiss to Home + 2.6s toast.
- **Theme:** Profile has Follow System Theme + Dark Mode toggles; every screen including the scanner is theme-aware (the result screen's azure plane is intentionally identical in both).

## State Management
- `activeTab`: home | insights | wallets | profile
- `authed`: Bool; `authMode`: login | signup; `showPassword`, `showConfirm`: Bool
- Home: `sheetProgress` (0–1), snapped `sheetExpanded`
- Insights: `range` (daily/monthly/yearly), `walletFilter`, `categoryFilter`, `walletPickerOpen`, `categoryPickerOpen` (mutually exclusive)
- Home filters: `homeWalletFilter`, `homeCategoryFilter`, and their open flags (mutually exclusive)
- Wallets: `cardOrder` (array; front = index 0), `flippingCardID` (during the send-to-back animation)
- Add Wallet sheet: `open`, `type` (cash/debit/credit), `cardColor`, `cashLeather` (black/brown), `provider`
- Add Expense sheet: `open`
- Profile sheets: `profileSheet` (none | editProfile | changePassword)
- Scanner: `scanState` (nil | camera | reading | result), `parsedReceipt` (merchant, category, date, wallet, lineItems, subtotal, tax, total), `toastVisible` (auto-clears after 2.6s)
- Appearance: `followSystemTheme`, `darkMode` → resolved `colorScheme`
- Device motion: `tiltX`, `tiltY` from CoreMotion (feed card transforms + shader uniforms)

## Design Tokens

**Colors** — see the **Theming** table at the top for the full light/dark token set. Summary of what changed: the cool `#EFEFF2` app plane and the warm `#ECE5D2` Home plane are both **gone**, replaced by one shared near-neutral `plane` per theme; the green accent is replaced by the azure→cyan gradient; flat category fills are replaced by category **gradients + glows**.
- Accent: gradient `#2F6BFF → #43D2FF` (135°); flat `#2F6BFF`
- Scanner: camera plane `#EEF1F8/#CCD5E6/#A9B4CB` (light) · `#333B4C/#181C26/#080A10` (dark); result plane `#5C86FF → #DCE5FF`; paper `#FFFFFF`/`#FBFCFF` on ink `#0A1024`; receipt secondary `#6C7488`, item label `#414A60`
- **Category gradients:** see the Theming section table (Rent / Groceries / Electronics / Leisure / Others), plus extended flat hues for less-used categories: Clothing `#EC4899`, Utilities `#14B8A6`, Health `#EF4444`, Investment `#22C55E`
- **Card colours (Add Wallet):** `#4F46E5 #3A4049 #0E7C5A #B3123C #1E3A8A #9A6B1F #A21CAF #0D6E6E`
- **Cash leather:** Black `#1C1C1E`, Brown `#3A2A1A`; leather base `#3A2613`/`#4A3018`, text `#ECD6B3`/`#F6E9D2`
- **Card bases:** Sapphire `#403585→#2A2363→#171243`; Platinum `#6A727F→#3A4049→#202329`

**Typography** — system font (SF Pro / `-apple-system`). Scale used: 32/800 (page titles), 30/700–800, 26/800, 21/700, 20/700, 18/700, 17/700, 16 (600/700 body), 15, 14, 13 (600/700 labels), 12/11 (captions). Tabular numerals for all currency. Letter-spacing: −1 to −0.3 on large numerals/titles; +tracking on small uppercase labels.

**Spacing** — screen side padding 22pt; card inner padding 18–24pt; row vertical padding 13–17pt; inter-card gap 12–22pt.

**Radii** — cards 12–14; sheets 16 (top); tab bar 33 (capsule); active tab pill 16; chips/segments 9–13; buttons 12; pills/dots 999.

**Shadows** — cards: `shadowCard` (see Theming) + hairline `border`. Tab bar: `0 8 30 -8 rgba(20,20,40,.3)` + inner top highlight `glassHighlight`. Sheets: `0 -1 0 border, 0 -22 48 -26 rgba(0,0,0,.6)`. Accent button: `0 6 14 -8 rgba(47,107,255,.45)`. Accent glow (＋, active bar, capture): `0 0 26 -4 rgba(67,190,255,.9)`.

**Materials (glass)** — tab bar / headers / segmented tracks / sheet buttons / **cards** / filter pickers / toast all use `glass`–`glassStrong` + `blur(18–24) saturate(180%)` + a `glassHighlight` top-edge highlight. Map to SwiftUI `.ultraThinMaterial` / `.regularMaterial` in the appropriate shape, with a `.white.opacity(0.6)` stroke and inner highlight.

## Assets
- **No raster assets or external fonts** — everything is system font + SF-Symbol-equivalent line icons (drawn as inline SVG in the prototype; use SF Symbols in SwiftUI). Network logos (Visa/Mastercard/RuPay/Amex) are drawn as simple vector marks — use official brand marks in production, respecting their brand guidelines.
- Avatars/monograms are text initials over a colored fill.

## Files
- `Expense Tracker.dc.html` — the complete interactive design reference (all screens, sheets, and interactions).
- `support.js` — the prototype runtime (needed only to run the HTML locally; not part of the app).

## SwiftUI implementation notes (summary)
- **Leather + holographic cards → Metal shaders** (`ShaderLibrary`, `.colorEffect`/`.layerEffect`) driven by **CoreMotion** tilt; the HTML pointer-tilt and SVG-filter leather are stand-ins for these.
- **Card stack** → `ZStack` with per-card 3D `rotation3DEffect` / offset / scale from stack index; send-to-back via keyframed `withAnimation` (or `KeyframeAnimator`) that raises Z before changing order.
- **Home dual-state distribution** → drag-driven progress with `matchedGeometryEffect` between the full bar+rows and the compact bar.
- **Bottom sheets** → `.sheet` + `.presentationDetents` + `.presentationCornerRadius(16)`.
- **Glass chrome** → `.background(.regularMaterial, in: shape)` + white stroke + highlight.
- **Segmented controls** → restyled `Picker(.segmented)` or custom.
- **Charts** → Swift `Charts`: `BarMark` clipped to `Capsule()`, `RuleMark` for the dashed average, `.annotation` for the glass value chip, gradient `.foregroundStyle` on the active bar.
- **Receipt scanner** → `.fullScreenCover`; `VNDocumentCameraViewController` (or `AVCaptureSession` + `VNDetectDocumentSegmentationRequest`) for capture, `VNRecognizeTextRequest` for parsing. The **aurora** and **laser sweep** are best done as a Metal shader / `TimelineView`; the torn receipt edges as a custom zig-zag `Shape`; the reading ring as an `AngularGradient` in a `.rotationEffect` repeat-forever animation.
- **Theming** → semantic Asset Catalog colours (Any/Dark) or a token struct switched on `colorScheme`; `.preferredColorScheme(nil)` when Follow System is on.
- **Category gradients** → `LinearGradient` per category + a matching `.shadow(color: glow, radius:)`; static — no animated sheen.
