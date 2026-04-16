# Hence Co. Website Redesign — Design Document

**Date:** 2026-04-16
**Status:** Approved — ready for implementation planning
**Scope:** Full redesign and rebuild of henceco.com

---

## 1. Positioning & Goals

**Brand:** Hence Co. — Design Build, Since 1998, DeWitt NY. (Dropping the "J." from "J. Hence & Co." to match the new logo.)

**Voice:** "Confident Craft" — aspirational but welcoming. Plain-spoken, proud of the work, process-transparent. Not austere-architect, not boutique-hotel luxury.

**Strategic context:** Firm currently does $1M–$1.5M gross annually, targeting multi-million growth. The site must signal "established and serious" to attract higher-end work, without filtering out the profitable mid-market kitchen and addition jobs that sustain the business today.

**Goals:**
- Reposition from the previous "gold + charcoal luxury warmth" direction to "ink navy + antique gold + drafting craft" that feels established and thoughtful
- Make individual project case studies the primary marketing asset
- Keep the site evergreen so low update cadence is not visible
- Enable the owner (solo updater, non-diligent cadence) to add projects in under 15 minutes via a visual CMS

---

## 2. Tech Stack

| Layer | Choice | Why |
|---|---|---|
| Framework | **Astro** | Static output, component-based, markdown content collections, zero JS by default |
| CMS | **TinaCMS** | On-page visual editing; content stays as markdown in the git repo (portable, no lock-in) |
| Hosting | **Cloudflare Pages** or **Netlify** | Free tier, auto-deploy on git push |
| Forms | **Formspree** | Keep existing endpoint `mlgprkbg` |
| Analytics | **Plausible** or **Cloudflare Web Analytics** | Privacy-friendly, no cookie banner |
| Domain | henceco.com | DNS cutover at launch |

---

## 3. Visual System

### Palette (from new logo)
| Token | Hex | Role |
|---|---|---|
| Ink Navy | `#1E2A3A` | Primary, dominant |
| Antique Gold | `#B89968` | Accent — CTAs, rules, small marks. Used sparingly. |
| Warm Off-White | `#F6F3EC` | Background |
| Paper Stone | `#E8E2D6` | Secondary background, section dividers |
| Graphite | `#2E2E2E` | Body text on light backgrounds |
| Muted Ink | `#3A4556` | Tertiary text, hover states |

No pure black. No bright anything.

### Typography
- **Display:** GT Sectra or Freight Display (preferred — licensed). Fallback: Fraunces (free via Google Fonts).
- **Body:** Söhne or Inter (preferred). Fallback: Inter (free via Google Fonts).
- Avoid Playfair — overused in this category.

### Photography
- Full-bleed, color-graded warm neutrals
- Mix of wide room shots + architectural detail shots (joinery, hardware, transitions)
- "Before" image per project where available
- No stock. No staged "craftsmen at work" shots unless genuinely great.

### Motion
- Quiet: fade-in reveals, subtle image parallax on project heroes, smooth anchor scrolls
- No custom cursor, no page transitions, no loaders
- Respects `prefers-reduced-motion`

---

## 4. Site Map

```
Home
Work
  ├─ [project-1]
  ├─ [project-2]
  └─ ... (10 projects at launch)
Process
About
Contact  (FAQs as accordion section)
```

**Navigation:** Home · Work · Process · About · Contact · [Begin a Project] (CTA)

---

## 5. Page Blueprints

### Home
1. Hero — full-bleed photo + short statement ("Design-build for homes in Central New York, since 1998.")
2. Featured Work — 3–4 hand-picked projects, large cards
3. How We Work — 3-phase process (Concept / Preconstruction / Construction), brief
4. About snippet — one paragraph + photo, link to full About
5. CTA band — "Start a project with us"
6. Footer

### Work (index)
- Filter pills: All · Whole Home · Kitchen · Addition
- Grid of project cards (photo + name + one-line scope)
- No dates, no "recent" labels

### Project page
- Hero image (full-bleed)
- Title + location + scope summary (e.g., "Whole Home · Manlius NY · 4,200 sq ft")
- Story (2–3 short paragraphs)
- Photo gallery (mix of full rooms + details)
- Optional client quote
- "See more work" strip at bottom

### Process
- Intro paragraph
- 3 phases, each with name, 2–3 paragraphs, representative photo
- FAQ accordion at bottom (folded in from current FAQs page)
- CTA

### About
- Founding story (1998)
- Philosophy (short — 2 paragraphs, no italic platitudes)
- Team photos (optional)
- Service area, licensing, credentials
- CTA

### Contact
- Intake form (current fields, Formspree submit)
- Office location / email / phone
- Response expectation ("We reply within 2 business days")

---

## 6. Portfolio Content Model

Each project is one markdown file at `src/content/projects/{slug}.md`:

```yaml
---
title: "Manlius Farmhouse"
slug: "manlius-farmhouse"
type: "whole-home"         # whole-home | kitchen | addition
location: "Manlius, NY"
scope: "4,200 sq ft gut renovation"
hero: "/projects/manlius/hero.jpg"
gallery:
  - "/projects/manlius/01.jpg"
  - "/projects/manlius/02.jpg"
quote: ""                  # optional
quote_attribution: ""      # optional
featured: true             # shows on homepage
order: 1                   # manual ordering
---

Story body in markdown…
```

TinaCMS exposes every field as a form control with image pickers.

**Anti-staleness rules baked in:**
- No date fields, no "Completed" labels
- No "Latest" or "Recent" language anywhere
- Homepage pulls by manual `order`, not auto "latest 3"
- No empty states — if Journal/blog is added later, it launches with 3+ posts or not at all

---

## 7. Phased Build

| Phase | Scope |
|---|---|
| 1. Foundation | Astro scaffold, design tokens, layout primitives, nav/footer, type/color system |
| 2. Static pages | Home, Process, About, Contact (with Formspree wiring) |
| 3. Portfolio engine | Work index, project template, content collection schema, seed 3 projects |
| 4. TinaCMS wiring | Admin UI, visual editing, image uploads, schema matching content collections |
| 5. Content load | Remaining 7 projects, final copy pass, SEO meta tags, Open Graph images |
| 6. Launch | DNS cutover, 301 redirects from old URLs, analytics, sitemap, robots.txt |

---

## 8. Success Criteria

- Lighthouse scores ≥95 on performance, accessibility, best practices, SEO
- Homepage First Contentful Paint <1.5s on simulated 4G
- Owner can publish a new project (photos + copy) in under 15 minutes via TinaCMS
- Mobile experience is demonstrably better than current site
- Site feels "full" with 10 projects — no visible thin states

---

## 9. Out of Scope (explicitly)

- Blog / Journal (can be added later; do not launch empty)
- E-commerce, bookings, calendar integration
- Client portal / project tracking
- Multiple languages
- Custom cursor, page transition animations
- Third-party reviews/testimonials widget (use quotes on project pages instead)

---

## 10. Open Items for Implementation Phase

- Confirm final display font (licensed GT Sectra/Freight vs. free Fraunces)
- Confirm hosting choice (Cloudflare Pages vs. Netlify) — TinaCMS works with either
- Confirm analytics choice
- Gather/review the 10 projects' photography and draft scope lines before Phase 5
- Collect any client quotes available
