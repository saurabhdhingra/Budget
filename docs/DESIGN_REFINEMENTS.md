# 🎨 Design refinements — neumorphism, dynamic sizing, smoother motion

This pass keeps the existing flat, minimal HIG design intact while adding soft depth,
fixing text clipping, and smoothing a few implicit animations. The Metal shaders and the
wallet-card stack animations were intentionally **not** touched.

## 1. Neumorphism (soft depth, still minimal)

- New **`Components/Neumorphism.swift`**: a `DesignTokens.Neumorphic` token set (paired
  light/dark shadows, theme-aware) and a reusable `.neumorphic()` surface modifier.
- The app-wide content card (`glassCard`, in `GlassStyles.swift`) now carries a **subtle paired
  shadow** — a soft lower shadow + upper highlight — so cards gently lift off the plane without
  borders, glows, or any colour change. The flat palette is preserved; only depth is added.

![Neumorphic auth surfaces](screenshots/01-launch.png)

## 2. Dynamic sizing (no more clipped text)

The app used fixed point sizes everywhere, so long names and large amounts could clip. A new
`.scalable()` modifier (`lineLimit` + `minimumScaleFactor`) lets text shrink to fit before
truncating. Applied to the most clip-prone spots:

- `HeaderView`: the user's name, the "spent this month" amount, and each category name/amount.
- `TransactionView`: the transaction description and amount.
- Added `Spacer(minLength:)` guards so text and trailing controls never collide.

![Home surfaces with scalable currency](screenshots/02-neumorphic-home.png)

## 3. Smoother implicit animations

- `HeaderView`'s collapse/expand morph switched from `easeOut` to a gentle **spring**
  (`response: 0.35–0.4, dampingFraction: 0.85–0.86`) for a softer, more natural feel as the
  sheet is dragged. The continuous drag-driven `progress` binding is unchanged.

## Guardrails honored

- `Utils/*.metal` (Holographic / MovingGradient / Rainbow shaders) — untouched.
- `Core/Wallets/Components/*` (CardStackView, LoopingStack, WalletCardView, TiltMotionModel …)
  — the wallet-card animations — untouched.

> Verified with `xcodebuild -scheme Budget ... build` (**BUILD SUCCEEDED**) and by launching the
> app in the simulator.
