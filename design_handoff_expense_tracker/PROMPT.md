# PROMPT — for Claude Code

You are implementing a visual redesign and one new feature in an existing **SwiftUI iOS expense-tracker app**.

## Inputs in this bundle
- `README.md` — the full design spec. It is the source of truth for colors, type, geometry, motion and behavior. Read it completely before writing code.
- `Expense Tracker.dc.html` + `support.js` — an interactive HTML prototype of the finished design. Open it in a browser and click through every screen, the theme toggle, the filters, the distribution pill drag, and the receipt scan flow. When the spec and the prototype disagree, follow the prototype's behavior and tell me about the conflict.

## What to do

### 1. Apply the new visual language app-wide
Implement the **Theming** section at the top of `README.md` first, as semantic tokens (Asset Catalog colors with Any/Dark appearances, or a token struct switched on `colorScheme`). Then convert every screen to read those tokens. Specifically:

- Replace the old cool `#EFEFF2` app background **and** the warm `#ECE5D2` Home background with the single shared near-neutral `plane` gradient per theme. There is no longer a separate Home plane.
- Replace the green accent (`#12B257`) everywhere with the azure→cyan accent gradient `#2F6BFF → #43D2FF` (flat `#2F6BFF` where a solid is needed): tab bar ＋, primary buttons, active tab icon, active chart bar, avatar, capture button.
- Make surfaces translucent, not solid: cards, sheets, filter pickers, chips, headers and the tab bar are all materials over the plane with a hairline top highlight. Only the receipt paper and the wallet card faces stay opaque.
- Replace flat category fills with the **category gradients + glow** table, including the Home distribution pills and legend dots.
- Rebuild the Insights bar chart per spec: fully-rounded capsule bars, dashed average rule, accent-gradient active bar with glow, and a floating glass value chip. Add the ± delta line under each Top Transactions amount.
- Support **light, dark, and Follow System**, wired to the existing Profile toggles. Every screen must be correct in both themes.

### 2. Keep the distribution pill behavior identical
Section 1 of the spec (Home). The pill distribution's **interaction and morph between the two states must not change** — same drag, same two states, same transition feel. Only its appearance changes (gradient fills, glow, gradient legend dots).

**Do not add an animated sheen or moving shine to the pills.** It was tried and explicitly rejected. The pills are static gradient capsules.

### 3. Build the Receipt Scanner (new feature)
Implement §8 of the spec end to end:

- Two entry points: the glass Scan button in the Home header, and the "Scan a receipt" card at the top of the Add Expense sheet.
- Presented as `.fullScreenCover` with three states: `camera → reading → result`.
- **Camera:** live `AVCaptureVideoPreviewLayer` (or `VNDocumentCameraViewController`) inside the bracketed 252×340 frame, with the drifting aurora layer, vignette, and the sweeping laser line. Capture button plus import-from-Photos.
- **Reading:** real OCR — `VNRecognizeTextRequest` (with document segmentation / perspective correction) — behind the spinning conic ring UI. Parse merchant, category guess, date, line items, subtotal, tax and total into the `parsedReceipt` model.
- **Result:** the torn-edge opaque receipt on the azure plane showing the parsed values, with the floating action bar: Back → camera, Edit → dismiss and open Add Expense pre-filled with the parsed values, Confirm → commit the transaction, dismiss to Home, show the 2.6s glass toast.
- Prefer Metal shaders (`.layerEffect`) or `TimelineView` for the aurora and laser sweep rather than CPU-driven animation.
- Note the toast caveat in §8d: gate it on presence in the hierarchy with an insertion transition; do not leave it mounted at zero opacity relying on a property animation to reveal it.

### 4. Do NOT touch the wallet cards
**The Wallets screen's cards are finished and must not be modified.** Leave completely as-is:

- the holographic credit/debit card faces and their Metal shader sheen,
- the photoreal leather cash wallet (noise, mottling, stitching),
- the card stack geometry, the CoreMotion tilt response, and the deck-shuffle animation,
- all card sizing, corner radii, layering and shadows.

The only thing that may change on Wallets is the **surrounding chrome** — the sticky header, the "+" button, and any list rows below the stack — which should pick up the new tokens like every other screen. If a global token change would alter how a card face renders, exclude the cards from that change instead.

Apply the same restraint anywhere else the design already works: this is a restyle plus one new feature, not a rewrite.

## Working agreement
- Match the existing project's architecture and conventions; do not restructure the app.
- No hard-coded greys or hex values in views — everything through the tokens.
- Verify each screen in light and dark before moving to the next.
- Flag anything in the spec you cannot implement natively rather than approximating silently.
