# Visual Pivot Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Pivot the Hence Co. site from its current Fraunces/Inter system on cream+navy+gold to an editorial sicora-inspired feel — Lora display + Cinzel small-caps labels, centered-logo split nav, full-bleed photo heroes with frosted overlay panels, and a new first-class Relocating page — while keeping the navy + antique-gold palette that matches the new logo.

**Architecture:** Astro 6.1 static site. CSS custom properties drive tokens. Page-level Astro pages compose reusable section components. Minimal JS — one reveal-on-scroll script. No build-time CSS framework; all styles are component-scoped or global utility classes.

**Tech Stack:** Astro 6.1.7, Node 22+, CSS custom properties, Google Fonts (Lora, Cinzel, Inter), `@astrojs/sitemap`.

**Reference:** See [2026-04-21-visual-pivot-design.md](./2026-04-21-visual-pivot-design.md) for full design spec.

**State note:** `src/styles/tokens.css` already has the correct base palette (cream `#F6F3EC`, navy `#1E2A3A`, gold `#B89968`). What's changing: typography, nav shape, hero pattern, and the section-component library.

---

## Task 1: Update design tokens (fonts + label scale + spacing)

**Files:**
- Modify: `src/styles/tokens.css`

**Step 1: Replace the Typography and Spacing blocks in tokens.css**

Edit `src/styles/tokens.css` — change the `--font-display` to Lora, add `--font-label` for Cinzel, add label sizing/tracking vars and section-padding vars.

Replace the `/* Typography */` block with:

```css
  /* Typography */
  --font-display: "Lora", Georgia, serif;
  --font-label: "Cinzel", "Trajan Pro", serif;
  --font-body: "Inter", system-ui, -apple-system, sans-serif;

  --fs-xs: 0.8125rem;   /* 13 */
  --fs-sm: 0.9375rem;   /* 15 */
  --fs-base: 1.0625rem; /* 17 */
  --fs-md: 1.25rem;     /* 20 */
  --fs-lg: 1.75rem;     /* 28 */
  --fs-xl: 2.5rem;      /* 40 */
  --fs-2xl: 3.75rem;    /* 60 */
  --fs-3xl: 5rem;       /* 80 */

  --fs-label: 0.8125rem;  /* 13 — Cinzel small-caps */
  --tracking-label: 0.12em;

  --lh-tight: 1.05;
  --lh-snug: 1.25;
  --lh-normal: 1.55;
```

And add a section-padding block before the `/* Motion */` line:

```css
  /* Section rhythm */
  --sp-section: 8rem;    /* 128px default vertical section padding */
  --sp-section-lg: 10rem; /* 160px for generous breathing */
```

**Step 2: Verify the file parses**

Run: `npm run build`
Expected: build succeeds (tokens.css is imported by global.css; a syntax error would fail the build).

**Step 3: Commit**

```bash
git add src/styles/tokens.css
git commit -m "refactor(tokens): Lora display + Cinzel label + section padding"
```

---

## Task 2: Add Google Fonts to BaseLayout

**Files:**
- Modify: `src/layouts/BaseLayout.astro`

**Step 1: Read the current `<head>` to find where stylesheets go**

Run: `grep -n "stylesheet\|fonts.googleapis\|<link" src/layouts/BaseLayout.astro`

**Step 2: Add Google Fonts preconnect + link**

Inside the `<head>` (before the global.css import), add:

```html
<link rel="preconnect" href="https://fonts.googleapis.com" />
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
<link
  href="https://fonts.googleapis.com/css2?family=Lora:wght@400;500;600&family=Cinzel:wght@400;500;600&family=Inter:wght@300;400;500;600&display=swap"
  rel="stylesheet"
/>
```

**Step 3: Start dev server and confirm fonts load**

Run: `npm run dev`
Open `http://localhost:4321/` in a browser. DevTools → Network → filter `font`. Expected: `Lora`, `Cinzel`, `Inter` woff2 files load.

Stop dev server: Ctrl-C.

**Step 4: Commit**

```bash
git add src/layouts/BaseLayout.astro
git commit -m "feat(fonts): load Lora + Cinzel from Google Fonts"
```

---

## Task 3: Global styles — eyebrow utility + button rework

**Files:**
- Modify: `src/styles/global.css`

**Step 1: Add eyebrow utility + update button to use Cinzel**

In `src/styles/global.css`, find the `/* Buttons */` block. Replace the existing `.btn` rule with:

```css
.btn {
  display: inline-block;
  padding: 0.875rem 1.75rem;
  font-family: var(--font-label);
  font-size: var(--fs-label);
  font-weight: 500;
  letter-spacing: var(--tracking-label);
  text-transform: uppercase;
  transition: background var(--dur-fast) var(--ease-out),
              color var(--dur-fast) var(--ease-out),
              border-color var(--dur-fast) var(--ease-out);
}
```

Below the existing `.btn--ghost:hover` rule, add the eyebrow utility:

```css
/* Eyebrow — small-caps Cinzel label, gold */
.eyebrow {
  display: inline-block;
  font-family: var(--font-label);
  font-size: var(--fs-label);
  font-weight: 500;
  letter-spacing: var(--tracking-label);
  text-transform: uppercase;
  color: var(--color-gold);
  margin: 0;
}
.eyebrow--ink { color: var(--color-ink); }
.eyebrow--inverse { color: var(--color-text-inverse); }
```

Also update the `h1, h2, h3` block to use weight 500 and slightly more generous tracking:

```css
h1, h2, h3 {
  font-family: var(--font-display);
  font-weight: 500;
  line-height: var(--lh-tight);
  color: var(--color-ink);
  letter-spacing: -0.005em;
}
```

**Step 2: Build to verify no syntax errors**

Run: `npm run build`
Expected: build succeeds.

**Step 3: Commit**

```bash
git add src/styles/global.css
git commit -m "feat(styles): eyebrow utility + Cinzel-based button labels"
```

---

## Task 4: Create Eyebrow component

**Files:**
- Create: `src/components/Eyebrow.astro`

**Step 1: Write the component**

```astro
---
interface Props {
  tone?: "gold" | "ink" | "inverse";
  as?: "p" | "span" | "div";
}
const { tone = "gold", as: Tag = "p" } = Astro.props;
const cls = tone === "gold" ? "eyebrow" : `eyebrow eyebrow--${tone}`;
---
<Tag class={cls}><slot /></Tag>
```

**Step 2: Commit**

```bash
git add src/components/Eyebrow.astro
git commit -m "feat(components): Eyebrow small-caps label component"
```

---

## Task 5: Create SectionHeader component

**Files:**
- Create: `src/components/SectionHeader.astro`

**Step 1: Write the component**

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Props {
  eyebrow?: string;
  title: string;
  lead?: string;
  align?: "left" | "center";
  tone?: "gold" | "ink" | "inverse";
}
const { eyebrow, title, lead, align = "left", tone = "gold" } = Astro.props;
---
<header class:list={["section-header", `section-header--${align}`]}>
  {eyebrow && <Eyebrow tone={tone}>{eyebrow}</Eyebrow>}
  <h2 class="section-header__title">{title}</h2>
  {lead && <p class="section-header__lead">{lead}</p>}
</header>

<style>
.section-header { max-width: 760px; }
.section-header--center { margin-inline: auto; text-align: center; }
.section-header__title { margin-top: var(--sp-2); }
.section-header__lead {
  margin-top: var(--sp-3);
  font-size: var(--fs-md);
  color: var(--color-ink-muted);
  max-width: 56ch;
}
.section-header--center .section-header__lead { margin-inline: auto; }
</style>
```

**Step 2: Commit**

```bash
git add src/components/SectionHeader.astro
git commit -m "feat(components): SectionHeader with eyebrow+title+lead"
```

---

## Task 6: Create AsymmetricSplit component

**Files:**
- Create: `src/components/AsymmetricSplit.astro`

**Step 1: Write the component**

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Props {
  eyebrow?: string;
  title: string;
  image: string;
  imageAlt: string;
  imageSide?: "left" | "right";
  cta?: { href: string; label: string };
}
const { eyebrow, title, image, imageAlt, imageSide = "left", cta } = Astro.props;
---
<section class:list={["asplit", `asplit--image-${imageSide}`]}>
  <div class="container asplit__grid">
    <figure class="asplit__media">
      <img src={image} alt={imageAlt} loading="lazy" />
    </figure>
    <div class="asplit__body">
      {eyebrow && <Eyebrow>{eyebrow}</Eyebrow>}
      <h2 class="asplit__title">{title}</h2>
      <div class="asplit__prose"><slot /></div>
      {cta && <a href={cta.href} class="btn btn--ghost asplit__cta">{cta.label}</a>}
    </div>
  </div>
</section>

<style>
.asplit { padding: var(--sp-section) 0; }
.asplit__grid {
  display: grid;
  grid-template-columns: repeat(12, 1fr);
  gap: var(--sp-5);
  align-items: center;
}
.asplit__media { grid-column: span 6; }
.asplit__media img {
  width: 100%; height: auto; display: block;
  aspect-ratio: 4 / 5; object-fit: cover;
}
.asplit__body { grid-column: 8 / span 5; }
.asplit--image-right .asplit__media { grid-column: 7 / span 6; order: 2; }
.asplit--image-right .asplit__body { grid-column: 1 / span 5; }
.asplit__title { margin-top: var(--sp-2); font-size: var(--fs-2xl); }
.asplit__prose { margin-top: var(--sp-3); font-size: var(--fs-md); color: var(--color-ink-muted); }
.asplit__prose p + p { margin-top: var(--sp-3); }
.asplit__cta { margin-top: var(--sp-4); }

@media (max-width: 768px) {
  .asplit__grid { grid-template-columns: 1fr; gap: var(--sp-4); }
  .asplit__media,
  .asplit--image-right .asplit__media,
  .asplit__body,
  .asplit--image-right .asplit__body { grid-column: 1; order: 0; }
  .asplit__title { font-size: var(--fs-xl); }
}
</style>
```

**Step 2: Commit**

```bash
git add src/components/AsymmetricSplit.astro
git commit -m "feat(components): AsymmetricSplit image+text section"
```

---

## Task 7: Create ThreeUpGrid component

**Files:**
- Create: `src/components/ThreeUpGrid.astro`

**Step 1: Write the component**

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Item {
  title: string;
  body?: string;
  href?: string;
  image?: string;
  imageAlt?: string;
}
interface Props {
  eyebrow?: string;
  title?: string;
  items: Item[];
}
const { eyebrow, title, items } = Astro.props;
---
<section class="three-up">
  <div class="container">
    {(eyebrow || title) && (
      <header class="three-up__head">
        {eyebrow && <Eyebrow>{eyebrow}</Eyebrow>}
        {title && <h2 class="three-up__title">{title}</h2>}
      </header>
    )}
    <ul class="three-up__grid">
      {items.map(item => (
        <li class="three-up__card">
          {item.image && (
            <figure class="three-up__media">
              <img src={item.image} alt={item.imageAlt ?? ""} loading="lazy" />
            </figure>
          )}
          <h3 class="three-up__card-title">
            {item.href ? <a href={item.href}>{item.title}</a> : item.title}
          </h3>
          {item.body && <p class="three-up__body">{item.body}</p>}
        </li>
      ))}
    </ul>
  </div>
</section>

<style>
.three-up { padding: var(--sp-section) 0; }
.three-up__head { margin-bottom: var(--sp-5); }
.three-up__title { margin-top: var(--sp-2); font-size: var(--fs-2xl); }
.three-up__grid {
  display: grid; grid-template-columns: repeat(3, 1fr);
  gap: var(--sp-4); list-style: none; padding: 0;
}
.three-up__card { display: flex; flex-direction: column; gap: var(--sp-2); }
.three-up__media img {
  width: 100%; aspect-ratio: 4 / 5; object-fit: cover; display: block;
}
.three-up__card-title { font-size: var(--fs-lg); margin-top: var(--sp-2); }
.three-up__card-title a { color: inherit; transition: color var(--dur-fast) var(--ease-out); }
.three-up__card-title a:hover { color: var(--color-gold); }
.three-up__body { color: var(--color-ink-muted); font-size: var(--fs-base); }

@media (max-width: 900px) {
  .three-up__grid { grid-template-columns: 1fr; gap: var(--sp-5); }
}
</style>
```

**Step 2: Commit**

```bash
git add src/components/ThreeUpGrid.astro
git commit -m "feat(components): ThreeUpGrid gallery section"
```

---

## Task 8: Create CenteredText component

**Files:**
- Create: `src/components/CenteredText.astro`

**Step 1: Write the component**

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Props {
  eyebrow?: string;
  title?: string;
}
const { eyebrow, title } = Astro.props;
---
<section class="ctext">
  <div class="container container--narrow ctext__inner">
    {eyebrow && <Eyebrow>{eyebrow}</Eyebrow>}
    {title && <h2 class="ctext__title">{title}</h2>}
    <div class="ctext__prose"><slot /></div>
  </div>
</section>

<style>
.ctext { padding: var(--sp-section) 0; }
.ctext__inner { text-align: center; }
.ctext__title { margin-top: var(--sp-2); font-size: var(--fs-2xl); }
.ctext__prose {
  margin-top: var(--sp-4);
  font-size: var(--fs-md);
  color: var(--color-ink-muted);
  max-width: 56ch; margin-inline: auto;
}
.ctext__prose p + p { margin-top: var(--sp-3); }
</style>
```

**Step 2: Commit**

```bash
git add src/components/CenteredText.astro
git commit -m "feat(components): CenteredText quiet manifesto section"
```

---

## Task 9: Create NavyBreak component

**Files:**
- Create: `src/components/NavyBreak.astro`

**Step 1: Write the component**

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Props {
  eyebrow?: string;
  title: string;
  cta?: { href: string; label: string };
}
const { eyebrow, title, cta } = Astro.props;
---
<section class="navy-break">
  <div class="container container--narrow navy-break__inner">
    {eyebrow && <Eyebrow tone="inverse">{eyebrow}</Eyebrow>}
    <h2 class="navy-break__title">{title}</h2>
    <div class="navy-break__body"><slot /></div>
    {cta && <a href={cta.href} class="btn navy-break__cta">{cta.label}</a>}
  </div>
</section>

<style>
.navy-break {
  background: var(--color-ink);
  color: var(--color-text-inverse);
  padding: var(--sp-section-lg) 0;
}
.navy-break__inner { text-align: center; }
.navy-break__title {
  color: var(--color-text-inverse);
  margin-top: var(--sp-2);
  font-size: var(--fs-2xl);
}
.navy-break__body {
  margin-top: var(--sp-3);
  font-size: var(--fs-md);
  color: color-mix(in srgb, var(--color-text-inverse) 78%, transparent);
  max-width: 56ch; margin-inline: auto;
}
.navy-break__cta {
  margin-top: var(--sp-5);
  border: 1px solid var(--color-gold);
  color: var(--color-gold);
}
.navy-break__cta:hover {
  background: var(--color-gold);
  color: var(--color-ink);
}
</style>
```

**Step 2: Commit**

```bash
git add src/components/NavyBreak.astro
git commit -m "feat(components): NavyBreak dark contrast section"
```

---

## Task 10: Create FullBleedQuote component

**Files:**
- Create: `src/components/FullBleedQuote.astro`

**Step 1: Write the component**

```astro
---
interface Props {
  image: string;
  imageAlt?: string;
  attribution?: string;
}
const { image, imageAlt = "", attribution } = Astro.props;
---
<section class="fbq" style={`--fbq-image: url('${image}');`}>
  <img src={image} alt={imageAlt} class="fbq__img" loading="lazy" />
  <div class="container fbq__inner">
    <blockquote class="fbq__quote"><slot /></blockquote>
    {attribution && <p class="fbq__attr">{attribution}</p>}
  </div>
</section>

<style>
.fbq {
  position: relative;
  min-height: 70vh;
  display: flex; align-items: center;
  color: var(--color-text-inverse);
  padding: var(--sp-section) 0;
  overflow: hidden;
}
.fbq::before {
  content: "";
  position: absolute; inset: 0;
  background: var(--fbq-image) center/cover no-repeat;
  z-index: -2;
}
.fbq::after {
  content: "";
  position: absolute; inset: 0;
  background: rgba(30, 42, 58, 0.55);
  z-index: -1;
}
.fbq__img { display: none; }
.fbq__inner { max-width: 780px; }
.fbq__quote {
  font-family: var(--font-display);
  font-size: var(--fs-2xl);
  font-weight: 500;
  line-height: var(--lh-snug);
  color: var(--color-text-inverse);
}
.fbq__attr {
  margin-top: var(--sp-3);
  font-family: var(--font-label);
  font-size: var(--fs-label);
  letter-spacing: var(--tracking-label);
  text-transform: uppercase;
  color: var(--color-gold);
}

@media (max-width: 768px) {
  .fbq__quote { font-size: var(--fs-xl); }
}
</style>
```

**Step 2: Commit**

```bash
git add src/components/FullBleedQuote.astro
git commit -m "feat(components): FullBleedQuote pull-quote section"
```

---

## Task 11: Rework Hero.astro → dual-mode (page / home)

**Files:**
- Modify: `src/components/Hero.astro`

**Step 1: Replace the full file with frosted-panel hero**

Overwrite `src/components/Hero.astro` with:

```astro
---
import Eyebrow from "./Eyebrow.astro";
interface Props {
  eyebrow?: string;
  title: string;
  subtitle?: string;
  image?: string;
  imageAlt?: string;
  cta?: { href: string; label: string };
  variant?: "home" | "page";
}
const {
  eyebrow,
  title,
  subtitle,
  image = "/placeholders/hero.jpg",
  imageAlt = "",
  cta,
  variant = "page",
} = Astro.props;
---
<section class:list={["hero", `hero--${variant}`]}>
  <img src={image} alt={imageAlt} class="hero__img" />
  <div class="hero__panel reveal">
    {eyebrow && <Eyebrow>{eyebrow}</Eyebrow>}
    <h1 class="hero__title">{title}</h1>
    {subtitle && <p class="hero__subtitle">{subtitle}</p>}
    {cta && <a href={cta.href} class="btn btn--ghost hero__cta">{cta.label}</a>}
  </div>
</section>

<style>
.hero {
  position: relative;
  overflow: hidden;
  display: flex;
  align-items: center;
  color: var(--color-ink);
}
.hero--home { min-height: 92vh; }
.hero--page { min-height: 60vh; padding: var(--sp-7) 0; }

.hero__img {
  position: absolute; inset: 0;
  width: 100%; height: 100%;
  object-fit: cover;
  z-index: -1;
}
.hero__panel {
  position: relative;
  margin-inline: 8%;
  max-width: 640px;
  background: color-mix(in srgb, var(--color-bg) 88%, transparent);
  backdrop-filter: blur(6px);
  padding: var(--sp-5);
  border: 1px solid color-mix(in srgb, var(--color-ink) 6%, transparent);
}
.hero--home .hero__panel {
  margin-inline: 8% auto;  /* left-offset */
}
.hero__title {
  margin-top: var(--sp-2);
  font-size: var(--fs-2xl);
  color: var(--color-ink);
}
.hero--home .hero__title { font-size: var(--fs-3xl); }
.hero__subtitle {
  margin-top: var(--sp-3);
  font-size: var(--fs-md);
  color: var(--color-ink-muted);
}
.hero__cta { margin-top: var(--sp-4); }

@media (max-width: 768px) {
  .hero--home { min-height: 70vh; }
  .hero--page { min-height: 50vh; }
  .hero__panel { margin-inline: var(--sp-3); padding: var(--sp-4); }
  .hero--home .hero__title { font-size: var(--fs-xl); }
  .hero__title { font-size: var(--fs-lg); }
}
</style>
```

**Step 2: Build to verify**

Run: `npm run build`
Expected: build succeeds. Existing pages use `<Hero title="..." subtitle="..." />` which still works since those props remain optional-compatible.

**Step 3: Commit**

```bash
git add src/components/Hero.astro
git commit -m "feat(hero): frosted cream panel, home/page variants, eyebrow+CTA"
```

---

## Task 12: Rework Nav to centered-logo split layout

**Files:**
- Modify: `src/components/Nav.astro`

**Step 1: Overwrite Nav.astro**

Replace the entire file with:

```astro
---
const currentPath = Astro.url.pathname;
const leftLinks = [
  { href: "/work", label: "Work" },
  { href: "/process", label: "Process" },
  { href: "/relocating", label: "Relocating" },
];
const rightLinks = [
  { href: "/about", label: "About" },
  { href: "/contact", label: "Contact" },
];
---
<nav class="site-nav" data-open="false">
  <div class="site-nav__inner container">
    <ul class="site-nav__group site-nav__group--left">
      {leftLinks.map(link => (
        <li>
          <a
            href={link.href}
            class:list={["site-nav__link", { "is-current": currentPath === link.href }]}
          >{link.label}</a>
        </li>
      ))}
    </ul>

    <a href="/" class="site-nav__brand" aria-label="Hence Co. home">
      <img src="/logo.png" alt="Hence Co." width="180" height="56" />
    </a>

    <ul class="site-nav__group site-nav__group--right">
      {rightLinks.map(link => (
        <li>
          <a
            href={link.href}
            class:list={["site-nav__link", { "is-current": currentPath === link.href }]}
          >{link.label}</a>
        </li>
      ))}
      <li><a href="/contact" class="btn btn--primary site-nav__cta">Start a Project</a></li>
    </ul>

    <button class="site-nav__toggle" aria-label="Toggle menu" aria-expanded="false">
      <span></span><span></span><span></span>
    </button>
  </div>

  <div class="site-nav__drawer" aria-hidden="true">
    <ul class="site-nav__drawer-list">
      {[...leftLinks, ...rightLinks].map(link => (
        <li><a href={link.href} class="site-nav__drawer-link">{link.label}</a></li>
      ))}
    </ul>
    <a href="/contact" class="btn btn--primary site-nav__drawer-cta">Start a Project</a>
  </div>
</nav>

<style>
.site-nav {
  position: sticky; top: 0; z-index: 50;
  background: color-mix(in srgb, var(--color-bg) 92%, transparent);
  backdrop-filter: blur(8px);
  border-bottom: 1px solid transparent;
  transition: border-color var(--dur-fast) var(--ease-out);
}
.site-nav.is-scrolled { border-bottom-color: color-mix(in srgb, var(--color-ink) 8%, transparent); }
.site-nav__inner {
  display: grid;
  grid-template-columns: 1fr auto 1fr;
  align-items: center;
  gap: var(--sp-4);
  min-height: 88px;
}
.site-nav__group {
  display: flex; align-items: center; gap: var(--sp-4);
  list-style: none; margin: 0; padding: 0;
}
.site-nav__group--left { justify-content: flex-end; }
.site-nav__group--right { justify-content: flex-start; }
.site-nav__brand img {
  height: 56px; width: auto; display: block;
  transition: height var(--dur-fast) var(--ease-out);
}
.site-nav.is-scrolled .site-nav__brand img { height: 44px; }

.site-nav__link {
  font-family: var(--font-label);
  font-size: var(--fs-label);
  font-weight: 500;
  letter-spacing: var(--tracking-label);
  text-transform: uppercase;
  color: var(--color-ink);
  position: relative;
  padding: 0.25rem 0;
}
.site-nav__link::after {
  content: "";
  position: absolute; left: 0; right: 100%; bottom: 0;
  height: 1px; background: var(--color-gold);
  transition: right var(--dur-fast) var(--ease-out);
}
.site-nav__link:hover::after,
.site-nav__link.is-current::after { right: 0; }

.site-nav__cta { padding: 0.625rem 1.25rem; }
.site-nav__toggle { display: none; }
.site-nav__drawer { display: none; }

@media (max-width: 900px) {
  .site-nav__inner { grid-template-columns: 1fr auto 1fr; min-height: 72px; }
  .site-nav__group { display: none; }
  .site-nav__toggle {
    display: flex; flex-direction: column; gap: 4px;
    justify-self: end; background: none; border: 0; padding: 0.5rem;
  }
  .site-nav__toggle span {
    display: block; width: 22px; height: 2px; background: var(--color-ink);
  }
  .site-nav__brand img { height: 44px; }

  .site-nav__drawer {
    position: fixed; top: 72px; right: 0; bottom: 0;
    width: min(360px, 88vw);
    background: var(--color-bg);
    padding: var(--sp-5) var(--sp-4);
    transform: translateX(100%);
    transition: transform var(--dur-med) var(--ease-out);
    display: flex; flex-direction: column;
    border-left: 1px solid color-mix(in srgb, var(--color-ink) 8%, transparent);
  }
  .site-nav[data-open="true"] .site-nav__drawer { transform: none; }

  .site-nav__drawer-list {
    list-style: none; margin: 0; padding: 0;
    display: flex; flex-direction: column;
  }
  .site-nav__drawer-link {
    display: block; padding: var(--sp-2) 0;
    font-family: var(--font-label);
    font-size: var(--fs-md);
    letter-spacing: var(--tracking-label);
    text-transform: uppercase;
    color: var(--color-ink);
    border-bottom: 1px solid color-mix(in srgb, var(--color-gold) 30%, transparent);
  }
  .site-nav__drawer-cta { margin-top: auto; align-self: stretch; text-align: center; }
}
</style>

<script>
  const nav = document.querySelector<HTMLElement>(".site-nav");
  const toggle = nav?.querySelector<HTMLButtonElement>(".site-nav__toggle");
  toggle?.addEventListener("click", () => {
    const open = nav!.dataset.open === "true";
    nav!.dataset.open = String(!open);
    toggle.setAttribute("aria-expanded", String(!open));
    const drawer = nav!.querySelector<HTMLElement>(".site-nav__drawer");
    drawer?.setAttribute("aria-hidden", String(open));
  });

  const onScroll = () => {
    nav?.classList.toggle("is-scrolled", window.scrollY > 80);
  };
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();
</script>
```

**Step 2: Start dev server and smoke-test**

Run: `npm run dev`
Open `http://localhost:4321/`. Expected:
- Logo centered, Cinzel caps on either side
- Gold underline on hover, sticks on current page
- At scroll >80px: logo shrinks, bottom border appears
- Resize to <900px: drawer shows on hamburger tap

Stop dev server.

**Step 3: Commit**

```bash
git add src/components/Nav.astro
git commit -m "feat(nav): centered-logo split nav with Cinzel caps + gold hover"
```

---

## Task 13: Rework Footer

**Files:**
- Modify: `src/components/Footer.astro`

**Step 1: Read existing footer to preserve any content sections**

Run: `cat src/components/Footer.astro`

**Step 2: Rewrite with navy surface + gold accents + Cinzel labels**

Overwrite `src/components/Footer.astro` with:

```astro
---
const year = new Date().getFullYear();
const footerNav = [
  {
    label: "Explore",
    links: [
      { href: "/work", label: "Work" },
      { href: "/process", label: "Process" },
      { href: "/relocating", label: "Relocating" },
    ],
  },
  {
    label: "Studio",
    links: [
      { href: "/about", label: "About" },
      { href: "/contact", label: "Contact" },
    ],
  },
];
---
<footer class="site-footer">
  <div class="container site-footer__inner">
    <div class="site-footer__brand">
      <img src="/logo.png" alt="Hence Co." width="200" height="62" class="site-footer__logo" />
      <p class="site-footer__tagline">Design-build renovation in Central New York, since 1998.</p>
    </div>

    <nav class="site-footer__nav" aria-label="Footer">
      {footerNav.map(group => (
        <div class="site-footer__group">
          <p class="eyebrow eyebrow--inverse">{group.label}</p>
          <ul>
            {group.links.map(link => (
              <li><a href={link.href}>{link.label}</a></li>
            ))}
          </ul>
        </div>
      ))}
    </nav>
  </div>

  <div class="container site-footer__meta">
    <p>© {year} Hence Co. All rights reserved.</p>
    <p>DeWitt, NY</p>
  </div>
</footer>

<style>
.site-footer {
  background: var(--color-ink);
  color: var(--color-text-inverse);
  padding: var(--sp-7) 0 var(--sp-5);
}
.site-footer__inner {
  display: grid;
  grid-template-columns: 1.2fr 1fr;
  gap: var(--sp-6);
  padding-bottom: var(--sp-6);
  border-bottom: 1px solid color-mix(in srgb, var(--color-gold) 30%, transparent);
}
.site-footer__logo {
  height: 64px; width: auto;
  filter: invert(1) brightness(1.1);
}
.site-footer__tagline {
  margin-top: var(--sp-3);
  font-size: var(--fs-md);
  color: color-mix(in srgb, var(--color-text-inverse) 78%, transparent);
  max-width: 32ch;
}
.site-footer__nav {
  display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--sp-4);
}
.site-footer__group ul { list-style: none; margin: var(--sp-3) 0 0; padding: 0; }
.site-footer__group li { margin-top: var(--sp-1); }
.site-footer__group a {
  color: var(--color-text-inverse);
  font-size: var(--fs-sm);
  transition: color var(--dur-fast) var(--ease-out);
}
.site-footer__group a:hover { color: var(--color-gold); }

.site-footer__meta {
  display: flex; justify-content: space-between;
  margin-top: var(--sp-4);
  font-family: var(--font-label);
  font-size: var(--fs-xs);
  letter-spacing: var(--tracking-label);
  text-transform: uppercase;
  color: color-mix(in srgb, var(--color-text-inverse) 60%, transparent);
}

@media (max-width: 768px) {
  .site-footer__inner { grid-template-columns: 1fr; gap: var(--sp-5); }
  .site-footer__meta { flex-direction: column; gap: var(--sp-2); }
}
</style>
```

**Step 3: Build**

Run: `npm run build`
Expected: build succeeds.

**Step 4: Commit**

```bash
git add src/components/Footer.astro
git commit -m "feat(footer): navy surface with gold accents + Cinzel labels"
```

---

## Task 14: Rebuild index.astro home page

**Files:**
- Modify: `src/pages/index.astro`

**Step 1: Read existing index.astro**

Run: `cat src/pages/index.astro`

**Step 2: Rewrite the home page using the new components**

Replace the file's content with a composition of: `Hero` (home variant with CTA), `AsymmetricSplit` (intro), `ThreeUpGrid` (service cards or recent work), `CenteredText` (philosophy), `NavyBreak` (pre-footer CTA). Preserve existing copy from the original file — only change which components wrap it.

Example shape (adapt copy from original file; do not rewrite copy):

```astro
---
import BaseLayout from "../layouts/BaseLayout.astro";
import Hero from "../components/Hero.astro";
import AsymmetricSplit from "../components/AsymmetricSplit.astro";
import ThreeUpGrid from "../components/ThreeUpGrid.astro";
import CenteredText from "../components/CenteredText.astro";
import NavyBreak from "../components/NavyBreak.astro";
---
<BaseLayout title="Hence Co. — Design-Build in Central New York">
  <Hero
    variant="home"
    eyebrow="Design / Build / Renew"
    title="[KEEP ORIGINAL HERO TITLE]"
    subtitle="[KEEP ORIGINAL HERO SUBTITLE]"
    image="/placeholders/hero.jpg"
    cta={{ href: "/contact", label: "Start a Project" }}
  />

  <AsymmetricSplit
    eyebrow="Our Approach"
    title="[KEEP ORIGINAL]"
    image="/placeholders/about.jpg"
    imageAlt=""
    cta={{ href: "/process", label: "See Our Process" }}
  >
    <p>[KEEP ORIGINAL BODY]</p>
  </AsymmetricSplit>

  <ThreeUpGrid
    eyebrow="Featured Work"
    title="[KEEP ORIGINAL]"
    items={[
      { title: "[KEEP]", body: "[KEEP]", image: "/placeholders/work-1.jpg", href: "/work" },
      { title: "[KEEP]", body: "[KEEP]", image: "/placeholders/work-2.jpg", href: "/work" },
      { title: "[KEEP]", body: "[KEEP]", image: "/placeholders/work-3.jpg", href: "/work" },
    ]}
  />

  <CenteredText eyebrow="Philosophy" title="[KEEP ORIGINAL]">
    <p>[KEEP ORIGINAL]</p>
  </CenteredText>

  <NavyBreak
    eyebrow="Begin"
    title="[KEEP ORIGINAL CTA TITLE]"
    cta={{ href: "/contact", label: "Schedule a Consultation" }}
  >
    <p>[KEEP ORIGINAL]</p>
  </NavyBreak>
</BaseLayout>
```

Preserve the actual copy from the old file; only swap in the new structural components.

**Step 3: Start dev server and visually verify**

Run: `npm run dev`
Open `http://localhost:4321/`. Expected:
- Hero with frosted panel offset left
- Intro split section with image and eyebrow
- Three-up grid of work
- Quiet centered philosophy block
- Navy pre-footer CTA
- No layout explosions

Stop dev server.

**Step 4: Commit**

```bash
git add src/pages/index.astro
git commit -m "feat(home): rebuild index with new section patterns"
```

---

## Task 15: Rebuild about.astro

**Files:**
- Modify: `src/pages/about.astro`

**Step 1: Read existing content**
Run: `cat src/pages/about.astro`

**Step 2: Rewrite using: `Hero` (page variant) + `AsymmetricSplit` (founder story) + `ThreeUpGrid` (values, team) + `CenteredText` (mission) + `NavyBreak` (CTA).** Preserve the original copy.

**Step 3: Dev server check**
Run: `npm run dev` → open `/about` → visually verify → stop server.

**Step 4: Commit**

```bash
git add src/pages/about.astro
git commit -m "feat(about): rebuild with new section patterns"
```

---

## Task 16: Rebuild process.astro

**Files:**
- Modify: `src/pages/process.astro`

**Step 1: Read existing**
Run: `cat src/pages/process.astro`

**Step 2: Rewrite using `Hero` (page) + `ThreeUpGrid` (phases) + `AsymmetricSplit` + `FAQ` (keep existing FAQ component) + `NavyBreak`.** Preserve copy.

**Step 3: Dev server check** (`/process`). Stop server.

**Step 4: Commit**

```bash
git add src/pages/process.astro
git commit -m "feat(process): rebuild with new section patterns"
```

---

## Task 17: Rebuild work.astro (placeholder, reskinned)

**Files:**
- Modify: `src/pages/work.astro`

**Step 1:** Use `Hero` (page, cinematic mode — no panel, if desired later) + `CenteredText` placeholder explaining portfolio coming soon + `NavyBreak` CTA. Keep existing placeholder copy.

**Step 2: Dev server check** (`/work`). Stop server.

**Step 3: Commit**

```bash
git add src/pages/work.astro
git commit -m "feat(work): reskin placeholder with new section patterns"
```

---

## Task 18: Rebuild contact.astro

**Files:**
- Modify: `src/pages/contact.astro`

**Step 1:** Use `Hero` (page) + keep existing contact form intact (Formspree endpoint `mlgprkbg`) but restyle inputs to match the new palette — labels in Cinzel eyebrow style, inputs with `--color-paper` or `--color-stone` background, navy focus outlines.

**Step 2: Dev server check** (`/contact`) — submit test not required; just visually verify form layout.

**Step 3: Commit**

```bash
git add src/pages/contact.astro
git commit -m "feat(contact): reskin with new palette + Cinzel labels"
```

---

## Task 19: Rebuild 404.astro

**Files:**
- Modify: `src/pages/404.astro`

**Step 1:** Use a simplified `CenteredText` with eyebrow "404", a short Lora headline, body copy, and a button back to home.

**Step 2: Dev server check** — visit any nonexistent route (e.g. `/nope`).

**Step 3: Commit**

```bash
git add src/pages/404.astro
git commit -m "feat(404): reskin with centered quiet block"
```

---

## Task 20: Create the Relocating page

**Files:**
- Create: `src/pages/relocating.astro`

**Step 1: Write the page with placeholder copy**

```astro
---
import BaseLayout from "../layouts/BaseLayout.astro";
import Hero from "../components/Hero.astro";
import AsymmetricSplit from "../components/AsymmetricSplit.astro";
import ThreeUpGrid from "../components/ThreeUpGrid.astro";
import CenteredText from "../components/CenteredText.astro";
import NavyBreak from "../components/NavyBreak.astro";
---
<BaseLayout
  title="Relocating to Central NY — Hence Co."
  description="Renovation partnership for buyers relocating to the Syracuse and DeWitt area."
>
  <Hero
    variant="page"
    eyebrow="For Relocators"
    title="A partner on the ground — before you close."
    subtitle="Moving to Central New York and considering an older home? We can walk the property, scope renovations, and estimate before you're under contract."
    image="/placeholders/hero.jpg"
  />

  <CenteredText eyebrow="Why it matters" title="Buying a home you haven't lived in yet">
    <p>Central New York has beautiful older housing stock — and most of it needs thoughtful updates. Out-of-area buyers often discover the scope only after closing. We help you understand the renovation picture while you still have leverage.</p>
  </CenteredText>

  <AsymmetricSplit
    eyebrow="How we help"
    title="From walk-through to move-in ready"
    image="/placeholders/about.jpg"
    imageAlt=""
  >
    <p>Pre-purchase walk-throughs, scope-and-budget estimates, phased renovation plans, and turnkey project management. We coordinate with your realtor, inspector, and lender so the renovation picture is part of your buying decision — not an after-the-fact surprise.</p>
  </AsymmetricSplit>

  <ThreeUpGrid
    eyebrow="Common questions"
    title="What relocators ask us first"
    items={[
      { title: "Walk-through before closing", body: "We'll meet you (or your realtor) at the property, assess the shell and systems, and flag what we'd recommend renovating and when." },
      { title: "Phasing over time", body: "Not every project has to happen at once. We design renovations that can be phased — closing-month, six-month, year-two — so budget and life aren't overwhelmed." },
      { title: "Working remotely", body: "We communicate over video, shared docs, and site visits on your schedule. Most early conversations happen before you've packed a box." },
    ]}
  />

  <NavyBreak
    eyebrow="Start the conversation"
    title="Tell us about the house you're considering."
    cta={{ href: "/contact", label: "Schedule a Walk-Through" }}
  >
    <p>Send us the listing link and a few notes about timing — we'll be in touch within two business days.</p>
  </NavyBreak>
</BaseLayout>
```

**Step 2: Dev server check** — visit `/relocating`.

**Step 3: Commit**

```bash
git add src/pages/relocating.astro
git commit -m "feat(relocating): new first-class page for out-of-area buyers"
```

---

## Task 21: Logo swap

**Files:**
- Replace: `public/logo.png`

**Step 1: User action — save the new logo file to `public/logo.png`**

The new logo image was shared during the brainstorm. User must save the exact image file to `public/logo.png` in this worktree, replacing the existing one. (Claude cannot save an image pasted into the chat transcript to disk directly.)

If the user hasn't done so yet, pause the plan here and prompt them.

**Step 2: Verify the file was updated**

Run: `git status`
Expected: `public/logo.png` shown as modified.

**Step 3: Dev server check** — visit `/` and confirm the new logo shows in the nav and footer (footer uses `filter: invert(1)` to render it on navy).

**Step 4: Commit**

```bash
git add public/logo.png
git commit -m "chore(brand): update logo to new Hence Co. mark"
```

---

## Task 22: Color-match tokens to the new logo file (optional refinement)

**Files:**
- Modify: `src/styles/tokens.css` (only if eyedropper disagrees with current values)

**Step 1: Eyedropper the new logo**

Open `public/logo.png` in an image tool (Preview, VS Code image view + color picker). Sample:
- Cream background
- Navy stroke of the "H" mark
- Gold of "DESIGN BUILD" text

**Step 2: Compare to current tokens**

Current: `#F6F3EC` cream, `#1E2A3A` navy, `#B89968` gold.

If the logo values differ by more than a few RGB units, update the tokens. Otherwise skip this task.

**Step 3: If changed — rebuild and spot-check**

Run: `npm run build` then `npm run dev` → visually verify palette reads natural against the logo.

**Step 4: Commit (if changed)**

```bash
git add src/styles/tokens.css
git commit -m "refactor(tokens): color-match palette to confirmed logo"
```

---

## Task 23: Remove unused old components

**Files:**
- Delete (only if truly unused after rewrites): `src/components/CtaBand.astro`, `src/components/AboutTeaser.astro`, `src/components/FeaturedWork.astro`, `src/components/ProcessTeaser.astro`

**Step 1: Verify each is no longer imported anywhere**

For each file: `grep -rn "CtaBand\|AboutTeaser\|FeaturedWork\|ProcessTeaser" src/pages src/layouts src/components`

Expected: zero remaining imports (only the component files themselves appear). If any are still imported, skip deletion of that one.

**Step 2: Delete the unused files**

```bash
git rm src/components/CtaBand.astro src/components/AboutTeaser.astro src/components/FeaturedWork.astro src/components/ProcessTeaser.astro
```

(Adjust the command to only `rm` files confirmed unused.)

**Step 3: Build to verify nothing broke**

Run: `npm run build`
Expected: build succeeds.

**Step 4: Commit**

```bash
git commit -m "chore: remove legacy components superseded by new patterns"
```

---

## Task 24: Full verification pass

**Step 1: Production build clean**

Run: `npm run build`
Expected: 0 errors, 0 warnings.

**Step 2: Dev server — walk every page**

Run: `npm run dev`

Visit each of these and confirm: logo, nav (hover + current-page underline + sticky-on-scroll behavior), hero pattern, section rhythm, footer.
- `/`
- `/about`
- `/work`
- `/process`
- `/relocating`
- `/contact`
- `/nope` (404)

**Step 3: Mobile check**

Resize browser to 375px wide. On each page: hamburger drawer opens, sections stack cleanly, type scales down.

**Step 4: Lighthouse spot-check (optional)**

DevTools → Lighthouse → run on `/`. Aim for: Performance ≥ 90, Accessibility ≥ 95.

Stop dev server.

**Step 5: Final commit if any loose-end fixes were made**

```bash
git status
# If anything changed during verification:
git add -A
git commit -m "chore: verification-pass fixes"
```

---

## Summary of commits

By end of the plan, expect ~20+ commits on the branch, each narrowly scoped. The branch is ready to merge into `main` after verification.

## Deferred / future phases

- **Phase 3:** Portfolio engine — real project case studies driven by markdown content
- **Phase 4:** TinaCMS integration for owner self-service edits
- **Phase 5:** Real copy across all pages (especially Relocating) + real project photography swapped for `/placeholders/*`
- **Phase 6:** Launch — DNS, analytics, final QA
