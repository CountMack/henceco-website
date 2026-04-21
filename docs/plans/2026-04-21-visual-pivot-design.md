# Hence Co. Visual Pivot — Design Doc (2026-04-21)

## Context

Phase 1–2 of the Hence Co. redesign built five pages (Home, About, Work, Process, Contact) + 404 on a navy + antique-gold + Fraunces/Inter visual system. The owner then surfaced [sicora.com](https://sicora.com/) as a feel they want to pull toward.

After direct inspection of sicora's live site, the design language (not content) is:

- Warm cream surface (`#FBFAF7`) + warm near-black ink (`#262420`) + terracotta accent (`#A07553`)
- Three serif roles: Cormorant (airy display), Marcellus SC (small-caps label), Heebo (light sans body)
- Centered-logo split nav with lowercase labels
- Full-bleed residential photography with frosted cream overlay panels behind hero copy
- Tenor: airy, elegant, residential, editorial — warm, not cool

Hence Co.'s new logo (shared during the brainstorm, to replace `public/logo.png`) already sits on cream + uses navy + antique-gold + a tracked small-caps sans role in the "DESIGN BUILD" subline. The logo is doing the brand tension the site needs to echo.

## Goal

Pivot the visual system toward sicora's editorial feel **while keeping the logo's native navy + antique-gold palette** — the same philosophy, executed with original type choices so the site is Hence-able, not a knockoff.

## Scope

**In scope (visual system rework):**
- Surfaces, type, layout, nav, hero pattern, section patterns
- Add a new first-class page: **Relocating** (for clients moving to Central NY)
- Swap `public/logo.png` with the confirmed new logo

**Out of scope:**
- IA changes to existing pages (Home, About, Work, Process, Contact)
- Portfolio engine (still Phase 3)
- CMS (still Phase 4)
- Content/copy rewrites (Phase 5) — Relocating page copy drafted later

## Approach — "Option C"

Flip surfaces to **cream + warm ink**, keep **navy + antique-gold** as Hence's palette, adopt a thinner editorial serif, add a small-caps serif label role, restructure to **centered-logo split nav**, rebuild heroes around full-bleed photos with frosted overlay panels. Same philosophy as sicora, different specific type + palette choices.

## Palette

| Role | Value (first-pass, color-match to logo file before commit) | Use |
|---|---|---|
| Surface / Cream | `#F4EFE4` | Page background, dominant surface |
| Ink / Navy | `#1D2A3C` | Body text, H1–H3, logo mark, footer surface |
| Accent / Gold | `#B8A272` | Small-caps labels, underlines, link hover |
| Soft warm gray | `#E7E2D6` | Subtle section dividers, card fills, form inputs |
| Paper | `#FBF8F0` | Lifted surfaces — cards, modal, forms |

**Hero photo overlays:** white text; optional frosted-cream panel (cream @ ~85% + subtle backdrop blur) for longer hero copy.
**Dark moments:** navy footer + occasional navy break section — used sparingly.
**Accessibility:** navy-on-cream is strong contrast. Gold-on-cream restricted to ≥18px + small-caps labels, never body.

## Typography

| Role | Face | Notes |
|---|---|---|
| Display serif | **Lora** (500–600) | Transitional, warm, open-source. Distinct from Fraunces + Cormorant. Complements the logo wordmark without fighting it. |
| Label / small-caps | **Cinzel** (500, tracked +0.10–0.14em, uppercase) | Roman monumental caps — architectural lineage, architect-firm fitting, clearly not Marcellus SC. Carries the "DESIGN BUILD / SINCE 1998" spirit throughout. |
| Body sans | **Inter** (kept) | Already wired. Neutral. No gain from swapping. |

### Type scale

| Element | Face | Size | Weight | Notes |
|---|---|---|---|---|
| Hero display | Lora | 64–80px | 500 | LH 1.05 |
| H1 | Lora | 48px | 500 | LH 1.1 |
| H2 | Lora | 32px | 500 | LH 1.2 |
| Eyebrow / section label | Cinzel | 13px | 500 | tracked 0.12em, uppercase, gold |
| Body | Inter | 17–18px | 400 | LH 1.5 |
| Meta / caption | Inter | 14px | 400 | LH 1.4 |

The tracked-gold Cinzel eyebrow is the **visual tell** that unlocks the editorial feel — the move that makes the whole system read as intentional.

## Layout rhythm

- Container max width ~**1240px**, 6–8% horizontal margin desktop
- 12-column grid, ~28px gutters
- Full-bleed sections break out of the container
- Vertical rhythm: **120–160px** top/bottom section padding on desktop — pages should feel unhurried

### Six reusable section patterns

1. **Full-bleed photo hero** — image + frosted cream overlay panel
2. **Asymmetric image+text** — alternating L/R, 6-col image + 5-col text w/ 1-col offset
3. **Three-up gallery grid** — project categories, process phases, service cards
4. **Quiet centered text block** — narrow (~640px), for manifesto/philosophy
5. **Navy break section** — used sparingly; dark contrast block, white text + gold accents
6. **Full-bleed quote / statement** — photo bg dimmed, large Lora pull-quote overlay

### Motion

No parallax, no scroll-hijacking. Subtle 200ms fade-up on section enter. Discipline over motion.

## Navigation

**Desktop — centered-logo split nav:**

```
[ WORK  PROCESS  RELOCATING ]   [ LOGO ]   [ ABOUT  CONTACT ]   [ START A PROJECT → ]
```

- Cinzel 13px tracked uppercase, navy on cream
- Gold underline hover (L→R expand, ~200ms)
- Right-side CTA pill: navy fill, gold border, white Cinzel caps
- Sticky behavior: opaque-cream background + hairline border after ~80px scroll; logo shrinks ~20%
- Current-page: persistent gold underline
- On hero photo sections: transparent bg, white text, thin white divider until sticky triggers

**Mobile:**

- Logo centered, hamburger right (navy)
- Drawer slides from right, full-height cream
- Nav items stacked centered, Cinzel 20px, ~64px line spacing
- Gold hairlines between items; CTA pill at bottom

## Hero pattern

**Homepage hero:**

- Full-bleed residential photo, ~92vh desktop / 60–70vh mobile
- Cream @ 85% + backdrop-blur overlay panel, positioned **center-left** (offset, not perfectly centered — distinguishes from sicora)
- Inside panel, stacked:
  1. Cinzel eyebrow (gold, tracked)
  2. Lora display headline, 72–80px, navy, 2-line max
  3. One short body sentence (Inter 18px, navy)
  4. Ghost CTA — navy border, navy Cinzel caps, hover fills navy w/ white text
- Thin gold scroll-hint hairline + Cinzel caption at bottom

**Internal page heroes:**

- ~60vh, same panel pattern, no CTA
- Eyebrow names the section ("ABOUT", "OUR PROCESS", "FOR RELOCATORS")
- Headline is the page's thesis, not the page name

**Variant — cinematic hero (toolkit):**

- No panel; white Lora text direct on image with soft drop-shadow
- Use for Work index and big photo moments where the image should carry more

**Motion:**

- Photo fades in, panel fades in 300ms later (~400ms total)
- No parallax on exit

## New page: Relocating

First-class nav item for clients buying a Central NY home sight-unseen who want a local design-build partner ready for close. Uses the same section patterns — hero + asymmetric image+text + three-up grid for common relocation questions + navy pre-footer CTA. Content drafted later; design system handles it natively.

## Non-goals

- Not a clone of sicora. Same editorial philosophy, different palette (navy + gold vs charcoal + terracotta), different type (Lora + Cinzel vs Cormorant + Marcellus SC), different hero layout (offset panel vs centered), different nav treatment.
- Not reworking IA of existing pages.
- Not introducing CMS, portfolio engine, or content rewrites — those are later phases.

## Open items (to resolve during execution)

- **Eyedropper exact hex values** from the confirmed logo file before committing palette
- **Swap `public/logo.png`** with the new logo image (user saves file; then implementation replaces)
- **License check:** Lora + Cinzel + Inter all OFL / SIL — fine for commercial use. Verify during execution.
- **Relocating page copy:** TBD — draft in Phase 5
- **Photo selection:** identify the homepage hero photo and per-page heroes from the existing library

## Next step

Hand off to the `writing-plans` skill to produce an implementation plan with ordered, testable steps.
