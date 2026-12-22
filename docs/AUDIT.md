# Budget — Full App Audit

**Date:** 2026-10-06 · **Scope:** entire iOS app (`Budget/`) + backend (`expense-api/`), reviewed against the current design PROMPT (Apple HIG / Health-app restyle) and the behavior spec in `design_handoff_expense_tracker/README.md`.
**Method:** 8 independent review angles (per-screen missing cases ×2, client↔backend contract trace, design compliance ×2, reuse/simplification, efficiency, altitude) → dedup → per-candidate verification. Every finding below was **confirmed against source** with file:line evidence.

The 10 most severe findings were reported separately via the code-review tool. This document is the complete picture, organized by theme, including everything below that cut.

---

## 1. Design parity — what is NOT complete vs. the design

### 1.1 The HIG restyle is essentially not started
The newest PROMPT (Apple HIG, Health-app look) is unimplemented across the board; the app is still fully on the previous "Utopian Glass" spec:

| PROMPT requirement | Current state |
|---|---|
| System semantic colours; no hex outside card faces/receipt paper | ~100 hard-coded hex tokens in `DesignTokens.swift` style every screen; zero uses of `systemGroupedBackground`/`label`/`separator` |
| Glass only on chrome; content cards opaque, no shadow/border, 22pt corners | `glassCard` (`GlassStyles.swift:28`) puts material + border + shadow on content cards at 14pt; Insights stacks a glass chip inside a glass card |
| Flat accent & category colours, no gradients/glows on content | Gradient + glow styling everywhere (category pills, chart bar, buttons) |
| Chart: trailing axis labels, solid top/baseline, flat accent bar, leading value label | `.chartYAxis(.hidden)` (`InsightsView.swift:284`), gradient+glow bar, floating glass chip annotation; only the dashed midline exists |
| Official provider logos (Visa white, MC/Amex colour, RuPay on plate) | `Assets.xcassets` contains only AccentColor + AppIcon; marks are hand-drawn Text/Circles (`WalletCardView.swift:351`, `AddWalletView.swift:508`) |
| Cash wallet: folded-leather spec (asymmetric 5/16pt corners, crease spine, stitching off the left edge) | Uniform 16pt corners, no spine, stitching on all four edges (`WalletCardView.swift:55,63,119`) |
| Holo sheen static at rest, moves only with tilt (shader uniforms, 0.25s smoothing) | `TimelineView(.animation)` + Canvas idle-loops the sheen forever; tilt only modulates intensity (`WalletCardView.swift:288`) |
| Native components (NavigationStack, List .insetGrouped, Picker .segmented) | None used; all custom recreations |

**Blocker:** the PROMPT's referenced inputs — `assets/providers/` (official SVGs) and `Expense Tracker Apple.dc.html` — are **not in the repo**. The restyle cannot be completed as written without re-obtaining them.

### 1.2 Spec'd behaviors missing or wrong
- **Home filter chips are decoration** — "All Wallets"/"All Categories" render with no tap action, no pickers, no filter state (`HomeView.swift:139`). Spec requires inline pickers that are mutually exclusive and actually filter the list.
- **Card stack has no tap interactions** — spec: tap top card → 0.58s send-to-back arc; tap back card → bring to front. Implemented: only a horizontal drag slides the top card off-screen; back cards are inert (`CardStackView.swift:200`, `.allowsHitTesting(index == 0)`).
- **Home header morph is a threshold toggle, not a continuous morph** — both bar variants and font sizes switch at `progress > 0.5` (`HeaderView.swift:33,58,72,82`); it's an animated jump at the boundary, not drag-tracked interpolation (spec: continuous 0→1, `matchedGeometryEffect`).
- **Change Password is a no-op** — Save is `// TODO` + `dismiss()` (`ProfileView.swift:461`).
- **Profile stat tiles hardcoded** — ₹38,400 / 3 wallets / 42 txns constants (`ProfileView.swift:26`).
- **Trend metrics fabricated** — "12% vs May" badge hardcoded on Home (`HeaderView.swift:105`) and Insights (`InsightsView.swift:213`); Top-Transaction deltas always "0%" because the backend never sends `delta_percent` (`InsightsView.swift:412`, `models/expense.go:35`).
- **Wallet/expense deletion unreachable** — `WalletService.deleteWallet` has zero UI call sites; no expense delete exists at all.

---

## 2. Missing / unhandled cases per screen

### New-user & empty states (most severe)
- `GET /expenses` and `GET /wallets` marshal **nil slices as JSON `null`** (`expense.go:266,284`; `wallet.go:45`) and the Swift models declare non-optional arrays → **decode throws for every brand-new user** on Home, Wallets, and the Create Transaction wallet picker. (The wallet-filter branch at `expense.go:242` uses `make(...,0)` — the fix pattern already exists in the codebase.)

### Session / auth
- `executeRequest` has **no 401 handling** — no refresh, no retry, no logout (`AuthService.swift:295-324`); `/refreshToken` exists but is never invoked on API failure. Mid-session expiry = endless raw "Unauthorized" alerts.
- Login/register **hardcode a 24h expiry guess** (`AuthService.swift:133,160`) since the API returns only `{token}`; it happens to match `utils/auth.go:19` today, drifts silently if the TTL ever changes.
- `postRequest` (login/register/refresh) **discards error bodies** — the backend's actionable validation messages (e.g. bad email format details) collapse to "Server error (Status: 400)" (`AuthService.swift:230`).
- Tokens live in **UserDefaults, not Keychain** (acknowledged by a code comment).

### Wallets
- **RECENT never loads initially** — only `onChange(of: frontCardIndex)` fetches expenses, and the index starts and stays 0 (`WalletsView.swift:65`).
- **"Total balance" adds credit-card debt as an asset** (`WalletsView.swift:19`) while the caption itself labels credit as "Outstanding" (`CardStackView.swift:123`).
- **Wallet colour never round-trips** — decoder hardcodes `.gray`, encoder omits color, upload sends unstable `Color.description`; three views patch with `.gray` sentinel checks (`Wallet.swift:76`, `AddWalletViewModel.swift:27`, `WalletCardView.swift:46,177`, `CardStackView.swift:87`).
- **Add Wallet validation**: no card-number length/digit check, no MM/YY validation ("99/99" saves), `Double(initialBalance) ?? 0` silently coerces garbage; negative balances accepted (`AddWalletView.swift:413-425`).

### Create Transaction
- `isFormValid` only checks `Double(amount) != nil` — "0" and negatives pass, backend `gt=0` rejects with a 400 the user sees as an opaque alert (`CreateTransactionView.swift:26`).

### Insights
- **Chart order is random** — backend builds chartData by ranging a Go map (`expense.go:379`, comment admits it), client never sorts, and `chartData.last` is assumed to be "current" (`InsightsView.swift:27`) → shuffled bars, arbitrary highlighted bar.
- **Stale wallet filter** — deleting the selected wallet leaves `selectedWalletId` filtering while the chip reads "All Wallets" (`InsightsView.swift:159`); the dropdown `ForEach(options, id: \.0)` keys on wallet **name**, so duplicate names collide (`InsightsView.swift:476`).

### Scanner
- **Confirm bypasses the canonical save path** — `confirmReceipt()` re-fetches wallets inline and picks one by name-substring match, defaulting to `wallets.first` (`ReceiptScannerView.swift:565`) → receipts silently booked to the wrong wallet; future save-path logic won't apply to scanned receipts.

### Cross-screen data freshness
- Four ViewModels hold **independent wallet/expense copies** with no shared store; writes never invalidate the others (`HomeViewModel`, `WalletsViewModel`, `InsightsViewModel`, `CreateTransactionViewModel`). Home stays stale after a scan/add until relaunch or tab-recreate.
- `BudgetTabView`'s `switch selectedTab` **destroys and recreates each tab** on switch — `@StateObject` VMs rebuilt, every `.task` refetches unconditionally, scroll/stack positions lost (`BudgetTabView.swift:46`).

### Backend data integrity
- **Balance drift**: wallet balance is decremented and saved *before* the expense insert (failure = money gone, no record), and Update/DeleteExpense never re-adjust (`expense.go:77-83,128,159`).
- **Latent route mismatch**: `DELETE /expense/:id` is singular (`main.go:29`) while the client's only id-based URL helper produces `/expenses/{id}` — the moment delete is wired client-side it 404s.
- Hardcoded production Neon DSN (with credentials) committed in `config/database.go`.

---

## 3. Performance (Wallets tab is the hotspot)

- **Whole-stack 60Hz re-render**: CoreMotion writes `@State tiltX/tiltY` on `CardStackView` itself at 1/60s inside `withAnimation` — every card re-evaluates continuously; worse, `time: Date().timeIntervalSince(startTime)` (`CardStackView.swift:43,132-139`) changes on every body pass, defeating SwiftUI diffing entirely.
- **Per-frame Canvas sheen**: each credit/debit card runs `TimelineView(.animation)` + Canvas drawing 8 full-width fills composited with `.colorDodge` (offscreen pass) at up to 120Hz, idle or not (`WalletCardView.swift:288-314`).
- **Leather grain re-randomized every frame**: 200 `CGFloat.random` ellipses inside the Canvas draw closure → shimmering texture + wasted CPU (`WalletCardView.swift:139-152`).
- **Splash over-invalidation**: `TimelineView(.animation)` wraps the whole ZStack including static text at up to 120Hz (`SplashView.swift:16`).
- **DateFormatter allocations in row bodies** (`TransactionView.swift:47`, duplicated in `InsightsView.swift:432`, `CreateTransactionView.swift:319,325`, `ReceiptParser.swift:188`) — hitches during fast list scrolls.
- **Tab switching = network churn** (see §2 cross-screen) — 3+ redundant requests per Home↔Wallets round trip.

**Fix directions:** move tilt into a leaf wrapper applying only the rotation effects; drop the dead `time` param; render the sheen via the already-written Metal shader (`.colorEffect`) or static gradient + `hueRotation`; seed/cache grain positions; scope `TimelineView` to the shader leaves; static formatters / `Date.FormatStyle`; keep tabs mounted (ZStack/TabView) or add service-level caching.

---

## 4. Dead & duplicated code

- `LoopingStack.swift` + `LoopingCard.swift` (185 lines) — superseded by `CardStackView`, zero references. Delete.
- `CreateWalletVM.swift` — empty file (header + import only). Delete.
- `HolographicShader.metal` (`holographicSheen`) and `MovingGradient.metal` (`animatedGradientFill`) — compiled but never referenced; only `sinebow` is used. Either adopt the shader for the sheen (also fixes §3) or delete.
- **Currency formatting**: ~20 inline call sites with ≥4 divergent styles plus 3 private helpers — no shared formatter; same `Expense.amount` renders differently on different screens. Introduce one `₹` formatter.
- **`deleteWallet` re-implements raw networking** (own URLSession call, own status range) because `executeRequest` can't handle empty bodies (`WalletService.swift:33`) — generalize the shared pipeline with a no-content variant.

---

## 5. Suggested fix order

1. **Backend nil-slice → `make(...,0)`** in `ListExpenses`/`ListWallets` + make client arrays default-empty (unblocks every new user; smallest diff).
2. **401 refresh-and-retry inside `executeRequest`** + return real expiry from login/register (or decode the JWT `exp`).
3. **Balance integrity**: wrap create in a transaction; re-adjust on update/delete (or stop storing derived balance and compute it).
4. **Wire the real data**: Profile tiles, trend badges, deltas (compute server-side or hide), Wallets initial RECENT fetch, credit-exclusion in Total balance, wallet colour round-trip (send a stable token, decode it).
5. **Shared wallet/expense store** (environment object) + keep tabs mounted — kills the staleness matrix and the tab-switch churn together.
6. **Wallets perf pass** (leaf tilt wrapper, shader sheen, cached grain).
7. **Design restyle** per the HIG PROMPT — after re-obtaining `assets/providers/` and the Apple prototype HTML.
8. Cleanup: delete dead files, unify formatters, validation on both sheets, Change Password implementation.
