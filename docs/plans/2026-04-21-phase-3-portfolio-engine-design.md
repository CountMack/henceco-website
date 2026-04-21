# Phase 3 — Portfolio Engine Design

**Date:** 2026-04-21
**Status:** Approved design, ready for implementation plan
**Prior phases:** Phase 1–2 foundation (`2026-04-16-henceco-redesign-design.md`), Phase 2.5 visual pivot (`2026-04-21-visual-pivot-design.md`)

## Goal

Replace the placeholder `/work` page with a real portfolio engine. Deliver a project content collection, an index grid, per-project detail pages with lightbox galleries, and two new home-page sections (featured tile grid + one featured case study). Seed with 3 clearly-labeled placeholder projects so the engine ships working end-to-end, ready for real content in Phase 5.

## Strategic decisions (locked in during brainstorm)

- **No filters on `/work`.** Single chronological grid. Each card carries a category label and locale so the grid is both scannable for on-site visitors and discoverable via image alt / meta SEO. With ~10 projects at launch, filter chips add UI cost without payoff.
- **Image-first project detail pages.** Big hero, short intro paragraph, gallery. Editorial writing deferred — plays to strengths (photography) and tolerates the owner's "not diligent" copy-update cadence.
- **Free-text category and locale per project.** No fixed enum. Each project can say "Whole-Home Historic Restoration" or "Outdoor Kitchen & Pergola" as its Cinzel eyebrow, and locale can be "Skaneateles lakefront" or "Fayetteville, NY" — owner's call.
- **Home page: featured tiles + one case study.** Inspired by sicora.com's rhythm but with tiles that point to specific projects (not categories). Case study block deep-dives one hand-picked project with a testimonial.
- **Gallery interaction: click-to-enlarge lightbox** with arrow-key / swipe / Esc / click-outside. ~60 lines of vanilla JS, no framework dependency.
- **Before/after: optional per project.** Schema supports an array of pairs. Rendered as a dedicated section only when present. No seed project uses it — added in Phase 5 when real before photos are loaded.

## Architecture

**Astro content collection** at `src/content/work/`, one markdown file per project. Body of the markdown is optional intro copy; frontmatter holds structured data. Astro's `defineCollection` + Zod validates at build.

**Routes:**
- `/work` — existing placeholder becomes the real index. Renders all projects as a 3-col grid of `ProjectCard`s, sorted by `order` ascending. Intro copy above the grid, `NavyBreak` CTA below.
- `/work/[slug]` — dynamic route via `getStaticPaths`. One page per project. Layout: `ProjectHero` → optional intro paragraph → `Gallery` → optional `BeforeAfter` → footer nav back to `/work`.
- `/` — home page gains two new sections: 3-up featured project tile grid (from `featured: true` entries) and one `FeaturedCaseStudy` block (from the single `caseStudy: true` entry).

**Unknown slug** → Astro's default 404 routes to the Phase 2.5 themed `404.astro`. No extra handling needed.

**Static assets** live at `public/work/<slug>/` (hero.jpg, 01.jpg, 02.jpg, …). No image optimization pipeline — raw JPEGs served directly. `@astrojs/image` deferred to Phase 5 unless content volume forces the issue earlier.

## Schema

Defined in `src/content/config.ts`. All fields Zod-validated.

```ts
const work = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),                    // required — nav, meta, card, detail hero
    category: z.string(),                 // required — free-text, Cinzel eyebrow
    locale: z.string(),                   // required — free-text, shown under title
    year: z.number().int(),               // required — detail meta row
    scope: z.string().optional(),         // optional — e.g. "1,800 sq ft · 6-month build"
    heroImage: z.string().regex(/^\/work\//),  // required — /work card + detail hero + home tile
    heroAlt: z.string(),                  // required — a11y + SEO
    intro: z.string().optional(),         // optional — overrides markdown body on detail page
    gallery: z.array(z.object({
      src: z.string().regex(/^\/work\//),
      alt: z.string(),
    })).min(1),                           // required — 4–12 typical
    beforeAfter: z.array(z.object({
      before: z.string().regex(/^\/work\//),
      after: z.string().regex(/^\/work\//),
      caption: z.string().optional(),
    })).optional(),
    testimonial: z.object({
      quote: z.string(),
      attribution: z.string(),
    }).optional(),                        // only used if caseStudy: true
    order: z.number().int(),              // required — /work grid sequence, lower = earlier
    featured: z.boolean().optional(),     // if true, shown in home page tile grid
    caseStudy: z.boolean().optional(),    // if true, shown as home case study — exactly 0 or 1 allowed
    metaDescription: z.string().optional(),  // SEO; falls back to intro / first sentence of body
  }),
});
```

**Build-time validation beyond Zod:**
- `caseStudy: true` uniqueness — scan collection, fail build with actionable message if >1.
- `featured: true` count — log warning (not fail) if outside [3, 6].
- Image path convention — Zod regex `/^\/work\//` prevents pointing at `/placeholders/` by accident.

**Image paths stay in `public/`** (not `src/assets/`) so Astro serves them verbatim without bundling — matches the pattern already established for placeholder heroes.

## Components

All new components live in `src/components/`. All reuse existing palette tokens and the Lora/Cinzel/Inter type stack from Phase 2.5.

### New

1. **`ProjectCard.astro`** — square tile, used on both `/work` index and home featured grid. Props: `project` (CollectionEntry). Renders hero image with `aspect-ratio: 1`, Cinzel caps category overlay, Lora title, locale meta line. Entire card is a link. Hover: image zoom + gold underline.

2. **`WorkGrid.astro`** — the `/work` grid. Takes `projects` array, renders responsive grid (3 / 2 / 1 cols at desktop / tablet / mobile — matches existing `ThreeUpGrid` breakpoints). Sorts by `order` ascending.

3. **`ProjectHero.astro`** — full-bleed image hero for detail pages. Shares cream frosted overlay panel pattern with existing `Hero.astro` `variant="page"`, but replaces subtitle with a meta row: `category · locale · year · scope`.

4. **`Gallery.astro`** — lightbox gallery. Renders images in a 1-col (mobile) / 2-col masonry (desktop) layout. Click opens full-screen overlay with navy/cream chrome, arrow-key / swipe / Esc / click-outside to close. Vanilla JS, no framework island. Preloads next/prev images on open.

5. **`BeforeAfter.astro`** — conditional section, rendered only if `beforeAfter` array is present. Each pair: horizontal split on desktop (before left, after right), stacked on mobile. Small Cinzel "Before" / "After" caps labels. Optional caption below each pair. No slider — static comparison, simpler and ages better.

6. **`FeaturedCaseStudy.astro`** — home page deep-dive block. Takes the single `caseStudy: true` entry. Uses the existing `AsymmetricSplit` visual rhythm: large hero on one side, content column on the other with title + short intro + testimonial pullquote (Lora italic) + "See the full project →" link.

### Reused unchanged

`Hero` (for other pages), `Eyebrow`, `SectionHeader`, `AsymmetricSplit`, `ThreeUpGrid` (for wrapping the featured tiles on home), `NavyBreak`, `Footer`, `Nav`, `DefaultLayout`.

## Data flow

- `/work/index.astro`: `getCollection('work')` → sort by `order` → pass to `WorkGrid`.
- `/work/[slug].astro`: `getStaticPaths` enumerates the collection; page renders one entry via `ProjectHero` + content body / intro + `Gallery` + conditional `BeforeAfter`.
- `/index.astro`: `getCollection('work')` → filter `featured === true`, sort by `order`, take first 3 → render in a `ThreeUpGrid` of `ProjectCard`s. Separately: filter `caseStudy === true`, take `[0]`, render in `FeaturedCaseStudy`.
- All queries happen at build time; output is fully static.

## Seed content (Phase 3 ships with)

Three placeholder project files in `src/content/work/`:

| File | Title | category | locale | order | featured | caseStudy |
|---|---|---|---|---|---|---|
| `sample-kitchen-fayetteville.md` | Sample Kitchen Renovation | Kitchen & Butler's Pantry | Fayetteville, NY | 1 | ✓ | ✓ |
| `sample-bath-skaneateles.md` | Sample Primary Bath | Primary Bath & Dressing Room | Skaneateles lakefront | 2 | ✓ | — |
| `sample-wholehome-manlius.md` | Sample Whole-Home Renovation | Whole-Home Renovation | Village of Manlius | 3 | ✓ | — |

Each reuses a flat-color JPEG from `public/placeholders/` as hero + a 4-image gallery (gallery images can alias the same placeholder pool — real images load in Phase 5). Titles prefixed with "Sample" so nothing pretends to be real content. Case study entry gets a plausibly-worded stub testimonial.

This seed gets `/work` (3 cards), 3 detail pages, home featured strip (3 tiles), and home case study block all rendering end-to-end.

## Error handling

- **Zod validation failure** → build fails with the offending file path and field name (Astro default).
- **`caseStudy: true` on more than one project** → custom build-time check throws with both file paths in the error.
- **`featured: true` count outside [3, 6]** → build prints a warning with the current count; does not fail.
- **Missing image at a frontmatter path** → Astro already errors on broken asset references during build; no extra handling.
- **Unknown `/work/<slug>` URL at runtime** → Astro's built-in 404 → Phase 2.5 themed `404.astro`.

## Verification

`npm run build` must produce:
- `dist/work/index.html`
- `dist/work/sample-kitchen-fayetteville/index.html` (and 2 siblings)
- Updated `dist/index.html` with featured tiles + case study
- Updated sitemap including all 3 project URLs

Visual dev-server walkthrough (no automated tests — consistent with rest of the project):
- `/work` grid renders 3 cards in `order` sequence, each clickable to the correct detail page.
- `/work/sample-kitchen-fayetteville` shows hero + intro + 4-image gallery; clicking any gallery image opens the lightbox; arrow keys + Esc + click-outside work; mobile swipe works.
- `/work/bogus-slug` routes to themed 404.
- Home page shows 3 featured tiles above the existing asymmetric sections, and the case study block below; all links navigate correctly.
- Build output is clean (no warnings beyond the intentional featured-count log if triggered).

## Out of scope for Phase 3

- **TinaCMS wiring** — Phase 4.
- **Real photography / copy / testimonials** — Phase 5.
- **Image optimization pipeline** (`@astrojs/image`, responsive srcsets) — defer to Phase 5 unless content volume forces it.
- **Sicora's blog/resources section, newsletter signup, embedded video** — not requested.
- **Category filter chips or category archive pages** — explicitly rejected.
- **Before/after on seed projects** — schema supports it; seed data does not use it.
- **Draggable before/after slider** — rejected in favor of static side-by-side.

## Future-phase hooks this leaves open

- Schema fields (`scope`, `testimonial`, `beforeAfter`, `metaDescription`) give Phase 5 real content places to land without re-scaffolding.
- `order` field lets the owner re-sequence the grid without touching filenames or dates.
- `featured` and `caseStudy` flags are cheap for Phase 5 to re-point at real projects once they exist.
- TinaCMS schema in Phase 4 mirrors the Zod schema directly — a one-to-one mapping, no translation layer needed.
