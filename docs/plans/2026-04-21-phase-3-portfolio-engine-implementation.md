# Phase 3 — Portfolio Engine Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace the placeholder `/work` page with a real portfolio engine — content collection, index grid, per-project detail pages with lightbox galleries, home-page featured tiles + one case study block — seeded with 3 clearly-labeled placeholder projects.

**Architecture:** Astro content collection (`src/content/work/`) of markdown files with Zod-validated frontmatter. Static routes for `/work` (index) and dynamic `/work/[slug]` (detail) generated at build time via `getStaticPaths`. Six new components; home page gains two new sections. No image pipeline, no test framework — consistent with rest of the project.

**Tech Stack:** Astro 6.1.7, Zod (bundled with Astro content collections), Lora / Cinzel / Inter via Google Fonts, markdown frontmatter, vanilla JS for lightbox.

**Design doc:** `docs/plans/2026-04-21-phase-3-portfolio-engine-design.md`

**Verification model:** This project has no test framework (consistent with Phase 2.5). Each task's "verify" step uses some combination of: `npm run build` succeeds, dev-server visual inspection, Zod schema rejecting bad input. Astro's schema validation serves as the test-like discipline for the data layer.

---

## Task 1: Scaffold the content collection + Zod schema

**Files:**
- Create: `src/content/config.ts`
- Create: `src/content/work/.gitkeep` (empty, just so the directory lands in git)

**Step 1: Create the schema file**

Create `src/content/config.ts`:

```ts
import { defineCollection, z } from "astro:content";

const workImage = z.string().regex(/^\/work\//, {
  message: "Image path must start with /work/<slug>/ — copy placeholders into public/work/<slug>/ if needed.",
});

const work = defineCollection({
  type: "content",
  schema: z.object({
    title: z.string(),
    category: z.string(),
    locale: z.string(),
    year: z.number().int(),
    scope: z.string().optional(),
    heroImage: workImage,
    heroAlt: z.string(),
    intro: z.string().optional(),
    gallery: z.array(z.object({
      src: workImage,
      alt: z.string(),
    })).min(1),
    beforeAfter: z.array(z.object({
      before: workImage,
      beforeAlt: z.string(),
      after: workImage,
      afterAlt: z.string(),
      caption: z.string().optional(),
    })).optional(),
    testimonial: z.object({
      quote: z.string(),
      attribution: z.string(),
    }).optional(),
    order: z.number().int(),
    featured: z.boolean().optional(),
    caseStudy: z.boolean().optional(),
    metaDescription: z.string().optional(),
  }),
});

export const collections = { work };
```

**Step 2: Create the empty collection directory**

```bash
mkdir -p src/content/work
touch src/content/work/.gitkeep
```

**Step 3: Run build to confirm Astro picks up the collection**

```bash
npm run build
```

Expected: build succeeds. Astro logs something like `Synced types for 1 content collection`. No project files yet, so no project validation runs.

**Step 4: Commit**

```bash
git add src/content/config.ts src/content/work/.gitkeep
git commit -m "feat(work): scaffold work content collection with Zod schema"
```

---

## Task 2: Seed 3 placeholder projects (images + markdown)

Copy existing flat-color placeholder JPEGs into per-project folders so the `/^\/work\//` path convention holds from day one. Real photography replaces these in-place in Phase 5.

**Files:**
- Create: `public/work/sample-kitchen-fayetteville/hero.jpg` (copy of `public/placeholders/p1.jpg`)
- Create: `public/work/sample-kitchen-fayetteville/01.jpg` through `04.jpg` (copies of 4 placeholders)
- Create: `public/work/sample-bath-skaneateles/hero.jpg` + `01.jpg`–`04.jpg`
- Create: `public/work/sample-wholehome-manlius/hero.jpg` + `01.jpg`–`04.jpg`
- Create: `src/content/work/sample-kitchen-fayetteville.md`
- Create: `src/content/work/sample-bath-skaneateles.md`
- Create: `src/content/work/sample-wholehome-manlius.md`

**Step 1: Copy placeholder images into per-project folders**

```bash
mkdir -p public/work/sample-kitchen-fayetteville public/work/sample-bath-skaneateles public/work/sample-wholehome-manlius

# sample-kitchen-fayetteville
cp public/placeholders/p1.jpg          public/work/sample-kitchen-fayetteville/hero.jpg
cp public/placeholders/hero-about.jpg  public/work/sample-kitchen-fayetteville/01.jpg
cp public/placeholders/hero-process.jpg public/work/sample-kitchen-fayetteville/02.jpg
cp public/placeholders/hero-contact.jpg public/work/sample-kitchen-fayetteville/03.jpg
cp public/placeholders/about.jpg       public/work/sample-kitchen-fayetteville/04.jpg

# sample-bath-skaneateles
cp public/placeholders/p2.jpg      public/work/sample-bath-skaneateles/hero.jpg
cp public/placeholders/phase1.jpg  public/work/sample-bath-skaneateles/01.jpg
cp public/placeholders/phase2.jpg  public/work/sample-bath-skaneateles/02.jpg
cp public/placeholders/phase3.jpg  public/work/sample-bath-skaneateles/03.jpg
cp public/placeholders/hero-work.jpg public/work/sample-bath-skaneateles/04.jpg

# sample-wholehome-manlius
cp public/placeholders/p3.jpg     public/work/sample-wholehome-manlius/hero.jpg
cp public/placeholders/hero.jpg   public/work/sample-wholehome-manlius/01.jpg
cp public/placeholders/about.jpg  public/work/sample-wholehome-manlius/02.jpg
cp public/placeholders/phase1.jpg public/work/sample-wholehome-manlius/03.jpg
cp public/placeholders/phase2.jpg public/work/sample-wholehome-manlius/04.jpg
```

**Step 2: Write `src/content/work/sample-kitchen-fayetteville.md`**

```markdown
---
title: "Sample Kitchen Renovation"
category: "Kitchen & Butler's Pantry"
locale: "Fayetteville, NY"
year: 2024
scope: "Placeholder — 1,800 sq ft interior, 4-month build"
heroImage: /work/sample-kitchen-fayetteville/hero.jpg
heroAlt: "Placeholder hero image — sample kitchen renovation"
intro: "Placeholder intro copy for Phase 3 verification. Real project narrative loads in Phase 5."
gallery:
  - src: /work/sample-kitchen-fayetteville/01.jpg
    alt: "Placeholder gallery image one"
  - src: /work/sample-kitchen-fayetteville/02.jpg
    alt: "Placeholder gallery image two"
  - src: /work/sample-kitchen-fayetteville/03.jpg
    alt: "Placeholder gallery image three"
  - src: /work/sample-kitchen-fayetteville/04.jpg
    alt: "Placeholder gallery image four"
testimonial:
  quote: "Placeholder testimonial copy. Real client quote loads in Phase 5 when this project is published."
  attribution: "Sample Client, Fayetteville, NY"
order: 1
featured: true
caseStudy: true
metaDescription: "Sample kitchen renovation in Fayetteville, NY — placeholder entry for Phase 3 portfolio engine."
---
```

**Step 3: Write `src/content/work/sample-bath-skaneateles.md`**

```markdown
---
title: "Sample Primary Bath"
category: "Primary Bath & Dressing Room"
locale: "Skaneateles lakefront"
year: 2024
scope: "Placeholder — 320 sq ft, 10-week build"
heroImage: /work/sample-bath-skaneateles/hero.jpg
heroAlt: "Placeholder hero image — sample primary bath"
intro: "Placeholder intro copy. Real project narrative loads in Phase 5."
gallery:
  - src: /work/sample-bath-skaneateles/01.jpg
    alt: "Placeholder gallery image one"
  - src: /work/sample-bath-skaneateles/02.jpg
    alt: "Placeholder gallery image two"
  - src: /work/sample-bath-skaneateles/03.jpg
    alt: "Placeholder gallery image three"
  - src: /work/sample-bath-skaneateles/04.jpg
    alt: "Placeholder gallery image four"
order: 2
featured: true
metaDescription: "Sample primary bath renovation, Skaneateles — placeholder entry for Phase 3 portfolio engine."
---
```

**Step 4: Write `src/content/work/sample-wholehome-manlius.md`**

```markdown
---
title: "Sample Whole-Home Renovation"
category: "Whole-Home Renovation"
locale: "Village of Manlius"
year: 2023
scope: "Placeholder — 3,400 sq ft, 9-month build"
heroImage: /work/sample-wholehome-manlius/hero.jpg
heroAlt: "Placeholder hero image — sample whole-home renovation"
intro: "Placeholder intro copy. Real project narrative loads in Phase 5."
gallery:
  - src: /work/sample-wholehome-manlius/01.jpg
    alt: "Placeholder gallery image one"
  - src: /work/sample-wholehome-manlius/02.jpg
    alt: "Placeholder gallery image two"
  - src: /work/sample-wholehome-manlius/03.jpg
    alt: "Placeholder gallery image three"
  - src: /work/sample-wholehome-manlius/04.jpg
    alt: "Placeholder gallery image four"
order: 3
featured: true
metaDescription: "Sample whole-home renovation, Manlius — placeholder entry for Phase 3 portfolio engine."
---
```

**Step 5: Confirm Zod validates all three**

```bash
npm run build
```

Expected: build succeeds. Astro prints `Synced types for 1 content collection`. No pages consume the collection yet, so nothing else changes in `dist/`.

**Step 6: Confirm Zod actually rejects bad data** (sanity check the schema works)

Temporarily remove the `year` field from one file, run `npm run build`, confirm it fails with a Zod error mentioning `year`. Then restore the field and re-run to confirm it builds clean.

```bash
# brief edit: remove `year: 2024` line from sample-kitchen-fayetteville.md
npm run build
# expected: FAIL with Zod error mentioning "year" / "Required"
# restore the line
npm run build
# expected: PASS
```

**Step 7: Commit**

```bash
git add public/work/ src/content/work/
git commit -m "feat(work): seed 3 placeholder projects with duplicated placeholder imagery"
```

---

## Task 3: Build `ProjectCard.astro`

The square tile with overlay, used on both `/work` index and home featured grid.

**Files:**
- Create: `src/components/ProjectCard.astro`

**Step 1: Write the component**

```astro
---
import type { CollectionEntry } from "astro:content";

interface Props {
  project: CollectionEntry<"work">;
}

const { project } = Astro.props;
const { title, category, locale, heroImage, heroAlt } = project.data;
const href = `/work/${project.slug}/`;
---
<a class="project-card" href={href} aria-label={`${title} — ${locale}`}>
  <figure class="project-card__media">
    <img src={heroImage} alt={heroAlt} loading="lazy" />
    <div class="project-card__overlay">
      <span class="project-card__eyebrow">{category}</span>
      <h3 class="project-card__title">{title}</h3>
      <span class="project-card__locale">{locale}</span>
    </div>
  </figure>
</a>

<style>
.project-card {
  display: block;
  position: relative;
  text-decoration: none;
  color: var(--color-cream);
  overflow: hidden;
}
.project-card__media {
  margin: 0;
  aspect-ratio: 1 / 1;
  overflow: hidden;
  position: relative;
}
.project-card__media img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
  transition: transform 600ms var(--ease-out);
}
.project-card:hover .project-card__media img {
  transform: scale(1.04);
}
.project-card__overlay {
  position: absolute;
  inset: auto 0 0 0;
  padding: var(--sp-4);
  background: linear-gradient(to top, rgba(30, 42, 58, 0.7) 0%, rgba(30, 42, 58, 0) 100%);
  display: flex;
  flex-direction: column;
  gap: var(--sp-1);
}
.project-card__eyebrow {
  font-family: var(--font-display-label);
  font-size: var(--fs-xs);
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: var(--color-gold);
}
.project-card__title {
  font-family: var(--font-display);
  font-size: var(--fs-xl);
  font-weight: 500;
  margin: 0;
  line-height: 1.15;
}
.project-card__locale {
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  color: var(--color-cream);
  opacity: 0.85;
}
</style>
```

**Step 2: Verify it imports cleanly**

No direct render yet. Confirm Astro build still passes:

```bash
npm run build
```

Expected: build succeeds. No visible change in output (nothing imports the component yet).

**Step 3: Commit**

```bash
git add src/components/ProjectCard.astro
git commit -m "feat(work): ProjectCard component with square tile + overlay"
```

---

## Task 4: Build `WorkGrid.astro` and rewire `/work`

**Files:**
- Create: `src/components/WorkGrid.astro`
- Modify: `src/pages/work.astro` (replace placeholder content with real grid)

**Step 1: Write `WorkGrid.astro`**

```astro
---
import type { CollectionEntry } from "astro:content";
import ProjectCard from "./ProjectCard.astro";

interface Props {
  projects: CollectionEntry<"work">[];
}

const { projects } = Astro.props;
const sorted = [...projects].sort((a, b) => a.data.order - b.data.order);
---
<section class="work-grid">
  <div class="container">
    <ul class="work-grid__list">
      {sorted.map(project => (
        <li class="work-grid__item">
          <ProjectCard project={project} />
        </li>
      ))}
    </ul>
  </div>
</section>

<style>
.work-grid { padding: var(--sp-section) 0; }
.work-grid__list {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: var(--sp-4);
  list-style: none;
  padding: 0;
  margin: 0;
}
.work-grid__item { display: block; }

@media (max-width: 1100px) {
  .work-grid__list { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 700px) {
  .work-grid__list { grid-template-columns: 1fr; }
}
</style>
```

**Step 2: Rewrite `src/pages/work.astro` to use the real collection**

```astro
---
import { getCollection } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import CenteredText from "../components/CenteredText.astro";
import WorkGrid from "../components/WorkGrid.astro";
import NavyBreak from "../components/NavyBreak.astro";

const projects = await getCollection("work");
---
<DefaultLayout title="Work — Hence Co.">
  <Hero
    variant="page"
    eyebrow="Selected Work"
    title="Selected work."
    subtitle="Renovations, additions, and whole-home rebuilds across Central New York."
    image="/placeholders/hero-work.jpg"
  />

  <CenteredText>
    <p>A small, intentional portfolio — every project a collaboration between client, designer, and builder.</p>
  </CenteredText>

  <WorkGrid projects={projects} />

  <NavyBreak
    title="Begin a Project"
    cta={{ href: "/contact/", label: "Begin a Project" }}
  />
</DefaultLayout>
```

**Step 3: Build and visually verify**

```bash
npm run build
npm run dev
```

Visit `http://localhost:4321/work/`. Expected: 3 cards rendering in order (kitchen, bath, whole-home), each clickable but currently 404ing (detail routes come in Task 8). Desktop shows 3 columns; narrow the window to confirm responsive breakpoints.

**Step 4: Commit**

```bash
git add src/components/WorkGrid.astro src/pages/work.astro
git commit -m "feat(work): WorkGrid + /work index wired to content collection"
```

---

## Task 5: Build `ProjectHero.astro`

The full-bleed hero for detail pages — like `Hero.astro variant="page"` but with a meta row (`category · locale · year · scope`) instead of a subtitle.

**Files:**
- Create: `src/components/ProjectHero.astro`

**Step 1: Read existing Hero.astro as reference**

```bash
# reference only, do not modify Hero.astro
cat src/components/Hero.astro
```

Mirror its frosted-cream overlay pattern and height, but swap the content inside the panel.

**Step 2: Write `ProjectHero.astro`**

```astro
---
interface Props {
  title: string;
  category: string;
  locale: string;
  year: number;
  scope?: string;
  image: string;
  imageAlt: string;
}

const { title, category, locale, year, scope, image, imageAlt } = Astro.props;
const metaParts = [locale, String(year)];
if (scope) metaParts.push(scope);
---
<section class="project-hero">
  <div class="project-hero__image">
    <img src={image} alt={imageAlt} fetchpriority="high" />
  </div>
  <div class="project-hero__panel">
    <span class="project-hero__eyebrow">{category}</span>
    <h1 class="project-hero__title">{title}</h1>
    <p class="project-hero__meta">{metaParts.join(" · ")}</p>
  </div>
</section>

<style>
.project-hero {
  position: relative;
  height: 60vh;
  min-height: 420px;
  overflow: hidden;
}
.project-hero__image { position: absolute; inset: 0; }
.project-hero__image img {
  width: 100%; height: 100%; object-fit: cover; display: block;
}
.project-hero__panel {
  position: absolute;
  left: clamp(var(--sp-4), 8vw, 120px);
  bottom: clamp(var(--sp-4), 6vw, 64px);
  max-width: 560px;
  padding: var(--sp-5) var(--sp-5);
  background: rgba(246, 243, 236, 0.92);
  -webkit-backdrop-filter: blur(8px);
  backdrop-filter: blur(8px);
  display: flex;
  flex-direction: column;
  gap: var(--sp-2);
}
.project-hero__eyebrow {
  font-family: var(--font-display-label);
  font-size: var(--fs-xs);
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: var(--color-gold);
}
.project-hero__title {
  font-family: var(--font-display);
  font-size: var(--fs-3xl);
  font-weight: 500;
  line-height: 1.1;
  color: var(--color-ink);
  margin: 0;
}
.project-hero__meta {
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  color: var(--color-ink-muted);
  margin: 0;
}

@media (max-width: 700px) {
  .project-hero__panel {
    left: var(--sp-3);
    right: var(--sp-3);
    bottom: var(--sp-3);
    padding: var(--sp-4);
  }
}
</style>
```

**Step 3: Verify build still passes**

```bash
npm run build
```

**Step 4: Commit**

```bash
git add src/components/ProjectHero.astro
git commit -m "feat(work): ProjectHero with meta row for detail pages"
```

---

## Task 6: Build `Gallery.astro` with lightbox

**Files:**
- Create: `src/components/Gallery.astro`

**Step 1: Write the component**

```astro
---
interface Image {
  src: string;
  alt: string;
}

interface Props {
  images: Image[];
}

const { images } = Astro.props;
---
<section class="gallery">
  <div class="container">
    <ul class="gallery__grid">
      {images.map((img, i) => (
        <li class="gallery__item">
          <button class="gallery__thumb" type="button" data-gallery-index={i}>
            <img src={img.src} alt={img.alt} loading="lazy" />
          </button>
        </li>
      ))}
    </ul>
  </div>
</section>

<div class="lightbox" data-lightbox hidden aria-hidden="true" role="dialog" aria-modal="true" aria-label="Project gallery viewer">
  <button class="lightbox__close" type="button" data-lightbox-close aria-label="Close gallery">&times;</button>
  <button class="lightbox__nav lightbox__nav--prev" type="button" data-lightbox-prev aria-label="Previous image">&larr;</button>
  <figure class="lightbox__figure">
    <img class="lightbox__image" data-lightbox-image alt="" />
    <figcaption class="lightbox__caption" data-lightbox-caption></figcaption>
  </figure>
  <button class="lightbox__nav lightbox__nav--next" type="button" data-lightbox-next aria-label="Next image">&rarr;</button>
</div>

<script define:vars={{ images }}>
  const overlay = document.querySelector("[data-lightbox]");
  const imgEl = overlay.querySelector("[data-lightbox-image]");
  const capEl = overlay.querySelector("[data-lightbox-caption]");
  const thumbs = document.querySelectorAll("[data-gallery-index]");
  let current = 0;
  let touchStartX = 0;

  function show(i) {
    current = (i + images.length) % images.length;
    imgEl.src = images[current].src;
    imgEl.alt = images[current].alt;
    capEl.textContent = images[current].alt;
  }
  function open(i) {
    show(i);
    overlay.hidden = false;
    overlay.setAttribute("aria-hidden", "false");
    document.body.style.overflow = "hidden";
  }
  function close() {
    overlay.hidden = true;
    overlay.setAttribute("aria-hidden", "true");
    document.body.style.overflow = "";
  }

  thumbs.forEach(btn => {
    btn.addEventListener("click", () => open(Number(btn.dataset.galleryIndex)));
  });
  overlay.querySelector("[data-lightbox-close]").addEventListener("click", close);
  overlay.querySelector("[data-lightbox-prev]").addEventListener("click", () => show(current - 1));
  overlay.querySelector("[data-lightbox-next]").addEventListener("click", () => show(current + 1));
  overlay.addEventListener("click", e => {
    if (e.target === overlay) close();
  });
  document.addEventListener("keydown", e => {
    if (overlay.hidden) return;
    if (e.key === "Escape") close();
    if (e.key === "ArrowLeft") show(current - 1);
    if (e.key === "ArrowRight") show(current + 1);
  });
  overlay.addEventListener("touchstart", e => { touchStartX = e.changedTouches[0].screenX; }, { passive: true });
  overlay.addEventListener("touchend", e => {
    const dx = e.changedTouches[0].screenX - touchStartX;
    if (Math.abs(dx) > 40) show(current + (dx < 0 ? 1 : -1));
  });
</script>

<style>
.gallery { padding: var(--sp-section) 0; background: var(--color-cream); }
.gallery__grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: var(--sp-3);
  list-style: none;
  padding: 0;
  margin: 0;
}
.gallery__item { display: block; }
.gallery__thumb {
  all: unset;
  display: block;
  cursor: zoom-in;
  width: 100%;
  overflow: hidden;
}
.gallery__thumb img {
  width: 100%;
  height: auto;
  display: block;
  transition: transform 500ms var(--ease-out);
}
.gallery__thumb:hover img { transform: scale(1.03); }
.gallery__thumb:focus-visible { outline: 2px solid var(--color-gold); outline-offset: 4px; }

@media (max-width: 700px) {
  .gallery__grid { grid-template-columns: 1fr; }
}

.lightbox {
  position: fixed;
  inset: 0;
  background: rgba(30, 42, 58, 0.96);
  z-index: 100;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: var(--sp-4);
}
.lightbox[hidden] { display: none; }
.lightbox__figure {
  margin: 0;
  max-width: min(1400px, 92vw);
  max-height: 88vh;
  display: flex;
  flex-direction: column;
  gap: var(--sp-2);
  align-items: center;
}
.lightbox__image {
  max-width: 100%;
  max-height: 82vh;
  object-fit: contain;
  display: block;
}
.lightbox__caption {
  color: var(--color-cream);
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  opacity: 0.85;
  text-align: center;
}
.lightbox__close, .lightbox__nav {
  all: unset;
  position: absolute;
  color: var(--color-cream);
  font-size: 2rem;
  cursor: pointer;
  padding: var(--sp-2) var(--sp-3);
  line-height: 1;
}
.lightbox__close { top: var(--sp-3); right: var(--sp-3); font-size: 2.5rem; }
.lightbox__nav--prev { left: var(--sp-3); top: 50%; transform: translateY(-50%); }
.lightbox__nav--next { right: var(--sp-3); top: 50%; transform: translateY(-50%); }
.lightbox__close:hover, .lightbox__nav:hover { color: var(--color-gold); }
.lightbox__close:focus-visible, .lightbox__nav:focus-visible {
  outline: 2px solid var(--color-gold);
  outline-offset: 2px;
}
</style>
```

**Step 2: Build to verify no errors**

```bash
npm run build
```

Lightbox interaction is verified in Task 8 once the detail page is wired up.

**Step 3: Commit**

```bash
git add src/components/Gallery.astro
git commit -m "feat(work): Gallery component with vanilla-JS lightbox"
```

---

## Task 7: Build `BeforeAfter.astro`

Conditional section, rendered only when a project has a `beforeAfter` array. Seed projects don't use it, but the component ships ready for Phase 5.

**Files:**
- Create: `src/components/BeforeAfter.astro`

**Step 1: Write the component**

```astro
---
interface Pair {
  before: string;
  beforeAlt: string;
  after: string;
  afterAlt: string;
  caption?: string;
}

interface Props {
  pairs: Pair[];
}

const { pairs } = Astro.props;
---
<section class="before-after">
  <div class="container">
    <h2 class="before-after__heading">Before &amp; After</h2>
    <ul class="before-after__list">
      {pairs.map(pair => (
        <li class="before-after__pair">
          <figure class="before-after__side">
            <span class="before-after__label">Before</span>
            <img src={pair.before} alt={pair.beforeAlt} loading="lazy" />
          </figure>
          <figure class="before-after__side">
            <span class="before-after__label">After</span>
            <img src={pair.after} alt={pair.afterAlt} loading="lazy" />
          </figure>
          {pair.caption && <p class="before-after__caption">{pair.caption}</p>}
        </li>
      ))}
    </ul>
  </div>
</section>

<style>
.before-after { padding: var(--sp-section) 0; background: var(--color-cream); }
.before-after__heading {
  font-family: var(--font-display);
  font-size: var(--fs-2xl);
  font-weight: 500;
  text-align: center;
  margin: 0 0 var(--sp-5);
}
.before-after__list { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: var(--sp-6); }
.before-after__pair {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: var(--sp-3);
}
.before-after__side { margin: 0; display: flex; flex-direction: column; gap: var(--sp-1); }
.before-after__side img { width: 100%; height: auto; display: block; }
.before-after__label {
  font-family: var(--font-display-label);
  font-size: var(--fs-xs);
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: var(--color-gold);
}
.before-after__caption {
  grid-column: 1 / -1;
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  color: var(--color-ink-muted);
  text-align: center;
  margin: var(--sp-2) 0 0;
}

@media (max-width: 700px) {
  .before-after__pair { grid-template-columns: 1fr; }
}
</style>
```

**Step 2: Build**

```bash
npm run build
```

**Step 3: Commit**

```bash
git add src/components/BeforeAfter.astro
git commit -m "feat(work): BeforeAfter component for optional pair comparisons"
```

---

## Task 8: Build `/work/[slug].astro` dynamic detail route

**Files:**
- Create: `src/pages/work/[slug].astro`

**Step 1: Write the route**

```astro
---
import { getCollection, type CollectionEntry } from "astro:content";
import DefaultLayout from "../../layouts/DefaultLayout.astro";
import ProjectHero from "../../components/ProjectHero.astro";
import CenteredText from "../../components/CenteredText.astro";
import Gallery from "../../components/Gallery.astro";
import BeforeAfter from "../../components/BeforeAfter.astro";
import NavyBreak from "../../components/NavyBreak.astro";

export async function getStaticPaths() {
  const projects = await getCollection("work");
  return projects.map(project => ({
    params: { slug: project.slug },
    props: { project },
  }));
}

interface Props { project: CollectionEntry<"work"> }
const { project } = Astro.props;
const { Content } = await project.render();
const d = project.data;
---
<DefaultLayout title={`${d.title} — Hence Co.`} description={d.metaDescription ?? d.intro}>
  <ProjectHero
    title={d.title}
    category={d.category}
    locale={d.locale}
    year={d.year}
    scope={d.scope}
    image={d.heroImage}
    imageAlt={d.heroAlt}
  />

  {d.intro && (
    <CenteredText>
      <p>{d.intro}</p>
    </CenteredText>
  )}

  {!d.intro && (
    <CenteredText>
      <Content />
    </CenteredText>
  )}

  <Gallery images={d.gallery} />

  {d.beforeAfter && d.beforeAfter.length > 0 && <BeforeAfter pairs={d.beforeAfter} />}

  <NavyBreak
    eyebrow="Next Steps"
    title="Begin a project of your own."
    cta={{ href: "/contact/", label: "Begin a Project" }}
  />
</DefaultLayout>
```

**Step 2: Build and verify 3 detail pages are generated**

```bash
npm run build
ls dist/work/
```

Expected directories in `dist/work/`: `index.html` (the `/work` index), `sample-kitchen-fayetteville/`, `sample-bath-skaneateles/`, `sample-wholehome-manlius/`, each containing an `index.html`.

**Step 3: Dev-server walkthrough**

```bash
npm run dev
```

Visit:
- `/work/sample-kitchen-fayetteville/` — hero with "Kitchen & Butler's Pantry" eyebrow renders; intro paragraph shows; 4 gallery tiles render in 2-col grid; click any gallery tile → lightbox opens; arrow keys / next/prev buttons / Esc / click-outside / mobile swipe all work; scrolling below shows NavyBreak CTA.
- `/work/bogus-slug/` — should route to themed 404.

**Step 4: Commit**

```bash
git add src/pages/work/
git commit -m "feat(work): dynamic [slug] detail route with hero, gallery, lightbox"
```

---

## Task 9: Build `FeaturedCaseStudy.astro`

Home-page deep-dive block. Built on top of the existing `AsymmetricSplit` visual rhythm but with a testimonial pullquote.

**Files:**
- Create: `src/components/FeaturedCaseStudy.astro`

**Step 1: Write the component**

```astro
---
import type { CollectionEntry } from "astro:content";

interface Props {
  project: CollectionEntry<"work">;
}

const { project } = Astro.props;
const d = project.data;
const href = `/work/${project.slug}/`;
---
<section class="case-study">
  <div class="case-study__image">
    <img src={d.heroImage} alt={d.heroAlt} loading="lazy" />
  </div>
  <div class="case-study__content">
    <span class="case-study__eyebrow">Featured Project</span>
    <h2 class="case-study__title">{d.title}</h2>
    <p class="case-study__meta">{d.category} · {d.locale}</p>
    {d.intro && <p class="case-study__intro">{d.intro}</p>}
    {d.testimonial && (
      <blockquote class="case-study__quote">
        <p>&ldquo;{d.testimonial.quote}&rdquo;</p>
        <cite>— {d.testimonial.attribution}</cite>
      </blockquote>
    )}
    <a class="case-study__cta" href={href}>See the full project <span aria-hidden="true">&rarr;</span></a>
  </div>
</section>

<style>
.case-study {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: var(--sp-6);
  padding: var(--sp-section) clamp(var(--sp-4), 8vw, 120px);
  background: var(--color-cream);
  align-items: center;
}
.case-study__image { aspect-ratio: 4 / 5; overflow: hidden; }
.case-study__image img { width: 100%; height: 100%; object-fit: cover; display: block; }
.case-study__content { display: flex; flex-direction: column; gap: var(--sp-3); max-width: 520px; }
.case-study__eyebrow {
  font-family: var(--font-display-label);
  font-size: var(--fs-xs);
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: var(--color-gold);
}
.case-study__title {
  font-family: var(--font-display);
  font-size: var(--fs-2xl);
  font-weight: 500;
  line-height: 1.15;
  margin: 0;
  color: var(--color-ink);
}
.case-study__meta {
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  color: var(--color-ink-muted);
  margin: 0;
}
.case-study__intro {
  font-family: var(--font-body);
  font-size: var(--fs-base);
  color: var(--color-ink);
  line-height: 1.7;
  margin: 0;
}
.case-study__quote {
  margin: 0;
  padding: var(--sp-3) 0 var(--sp-3) var(--sp-3);
  border-left: 2px solid var(--color-gold);
  font-family: var(--font-display);
  font-style: italic;
  font-size: var(--fs-lg);
  color: var(--color-ink);
  line-height: 1.5;
}
.case-study__quote cite {
  display: block;
  margin-top: var(--sp-2);
  font-family: var(--font-body);
  font-style: normal;
  font-size: var(--fs-sm);
  color: var(--color-ink-muted);
}
.case-study__cta {
  font-family: var(--font-display-label);
  font-size: var(--fs-sm);
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--color-gold);
  text-decoration: none;
  margin-top: var(--sp-2);
}
.case-study__cta:hover { text-decoration: underline; }

@media (max-width: 900px) {
  .case-study { grid-template-columns: 1fr; gap: var(--sp-4); }
}
</style>
```

**Step 2: Build**

```bash
npm run build
```

**Step 3: Commit**

```bash
git add src/components/FeaturedCaseStudy.astro
git commit -m "feat(work): FeaturedCaseStudy component for home-page deep-dive"
```

---

## Task 10: Update home page with featured tiles + case study

Replaces the existing hand-wired `featured` array in `src/pages/index.astro` with a real `getCollection` query, swaps the current ThreeUpGrid for a `ProjectCard` grid, and adds the case-study block below.

**Files:**
- Modify: `src/pages/index.astro`

**Step 1: Rewrite the home page**

```astro
---
import { getCollection } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import AsymmetricSplit from "../components/AsymmetricSplit.astro";
import ThreeUpGrid from "../components/ThreeUpGrid.astro";
import ProjectCard from "../components/ProjectCard.astro";
import FeaturedCaseStudy from "../components/FeaturedCaseStudy.astro";
import Eyebrow from "../components/Eyebrow.astro";
import NavyBreak from "../components/NavyBreak.astro";

const all = await getCollection("work");
const featured = all
  .filter(p => p.data.featured)
  .sort((a, b) => a.data.order - b.data.order)
  .slice(0, 3);

const caseStudyMatches = all.filter(p => p.data.caseStudy);
if (caseStudyMatches.length > 1) {
  throw new Error(
    `Multiple projects have caseStudy: true — only one allowed. Found: ${caseStudyMatches.map(p => p.slug).join(", ")}`
  );
}
const caseStudy = caseStudyMatches[0];

if (featured.length < 3 || featured.length > 6) {
  console.warn(`[build] featured: true count is ${featured.length}; target is 3\u20136.`);
}

const phases = [
  { title: "01 \u00b7 Concept", body: "We start with listening \u2014 your routines, your constraints, the feel you want.", href: "/process" },
  { title: "02 \u00b7 Preconstruction", body: "Drawings, selections, and a detailed budget you can trust before we break ground.", href: "/process" },
  { title: "03 \u00b7 Construction", body: "One team, one schedule, one point of accountability from demo through punch list.", href: "/process" },
];
---
<DefaultLayout title="Hence Co. — Design Build, Since 1998">
  <Hero
    variant="home"
    eyebrow="Design / Build / Renew"
    title="Design-build for homes in Central New York."
    subtitle="Thoughtful renovations and additions, delivered under one roof — since 1998."
    image="/placeholders/hero.jpg"
    cta={{ href: "/contact", label: "Start a Project" }}
  />

  <section class="featured-strip">
    <div class="container">
      <header class="featured-strip__head">
        <Eyebrow>Selected Work</Eyebrow>
        <h2 class="featured-strip__title">Recent projects.</h2>
      </header>
      <ul class="featured-strip__grid">
        {featured.map(project => (
          <li><ProjectCard project={project} /></li>
        ))}
      </ul>
      <p class="featured-strip__more">
        <a href="/work/">See all work &rarr;</a>
      </p>
    </div>
  </section>

  {caseStudy && <FeaturedCaseStudy project={caseStudy} />}

  <ThreeUpGrid eyebrow="Our Process" title="How we work." items={phases} />

  <AsymmetricSplit
    eyebrow="About"
    title="A family of builders, since 1998."
    image="/placeholders/about.jpg"
    imageAlt=""
    cta={{ href: "/about", label: "More about us" }}
  >
    <p>For nearly three decades we've helped Central New York families shape homes around how they actually live. Design and build under one roof means fewer surprises, cleaner decisions, and a single team accountable from the first sketch to the last coat of paint.</p>
  </AsymmetricSplit>

  <NavyBreak
    eyebrow="Begin"
    title="Ready to start a project?"
    cta={{ href: "/contact", label: "Begin a Project" }}
  />
</DefaultLayout>

<style>
.featured-strip { padding: var(--sp-section) 0; background: var(--color-cream); }
.featured-strip__head { margin-bottom: var(--sp-5); }
.featured-strip__title {
  margin: var(--sp-2) 0 0;
  font-family: var(--font-display);
  font-size: var(--fs-2xl);
  font-weight: 500;
}
.featured-strip__grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: var(--sp-4);
  list-style: none;
  padding: 0;
  margin: 0;
}
.featured-strip__more { margin: var(--sp-5) 0 0; text-align: right; }
.featured-strip__more a {
  font-family: var(--font-display-label);
  font-size: var(--fs-sm);
  letter-spacing: 0.16em;
  text-transform: uppercase;
  color: var(--color-gold);
  text-decoration: none;
}
.featured-strip__more a:hover { text-decoration: underline; }

@media (max-width: 1100px) {
  .featured-strip__grid { grid-template-columns: repeat(2, 1fr); }
}
@media (max-width: 700px) {
  .featured-strip__grid { grid-template-columns: 1fr; }
}
</style>
```

**Step 2: Build and visually verify**

```bash
npm run build
npm run dev
```

Visit `/`. Expected:
- Hero (unchanged)
- "Selected Work" eyebrow + "Recent projects." title, then 3 square project tiles (kitchen, bath, whole-home) with overlay captions; "See all work →" link at right
- `FeaturedCaseStudy` block (kitchen, the only `caseStudy: true`) — split layout, testimonial pullquote, "See the full project →" link
- Process ThreeUpGrid (unchanged)
- About AsymmetricSplit (unchanged)
- NavyBreak CTA (unchanged)

Click through each tile to confirm navigation lands on the right detail page.

**Step 3: Commit**

```bash
git add src/pages/index.astro
git commit -m "feat(home): featured project tiles + case study block from content collection"
```

---

## Task 11: Verify build-time validations catch bad data

Quick regression check that the enforcement actually works. No new code — just verify the guards from Task 2 (Zod) and Task 10 (caseStudy uniqueness + featured count warning).

**Step 1: Test caseStudy uniqueness guard**

Temporarily set `caseStudy: true` on `sample-bath-skaneateles.md`.

```bash
npm run build
```

Expected: build FAILS with "Multiple projects have caseStudy: true — only one allowed. Found: sample-bath-skaneateles, sample-kitchen-fayetteville" (order may vary).

Revert the change. Rebuild. Expected: PASS.

**Step 2: Test featured count warning**

Temporarily set `featured: false` on two of the three seed projects.

```bash
npm run build
```

Expected: build SUCCEEDS, with `[build] featured: true count is 1; target is 3–6.` in the logs.

Revert. Rebuild. Expected: PASS with no warning.

**Step 3: Test Zod image-path regex**

Temporarily change one `gallery` entry `src` to `/placeholders/about.jpg`.

```bash
npm run build
```

Expected: build FAILS with a Zod error mentioning "Image path must start with /work/".

Revert. Rebuild. Expected: PASS.

**Step 4: No commit** — this task is pure verification, no code changes.

---

## Task 12: Final end-to-end verification

**Step 1: Clean build**

```bash
rm -rf dist
npm run build
```

Expected output: clean build, no warnings, no errors. Verify `dist/` contains:
- `dist/index.html`
- `dist/work/index.html`
- `dist/work/sample-kitchen-fayetteville/index.html`
- `dist/work/sample-bath-skaneateles/index.html`
- `dist/work/sample-wholehome-manlius/index.html`
- `dist/sitemap-index.xml` and `dist/sitemap-0.xml` including all 3 `/work/<slug>/` URLs

```bash
grep -c "sample-kitchen-fayetteville" dist/sitemap-0.xml
```

Expected: `1` (confirms sitemap includes project URL).

**Step 2: Dev-server walkthrough checklist**

```bash
npm run dev
```

Walk through these routes and confirm each:

- `/` — hero, featured tiles (3), case study block, process, about, CTA, footer all render correctly. Mobile viewport (375px) stacks properly.
- `/work/` — hero, intro, 3-card grid in order, CTA, footer. Tablet viewport (800px) shows 2 cols. Mobile shows 1 col.
- `/work/sample-kitchen-fayetteville/` — hero with meta row, intro, gallery (4 tiles, 2 cols desktop / 1 col mobile), no before-after block (seed doesn't use it), NavyBreak.
- `/work/sample-kitchen-fayetteville/` lightbox — click gallery tile opens overlay; arrow-left / arrow-right cycles with wrap-around; Esc closes; click-outside closes; close button works; swipe on mobile viewport emulator works.
- `/work/sample-bath-skaneateles/` — similar shape, no intro paragraph if frontmatter `intro` is used; no case-study-only testimonial field (this project doesn't have one).
- `/work/bogus-slug/` — themed 404 page from Phase 2.5.
- Nav + footer unchanged across all routes.

**Step 3: No commit** — final verification task.

**Step 4: Update progress memory**

Update `C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\memory\redesign-2026-progress.md` to reflect Phase 3 complete. Add Phase 3 outcomes to the "Status" block and update "Next phases" to start at Phase 4 (TinaCMS). Add any new polish items discovered during verification.

---

## Summary of commits at end of Phase 3

Expected 9 commits on the feature branch (plus the design doc commit already landed as `2cb1ada`):

1. `feat(work): scaffold work content collection with Zod schema`
2. `feat(work): seed 3 placeholder projects with duplicated placeholder imagery`
3. `feat(work): ProjectCard component with square tile + overlay`
4. `feat(work): WorkGrid + /work index wired to content collection`
5. `feat(work): ProjectHero with meta row for detail pages`
6. `feat(work): Gallery component with vanilla-JS lightbox`
7. `feat(work): BeforeAfter component for optional pair comparisons`
8. `feat(work): dynamic [slug] detail route with hero, gallery, lightbox`
9. `feat(work): FeaturedCaseStudy component for home-page deep-dive`
10. `feat(home): featured project tiles + case study block from content collection`

## Open questions flagged for mid-implementation review

- **Case-study block background.** Currently cream like the rest of the home page. If visual separation feels weak once rendered, swap to navy — fits the `NavyBreak` rhythm.
- **Gallery masonry vs uniform grid.** Plan uses uniform 2-col with natural image heights. If mixed image aspect ratios look ragged with real photography in Phase 5, revisit with CSS columns or a masonry library.
- **Lightbox preload.** Script loads images on-demand. If gallery feels sluggish on slow connections, add next-image preload in Phase 5 polish.
- **Image optimization.** Placeholders are tiny flat-color JPEGs so no pipeline is needed now. Once real photography lands in Phase 5, `@astrojs/image` or a similar responsive-image solution should be added to avoid shipping multi-MB JPEGs.
