# Hence Co. Redesign — Phase 1 & 2 Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Deliver a deployable Astro site with the new design system and four static pages (Home, Process, About, Contact). Portfolio, CMS, and launch handled in later plans.

**Architecture:** Astro 4.x static site. Design tokens as CSS custom properties. Layout/Nav/Footer as shared Astro components. Content authored inline in `.astro` pages for now (moved to content collections in Phase 3). Old hand-written site archived to `legacy/` for reference.

**Tech Stack:** Astro, vanilla CSS (design tokens), Google Fonts (Fraunces + Inter as starting point — can swap to licensed GT Sectra/Söhne later), Formspree for contact form, Cloudflare Pages or Netlify for hosting (deferred to launch phase).

**Reference:** See `docs/plans/2026-04-16-henceco-redesign-design.md` for the full design document.

---

## Preconditions

- Working directory: `C:\Users\jhenc\CCode`
- No existing git repo, no existing Node.js project — starting from scratch
- Existing hand-written HTML files (`index.html`, `about.html`, etc.) will be archived, not deleted

---

## Phase 1 — Foundation

### Task 1: Initialize git repository and archive old site

**Files:**
- Create: `.gitignore`
- Create: `legacy/` (directory, populated by move)

**Step 1: Initialize git**

Run: `cd /c/Users/jhenc/CCode && git init -b main`
Expected: `Initialized empty Git repository`

**Step 2: Create `.gitignore`**

Write to `.gitignore`:
```
node_modules/
dist/
.astro/
.env
.env.local
.DS_Store
Thumbs.db
*.log
.vscode/
.idea/
```

**Step 3: Archive old site**

Run (bash):
```bash
mkdir -p legacy
mv index.html about.html contact.html faqs.html portfolio.html process.html \
   kitchen-renovation.html residential-additions.html whole-home-renovation.html \
   styles.css app.js legacy/
mv parse_wf*.ps1 legacy/ 2>/dev/null || true
mv "s.name).join('" legacy/ 2>/dev/null || true
```
Keep at root: `logo.png`, `logo.jpg`, `logo.svg`, `exisitng logo.png`, `J.pdf`, `JHenceCo_Brand_Strategy_2026.docx` (reference materials).

**Step 4: Commit**

```bash
git add .gitignore legacy/
git commit -m "chore: archive legacy static site to legacy/"
```

**Step 5: Verify**

Run: `ls` — Expected: no `.html` files at root, `legacy/` directory exists with old files.

---

### Task 2: Scaffold Astro project at repo root

**Files:**
- Create: `package.json`, `astro.config.mjs`, `tsconfig.json`, `src/`, `public/`

**Step 1: Create Astro project (minimal template)**

Run: `npm create astro@latest . -- --template minimal --no-install --no-git --typescript strict --yes`
Expected: creates `package.json`, `astro.config.mjs`, `tsconfig.json`, `src/pages/index.astro`, `public/favicon.svg`.

If the above command conflicts with existing files (logo, pdf), resolve by answering to keep non-conflicting files. If it refuses to scaffold into a non-empty directory, scaffold into `./_astro_temp`, then move its contents to root and remove `_astro_temp`.

**Step 2: Install dependencies**

Run: `npm install`
Expected: creates `node_modules/` and `package-lock.json`, no errors.

**Step 3: Verify dev server starts**

Run: `npm run dev`
Expected: Astro reports `Local: http://localhost:4321/`. Visit it in a browser — default Astro page should render.

Kill the dev server (Ctrl+C) before continuing.

**Step 4: Verify production build works**

Run: `npm run build`
Expected: `dist/` directory created, no errors.

**Step 5: Commit**

```bash
git add package.json package-lock.json astro.config.mjs tsconfig.json src/ public/
git commit -m "feat: scaffold Astro project"
```

---

### Task 3: Define design tokens

**Files:**
- Create: `src/styles/tokens.css`
- Create: `src/styles/reset.css`
- Create: `src/styles/global.css`

**Step 1: Write `src/styles/tokens.css`**

```css
:root {
  /* Palette — derived from new Hence Co. logo */
  --color-ink: #1E2A3A;
  --color-ink-muted: #3A4556;
  --color-gold: #B89968;
  --color-bg: #F6F3EC;
  --color-stone: #E8E2D6;
  --color-text: #2E2E2E;
  --color-text-inverse: #F6F3EC;

  /* Typography */
  --font-display: "Fraunces", Georgia, serif;
  --font-body: "Inter", system-ui, -apple-system, sans-serif;

  --fs-xs: 0.8125rem;   /* 13 */
  --fs-sm: 0.9375rem;   /* 15 */
  --fs-base: 1.0625rem; /* 17 */
  --fs-md: 1.25rem;     /* 20 */
  --fs-lg: 1.75rem;     /* 28 */
  --fs-xl: 2.5rem;      /* 40 */
  --fs-2xl: 3.75rem;    /* 60 */
  --fs-3xl: 5rem;       /* 80 */

  --lh-tight: 1.1;
  --lh-snug: 1.25;
  --lh-normal: 1.55;

  /* Spacing — 8pt scale */
  --sp-1: 0.5rem;
  --sp-2: 1rem;
  --sp-3: 1.5rem;
  --sp-4: 2rem;
  --sp-5: 3rem;
  --sp-6: 4rem;
  --sp-7: 6rem;
  --sp-8: 8rem;

  /* Layout */
  --content-max: 1240px;
  --content-narrow: 780px;

  /* Motion */
  --ease-out: cubic-bezier(0.22, 1, 0.36, 1);
  --dur-fast: 180ms;
  --dur-med: 360ms;
  --dur-slow: 720ms;
}

@media (prefers-reduced-motion: reduce) {
  :root {
    --dur-fast: 0ms;
    --dur-med: 0ms;
    --dur-slow: 0ms;
  }
}
```

**Step 2: Write `src/styles/reset.css`**

Modern reset:
```css
*, *::before, *::after { box-sizing: border-box; }
* { margin: 0; }
html, body { height: 100%; }
body { -webkit-font-smoothing: antialiased; text-rendering: optimizeLegibility; }
img, picture, video, canvas, svg { display: block; max-width: 100%; }
input, button, textarea, select { font: inherit; color: inherit; }
p, h1, h2, h3, h4, h5, h6 { overflow-wrap: break-word; }
button { background: none; border: none; cursor: pointer; }
a { color: inherit; text-decoration: none; }
ul, ol { list-style: none; padding: 0; }
```

**Step 3: Write `src/styles/global.css`**

```css
@import "./reset.css";
@import "./tokens.css";

body {
  font-family: var(--font-body);
  font-size: var(--fs-base);
  line-height: var(--lh-normal);
  color: var(--color-text);
  background: var(--color-bg);
}

h1, h2, h3 {
  font-family: var(--font-display);
  font-weight: 400;
  line-height: var(--lh-tight);
  color: var(--color-ink);
  letter-spacing: -0.01em;
}

h1 { font-size: var(--fs-3xl); }
h2 { font-size: var(--fs-2xl); }
h3 { font-size: var(--fs-xl); }

p + p { margin-top: var(--sp-2); }

.container {
  max-width: var(--content-max);
  margin: 0 auto;
  padding-inline: var(--sp-3);
}
.container--narrow { max-width: var(--content-narrow); }

/* Accent rule */
.rule-gold {
  width: 48px;
  height: 2px;
  background: var(--color-gold);
  border: 0;
}

/* Buttons */
.btn {
  display: inline-block;
  padding: 0.875rem 1.75rem;
  font-family: var(--font-body);
  font-size: var(--fs-sm);
  letter-spacing: 0.08em;
  text-transform: uppercase;
  transition: background var(--dur-fast) var(--ease-out),
              color var(--dur-fast) var(--ease-out);
}
.btn--primary {
  background: var(--color-ink);
  color: var(--color-text-inverse);
}
.btn--primary:hover { background: var(--color-ink-muted); }
.btn--ghost {
  border: 1px solid var(--color-ink);
  color: var(--color-ink);
}
.btn--ghost:hover { background: var(--color-ink); color: var(--color-text-inverse); }

/* Reveal on scroll (progressive enhancement) */
.reveal {
  opacity: 0;
  transform: translateY(16px);
  transition: opacity var(--dur-slow) var(--ease-out),
              transform var(--dur-slow) var(--ease-out);
}
.reveal.is-visible {
  opacity: 1;
  transform: none;
}

@media (max-width: 768px) {
  :root {
    --fs-3xl: 3rem;
    --fs-2xl: 2.25rem;
    --fs-xl: 1.75rem;
  }
}
```

**Step 4: Verify build still passes**

Run: `npm run build`
Expected: build succeeds.

**Step 5: Commit**

```bash
git add src/styles/
git commit -m "feat: add design tokens and base global styles"
```

---

### Task 4: Add Google Fonts loader via Astro layout

**Files:**
- Create: `src/layouts/BaseLayout.astro`

**Step 1: Write `src/layouts/BaseLayout.astro`**

```astro
---
interface Props {
  title: string;
  description?: string;
  ogImage?: string;
}
const { title, description = "Design-build for homes in Central New York, since 1998.", ogImage = "/og-default.jpg" } = Astro.props;
import "../styles/global.css";
---
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="description" content={description} />
    <meta property="og:title" content={title} />
    <meta property="og:description" content={description} />
    <meta property="og:image" content={ogImage} />
    <meta property="og:type" content="website" />
    <link rel="icon" type="image/svg+xml" href="/favicon.svg" />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,300;9..144,400;9..144,500&family=Inter:wght@400;500;600&display=swap"
    />
    <title>{title}</title>
  </head>
  <body>
    <slot name="nav" />
    <main>
      <slot />
    </main>
    <slot name="footer" />
  </body>
</html>
```

**Step 2: Verify build passes**

Run: `npm run build`

**Step 3: Commit**

```bash
git add src/layouts/BaseLayout.astro
git commit -m "feat: add BaseLayout with Google Fonts and meta tags"
```

---

### Task 5: Build Nav component

**Files:**
- Create: `src/components/Nav.astro`

**Step 1: Write `src/components/Nav.astro`**

```astro
---
const currentPath = Astro.url.pathname;
const links = [
  { href: "/", label: "Home" },
  { href: "/work", label: "Work" },
  { href: "/process", label: "Process" },
  { href: "/about", label: "About" },
  { href: "/contact", label: "Contact" },
];
---
<nav class="site-nav">
  <div class="site-nav__inner container">
    <a href="/" class="site-nav__brand" aria-label="Hence Co. home">
      <img src="/logo.png" alt="Hence Co." width="132" height="40" />
    </a>
    <ul class="site-nav__links">
      {links.map(link => (
        <li>
          <a
            href={link.href}
            class:list={["site-nav__link", { "is-current": currentPath === link.href }]}
          >
            {link.label}
          </a>
        </li>
      ))}
    </ul>
    <a href="/contact" class="btn btn--primary site-nav__cta">Begin a Project</a>
    <button class="site-nav__toggle" aria-label="Toggle menu" aria-expanded="false">
      <span></span><span></span><span></span>
    </button>
  </div>
</nav>

<style>
.site-nav {
  position: sticky; top: 0; z-index: 50;
  background: var(--color-bg);
  border-bottom: 1px solid color-mix(in srgb, var(--color-ink) 8%, transparent);
}
.site-nav__inner {
  display: flex; align-items: center; gap: var(--sp-4);
  height: 72px;
}
.site-nav__brand img { height: 40px; width: auto; }
.site-nav__links {
  display: flex; gap: var(--sp-3); margin-left: auto;
}
.site-nav__link {
  font-size: var(--fs-sm);
  letter-spacing: 0.04em;
  color: var(--color-ink-muted);
  transition: color var(--dur-fast) var(--ease-out);
}
.site-nav__link:hover,
.site-nav__link.is-current { color: var(--color-ink); }
.site-nav__cta { font-size: var(--fs-xs); padding: 0.625rem 1.25rem; }
.site-nav__toggle { display: none; }

@media (max-width: 900px) {
  .site-nav__links, .site-nav__cta { display: none; }
  .site-nav__toggle {
    display: flex; flex-direction: column; gap: 4px;
    margin-left: auto; padding: 0.5rem;
  }
  .site-nav__toggle span {
    display: block; width: 22px; height: 2px; background: var(--color-ink);
  }
  .site-nav[data-open="true"] .site-nav__links {
    display: flex; flex-direction: column; gap: var(--sp-2);
    position: absolute; top: 72px; left: 0; right: 0;
    background: var(--color-bg); padding: var(--sp-3);
    border-bottom: 1px solid color-mix(in srgb, var(--color-ink) 8%, transparent);
  }
  .site-nav[data-open="true"] .site-nav__cta {
    display: inline-block; margin: var(--sp-2) var(--sp-3);
  }
}
</style>

<script>
  const nav = document.querySelector<HTMLElement>(".site-nav");
  const toggle = nav?.querySelector<HTMLButtonElement>(".site-nav__toggle");
  toggle?.addEventListener("click", () => {
    const open = nav!.dataset.open === "true";
    nav!.dataset.open = String(!open);
    toggle.setAttribute("aria-expanded", String(!open));
  });
</script>
```

**Step 2: Verify build passes**

Run: `npm run build`

**Step 3: Commit**

```bash
git add src/components/Nav.astro
git commit -m "feat: add site nav with mobile toggle"
```

---

### Task 6: Build Footer component

**Files:**
- Create: `src/components/Footer.astro`

**Step 1: Write `src/components/Footer.astro`**

```astro
---
const year = new Date().getFullYear();
---
<footer class="site-footer">
  <div class="container site-footer__inner">
    <div class="site-footer__brand">
      <h3 class="site-footer__tagline">Craftsmanship in every detail.</h3>
      <a href="/contact" class="btn btn--ghost btn--ghost-inverse">Begin a Project</a>
    </div>
    <div class="site-footer__cols">
      <div>
        <h4>Navigate</h4>
        <ul>
          <li><a href="/work">Work</a></li>
          <li><a href="/process">Process</a></li>
          <li><a href="/about">About</a></li>
          <li><a href="/contact">Contact</a></li>
        </ul>
      </div>
      <div>
        <h4>Services</h4>
        <ul>
          <li><a href="/work?type=whole-home">Whole Home</a></li>
          <li><a href="/work?type=kitchen">Kitchen</a></li>
          <li><a href="/work?type=addition">Addition</a></li>
        </ul>
      </div>
      <div>
        <h4>Studio</h4>
        <ul>
          <li>DeWitt, NY</li>
          <li>Since 1998</li>
        </ul>
      </div>
    </div>
  </div>
  <div class="container site-footer__meta">
    <span>© {year} Hence Co.</span>
    <a href="#top">Back to top</a>
  </div>
</footer>

<style>
.site-footer {
  background: var(--color-ink);
  color: var(--color-text-inverse);
  padding: var(--sp-7) 0 var(--sp-4);
  margin-top: var(--sp-8);
}
.site-footer h3, .site-footer h4 { color: var(--color-text-inverse); }
.site-footer__inner {
  display: grid; gap: var(--sp-6);
  grid-template-columns: 1fr 2fr;
}
.site-footer__tagline {
  font-size: var(--fs-xl); max-width: 20ch; margin-bottom: var(--sp-3);
}
.site-footer__cols {
  display: grid; gap: var(--sp-4);
  grid-template-columns: repeat(3, 1fr);
}
.site-footer__cols h4 {
  font-family: var(--font-body);
  font-size: var(--fs-xs); letter-spacing: 0.12em; text-transform: uppercase;
  color: var(--color-gold); margin-bottom: var(--sp-2);
}
.site-footer__cols li { padding: 0.25rem 0; font-size: var(--fs-sm); }
.site-footer__cols a { transition: color var(--dur-fast) var(--ease-out); }
.site-footer__cols a:hover { color: var(--color-gold); }
.site-footer__meta {
  display: flex; justify-content: space-between;
  margin-top: var(--sp-5); padding-top: var(--sp-3);
  border-top: 1px solid color-mix(in srgb, var(--color-text-inverse) 15%, transparent);
  font-size: var(--fs-xs); letter-spacing: 0.04em;
}
.btn--ghost-inverse { border-color: var(--color-gold); color: var(--color-gold); }
.btn--ghost-inverse:hover { background: var(--color-gold); color: var(--color-ink); }
@media (max-width: 900px) {
  .site-footer__inner { grid-template-columns: 1fr; }
  .site-footer__cols { grid-template-columns: repeat(2, 1fr); }
}
</style>
```

**Step 2: Verify build passes**

Run: `npm run build`

**Step 3: Commit**

```bash
git add src/components/Footer.astro
git commit -m "feat: add site footer"
```

---

### Task 7: Wire Nav + Footer into a DefaultLayout

**Files:**
- Create: `src/layouts/DefaultLayout.astro`

**Step 1: Write `src/layouts/DefaultLayout.astro`**

```astro
---
import BaseLayout from "./BaseLayout.astro";
import Nav from "../components/Nav.astro";
import Footer from "../components/Footer.astro";
interface Props { title: string; description?: string; }
const { title, description } = Astro.props;
---
<BaseLayout title={title} description={description}>
  <Nav slot="nav" />
  <slot />
  <Footer slot="footer" />
</BaseLayout>
```

**Step 2: Replace scaffold home page with a minimal placeholder using DefaultLayout**

Overwrite `src/pages/index.astro`:
```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
---
<DefaultLayout title="Hence Co. — Design Build, Since 1998">
  <section class="container" style="padding: var(--sp-7) 0;">
    <h1>Hence Co.</h1>
    <p>Layout scaffolding verified. Real hero arrives in Task 8.</p>
  </section>
</DefaultLayout>
```

**Step 3: Copy logo to `public/`**

```bash
cp logo.png public/logo.png
```

**Step 4: Verify dev render**

Run: `npm run dev` → open `http://localhost:4321`
Expected: nav with logo + links at top, placeholder heading, dark footer at bottom. Fonts are Fraunces/Inter. Kill the server after verifying.

**Step 5: Commit**

```bash
git add src/layouts/DefaultLayout.astro src/pages/index.astro public/logo.png
git commit -m "feat: wire Nav and Footer into DefaultLayout"
```

---

### Task 8: Add scroll reveal utility script

**Files:**
- Create: `src/scripts/reveal.ts`
- Modify: `src/layouts/BaseLayout.astro` (import the script)

**Step 1: Write `src/scripts/reveal.ts`**

```ts
const observer = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("is-visible");
        observer.unobserve(entry.target);
      }
    });
  },
  { rootMargin: "-10% 0px" }
);

document.querySelectorAll(".reveal").forEach((el) => observer.observe(el));
```

**Step 2: Import in `BaseLayout.astro`**

Add inside the `<body>` before the closing tag:
```astro
<script>
  import "../scripts/reveal.ts";
</script>
```

**Step 3: Verify build passes**

Run: `npm run build`

**Step 4: Commit**

```bash
git add src/scripts/reveal.ts src/layouts/BaseLayout.astro
git commit -m "feat: add scroll-reveal utility"
```

---

## Phase 2 — Static Pages

### Task 9: Build Home page

**Files:**
- Modify: `src/pages/index.astro`
- Create: `src/components/Hero.astro`, `src/components/FeaturedWork.astro`, `src/components/ProcessTeaser.astro`, `src/components/AboutTeaser.astro`, `src/components/CtaBand.astro`

**Step 1: Write each component** (one per file — code below)

`src/components/Hero.astro`:
```astro
---
interface Props { title: string; subtitle?: string; image?: string; }
const { title, subtitle, image = "/placeholders/hero.jpg" } = Astro.props;
---
<section class="hero" style={`background-image: url('${image}');`}>
  <div class="hero__overlay"></div>
  <div class="container hero__content">
    <hr class="rule-gold" />
    <h1 class="hero__title reveal">{title}</h1>
    {subtitle && <p class="hero__subtitle reveal">{subtitle}</p>}
  </div>
</section>

<style>
.hero {
  position: relative; min-height: 80vh;
  display: flex; align-items: flex-end;
  background-size: cover; background-position: center;
  color: var(--color-text-inverse);
  padding: var(--sp-7) 0 var(--sp-6);
}
.hero__overlay {
  position: absolute; inset: 0;
  background: linear-gradient(180deg, transparent 40%, rgba(30,42,58,0.75) 100%);
}
.hero__content { position: relative; max-width: 820px; }
.hero__title { color: var(--color-text-inverse); margin-top: var(--sp-3); }
.hero__subtitle {
  margin-top: var(--sp-3); font-size: var(--fs-md);
  color: color-mix(in srgb, var(--color-text-inverse) 85%, transparent);
  max-width: 40ch;
}
</style>
```

`src/components/FeaturedWork.astro` — placeholder that accepts a list prop (real data in Phase 3):
```astro
---
interface Project { title: string; scope: string; image: string; href: string; }
interface Props { projects: Project[]; }
const { projects } = Astro.props;
---
<section class="featured container reveal">
  <header class="featured__header">
    <h2>Selected Work</h2>
    <a href="/work" class="featured__more">See all projects →</a>
  </header>
  <div class="featured__grid">
    {projects.map(p => (
      <a href={p.href} class="featured__card">
        <div class="featured__img" style={`background-image: url('${p.image}');`}></div>
        <h3 class="featured__title">{p.title}</h3>
        <p class="featured__scope">{p.scope}</p>
      </a>
    ))}
  </div>
</section>

<style>
.featured { padding: var(--sp-7) var(--sp-3); }
.featured__header {
  display: flex; justify-content: space-between; align-items: baseline;
  margin-bottom: var(--sp-4);
}
.featured__more { font-size: var(--fs-sm); color: var(--color-gold); }
.featured__grid {
  display: grid; gap: var(--sp-4);
  grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
}
.featured__card { display: block; }
.featured__img {
  aspect-ratio: 4/3; background-size: cover; background-position: center;
  background-color: var(--color-stone);
  transition: transform var(--dur-med) var(--ease-out);
}
.featured__card:hover .featured__img { transform: scale(1.02); }
.featured__title { font-size: var(--fs-lg); margin-top: var(--sp-2); }
.featured__scope {
  font-size: var(--fs-sm); color: var(--color-ink-muted);
  margin-top: 0.25rem;
}
</style>
```

`src/components/ProcessTeaser.astro`:
```astro
---
const phases = [
  { num: "01", name: "Concept", desc: "We start with listening — your routines, your constraints, the feel you want." },
  { num: "02", name: "Preconstruction", desc: "Drawings, selections, and a detailed budget you can trust before we break ground." },
  { num: "03", name: "Construction", desc: "One team, one schedule, one point of accountability from demo through punch list." },
];
---
<section class="process-teaser">
  <div class="container">
    <hr class="rule-gold" />
    <h2 class="reveal">How we work.</h2>
    <div class="process-teaser__grid">
      {phases.map(p => (
        <article class="process-teaser__card reveal">
          <span class="process-teaser__num">{p.num}</span>
          <h3 class="process-teaser__name">{p.name}</h3>
          <p>{p.desc}</p>
        </article>
      ))}
    </div>
    <a href="/process" class="btn btn--ghost">See the full process</a>
  </div>
</section>

<style>
.process-teaser {
  background: var(--color-stone); padding: var(--sp-7) 0;
}
.process-teaser h2 { margin-top: var(--sp-3); margin-bottom: var(--sp-5); }
.process-teaser__grid {
  display: grid; gap: var(--sp-4);
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  margin-bottom: var(--sp-5);
}
.process-teaser__num {
  font-family: var(--font-display);
  font-size: var(--fs-lg); color: var(--color-gold);
  letter-spacing: 0.08em;
}
.process-teaser__name {
  font-size: var(--fs-lg); margin: var(--sp-1) 0 var(--sp-2);
}
</style>
```

`src/components/AboutTeaser.astro`:
```astro
---
interface Props { image?: string; }
const { image = "/placeholders/about.jpg" } = Astro.props;
---
<section class="about-teaser container">
  <div class="about-teaser__grid">
    <div class="about-teaser__copy reveal">
      <hr class="rule-gold" />
      <h2>A family of builders, since 1998.</h2>
      <p>For nearly three decades we've helped Central New York families shape homes around how they actually live. Design and build under one roof means fewer surprises, cleaner decisions, and a single team accountable from the first sketch to the last coat of paint.</p>
      <a href="/about" class="btn btn--ghost">More about us</a>
    </div>
    <div class="about-teaser__img reveal" style={`background-image: url('${image}');`}></div>
  </div>
</section>

<style>
.about-teaser { padding: var(--sp-7) var(--sp-3); }
.about-teaser__grid {
  display: grid; gap: var(--sp-5);
  grid-template-columns: 1fr 1fr; align-items: center;
}
.about-teaser__copy h2 { margin-top: var(--sp-3); margin-bottom: var(--sp-3); }
.about-teaser__copy .btn { margin-top: var(--sp-3); }
.about-teaser__img {
  aspect-ratio: 4/5; background-size: cover; background-position: center;
  background-color: var(--color-stone);
}
@media (max-width: 800px) {
  .about-teaser__grid { grid-template-columns: 1fr; }
}
</style>
```

`src/components/CtaBand.astro`:
```astro
---
interface Props { title?: string; cta?: string; href?: string; }
const { title = "Ready to start a project?", cta = "Begin a Project", href = "/contact" } = Astro.props;
---
<section class="cta-band">
  <div class="container cta-band__inner reveal">
    <h2>{title}</h2>
    <a href={href} class="btn btn--primary">{cta}</a>
  </div>
</section>

<style>
.cta-band {
  background: var(--color-ink); color: var(--color-text-inverse);
  padding: var(--sp-7) 0;
}
.cta-band h2 { color: var(--color-text-inverse); margin-bottom: var(--sp-3); }
.cta-band__inner { text-align: center; }
.cta-band .btn--primary {
  background: var(--color-gold); color: var(--color-ink);
}
.cta-band .btn--primary:hover { background: var(--color-text-inverse); }
</style>
```

**Step 2: Compose in `src/pages/index.astro`**

```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import FeaturedWork from "../components/FeaturedWork.astro";
import ProcessTeaser from "../components/ProcessTeaser.astro";
import AboutTeaser from "../components/AboutTeaser.astro";
import CtaBand from "../components/CtaBand.astro";

// Placeholder featured projects — real data in Phase 3
const featured = [
  { title: "Manlius Farmhouse", scope: "Whole Home · Manlius, NY", image: "/placeholders/p1.jpg", href: "/work" },
  { title: "Jamesville Kitchen", scope: "Kitchen · Jamesville, NY", image: "/placeholders/p2.jpg", href: "/work" },
  { title: "Fayetteville Addition", scope: "Addition · Fayetteville, NY", image: "/placeholders/p3.jpg", href: "/work" },
];
---
<DefaultLayout title="Hence Co. — Design Build, Since 1998">
  <Hero
    title="Design-build for homes in Central New York."
    subtitle="Thoughtful renovations and additions, delivered under one roof — since 1998."
  />
  <FeaturedWork projects={featured} />
  <ProcessTeaser />
  <AboutTeaser />
  <CtaBand />
</DefaultLayout>
```

**Step 3: Add placeholder images**

Create `public/placeholders/` and drop 5 neutral photos (hero, about, p1-p3). Use any royalty-free architectural interior photos; they are stand-ins only and get swapped in Phase 5.

**Step 4: Verify**

Run: `npm run dev` and visit `http://localhost:4321`. Expected: full home page with hero, featured grid, process section, about teaser, CTA band, footer. Kill server.

**Step 5: Commit**

```bash
git add src/components/ src/pages/index.astro public/placeholders/
git commit -m "feat: build home page with hero, featured work, process teaser, about, CTA"
```

---

### Task 10: Build Process page

**Files:**
- Create: `src/pages/process.astro`
- Create: `src/components/FAQ.astro`

**Step 1: Write `src/components/FAQ.astro`**

```astro
---
interface Item { q: string; a: string; }
interface Props { items: Item[]; }
const { items } = Astro.props;
---
<section class="faq">
  {items.map(item => (
    <details class="faq__item">
      <summary>{item.q}</summary>
      <div class="faq__answer"><p>{item.a}</p></div>
    </details>
  ))}
</section>

<style>
.faq__item {
  border-top: 1px solid color-mix(in srgb, var(--color-ink) 12%, transparent);
  padding: var(--sp-3) 0;
}
.faq__item:last-child {
  border-bottom: 1px solid color-mix(in srgb, var(--color-ink) 12%, transparent);
}
.faq__item summary {
  cursor: pointer; list-style: none;
  font-family: var(--font-display); font-size: var(--fs-md);
  color: var(--color-ink);
  display: flex; justify-content: space-between; gap: var(--sp-3);
}
.faq__item summary::-webkit-details-marker { display: none; }
.faq__item summary::after {
  content: "+"; color: var(--color-gold); font-size: var(--fs-lg);
  transition: transform var(--dur-fast) var(--ease-out);
}
.faq__item[open] summary::after { content: "–"; }
.faq__answer { padding-top: var(--sp-2); color: var(--color-ink-muted); }
</style>

<script>
  // Single-open behavior
  const items = document.querySelectorAll<HTMLDetailsElement>(".faq__item");
  items.forEach(item => {
    item.addEventListener("toggle", () => {
      if (item.open) items.forEach(other => { if (other !== item) other.open = false; });
    });
  });
</script>
```

**Step 2: Write `src/pages/process.astro`**

(Draft copy — refine in Phase 5. Source: existing `legacy/process.html` + `legacy/faqs.html`.)
```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import FAQ from "../components/FAQ.astro";
import CtaBand from "../components/CtaBand.astro";

const phases = [
  {
    num: "01",
    name: "Concept",
    body: "We begin with conversation — understanding how you live, what's working, what isn't, and what you want more of. Early sketches, rough budgets, and feasibility checks give shape to the idea before we commit to drawings.",
    image: "/placeholders/phase1.jpg",
  },
  {
    num: "02",
    name: "Preconstruction",
    body: "Detailed drawings, material selections, and trade pricing come together into a contract you can trust. We work through every decision before crews show up, so surprises in the field are rare and minor.",
    image: "/placeholders/phase2.jpg",
  },
  {
    num: "03",
    name: "Construction",
    body: "One superintendent, one schedule, one point of accountability. Weekly updates, clean sites, and the same team start to finish. We're not done until the punch list is done.",
    image: "/placeholders/phase3.jpg",
  },
];

const faqs = [
  { q: "How do I budget for a renovation?", a: "We help you set a realistic number early in Concept, built from actual line-item pricing rather than rules of thumb. Most whole-home renovations in our market start around $X and scale with scope and finish level." },
  { q: "How long does a typical project take?", a: "A kitchen runs 8–14 weeks on site. A whole-home renovation typically runs 6–12 months including design and preconstruction. Additions fall between. We give you a real schedule before contract." },
  { q: "Do we need to move out?", a: "Sometimes. For whole-home projects, yes — we'll help you plan around it. For kitchens and additions, usually not; we phase the work to keep you comfortable." },
  { q: "How do we get started?", a: "Begin a project through our contact form. We'll schedule a conversation, visit the home, and decide together whether there's a fit before any money changes hands." },
];
---
<DefaultLayout title="Our Process — Hence Co.">
  <Hero
    title="A clear path from idea to home."
    subtitle="Three phases, one team, no surprises."
    image="/placeholders/hero-process.jpg"
  />
  {phases.map((phase, i) => (
    <section class={`phase ${i % 2 ? "phase--reverse" : ""}`}>
      <div class="container phase__grid">
        <div class="phase__copy reveal">
          <span class="phase__num">{phase.num}</span>
          <h2>{phase.name}</h2>
          <p>{phase.body}</p>
        </div>
        <div class="phase__img reveal" style={`background-image: url('${phase.image}');`}></div>
      </div>
    </section>
  ))}
  <section class="container container--narrow" style="padding: var(--sp-7) var(--sp-3);">
    <hr class="rule-gold" />
    <h2 style="margin-top: var(--sp-3); margin-bottom: var(--sp-4);">Questions we hear often.</h2>
    <FAQ items={faqs} />
  </section>
  <CtaBand />
</DefaultLayout>

<style>
.phase { padding: var(--sp-7) 0; }
.phase:nth-child(even) { background: var(--color-stone); }
.phase__grid {
  display: grid; gap: var(--sp-5);
  grid-template-columns: 1fr 1fr; align-items: center;
}
.phase--reverse .phase__grid > :first-child { order: 2; }
.phase__num {
  font-family: var(--font-display); font-size: var(--fs-lg);
  color: var(--color-gold); letter-spacing: 0.08em;
}
.phase__copy h2 { margin: var(--sp-1) 0 var(--sp-3); }
.phase__img {
  aspect-ratio: 4/3; background-size: cover; background-position: center;
  background-color: var(--color-stone);
}
@media (max-width: 800px) {
  .phase__grid { grid-template-columns: 1fr; }
  .phase--reverse .phase__grid > :first-child { order: 0; }
}
</style>
```

**Step 3: Verify**

Run: `npm run dev`. Visit `/process`. Expected: hero, three alternating phase sections, FAQ accordion (single-open), CTA.

**Step 4: Commit**

```bash
git add src/pages/process.astro src/components/FAQ.astro
git commit -m "feat: build Process page with phases and FAQ"
```

---

### Task 11: Build About page

**Files:**
- Create: `src/pages/about.astro`

**Step 1: Write `src/pages/about.astro`**

(Draft copy — refine in Phase 5. Source: `legacy/about.html`.)
```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import CtaBand from "../components/CtaBand.astro";
---
<DefaultLayout title="About — Hence Co.">
  <Hero
    title="Builders, designers, and neighbors."
    subtitle="Family-run in DeWitt, NY since 1998."
    image="/placeholders/hero-about.jpg"
  />

  <section class="container container--narrow" style="padding: var(--sp-7) var(--sp-3);">
    <hr class="rule-gold" />
    <h2 style="margin-top: var(--sp-3);">Our story.</h2>
    <p>Hence Co. started in 1998 with a simple idea: that the best homes come from teams that handle design and construction together, under one roof. Nearly three decades and hundreds of projects later, we still believe it.</p>
    <p>We're a small, hands-on team serving Central New York. Most of our work comes from past clients and the neighbors who saw what we built for them. That's the way we like it.</p>
  </section>

  <section style="background: var(--color-stone); padding: var(--sp-7) 0;">
    <div class="container container--narrow">
      <hr class="rule-gold" />
      <h2 style="margin-top: var(--sp-3);">What we believe.</h2>
      <p>Good homes are the result of clear decisions made early. We'd rather spend an extra month in planning than a surprise month in the field. We show you real budgets, not optimistic ones. We finish the punch list.</p>
      <p>We build for the long haul — ours, and yours.</p>
    </div>
  </section>

  <section class="container" style="padding: var(--sp-7) var(--sp-3);">
    <hr class="rule-gold" />
    <h2 style="margin-top: var(--sp-3); margin-bottom: var(--sp-4);">Service area & credentials.</h2>
    <ul style="font-size: var(--fs-md); line-height: var(--lh-normal);">
      <li>Serving DeWitt, Manlius, Fayetteville, Jamesville, and surrounding Central New York communities</li>
      <li>Licensed & insured in New York State</li>
      <li>Member, [trade associations — fill in Phase 5]</li>
    </ul>
  </section>

  <CtaBand />
</DefaultLayout>
```

**Step 2: Verify**

Run: `npm run dev`. Visit `/about`. Expected: hero, story, philosophy, credentials, CTA.

**Step 3: Commit**

```bash
git add src/pages/about.astro
git commit -m "feat: build About page"
```

---

### Task 12: Build Contact page with Formspree form

**Files:**
- Create: `src/pages/contact.astro`

**Step 1: Write `src/pages/contact.astro`**

(Fields mirror the current intake form. Source: `legacy/contact.html`.)
```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
---
<DefaultLayout title="Begin a Project — Hence Co.">
  <Hero
    title="Tell us about your home."
    subtitle="We reply within two business days."
    image="/placeholders/hero-contact.jpg"
  />

  <section class="container container--narrow" style="padding: var(--sp-7) var(--sp-3);">
    <form
      class="contact-form"
      action="https://formspree.io/f/mlgprkbg"
      method="POST"
    >
      <div class="field-grid">
        <label class="field"><span>Name</span><input name="name" required /></label>
        <label class="field"><span>Email</span><input name="email" type="email" required /></label>
        <label class="field"><span>Phone</span><input name="phone" type="tel" /></label>
        <label class="field"><span>Project address</span><input name="address" /></label>
        <label class="field">
          <span>Project type</span>
          <select name="project_type">
            <option value="">Select…</option>
            <option>Kitchen</option>
            <option>Whole home</option>
            <option>Addition</option>
            <option>Other</option>
          </select>
        </label>
        <label class="field">
          <span>Timeline</span>
          <select name="timeline">
            <option value="">Select…</option>
            <option>Exploring</option>
            <option>Within 6 months</option>
            <option>6–12 months</option>
            <option>12+ months</option>
          </select>
        </label>
        <label class="field">
          <span>Budget range</span>
          <select name="budget">
            <option value="">Select…</option>
            <option>Under $100K</option>
            <option>$100K–$250K</option>
            <option>$250K–$500K</option>
            <option>$500K–$1M</option>
            <option>$1M+</option>
          </select>
        </label>
        <label class="field"><span>How did you hear about us?</span><input name="referral" /></label>
        <label class="field field--full">
          <span>Tell us about the project</span>
          <textarea name="description" rows="6"></textarea>
        </label>
      </div>
      <button type="submit" class="btn btn--primary">Send inquiry</button>
    </form>
  </section>

  <section style="background: var(--color-stone); padding: var(--sp-6) 0;">
    <div class="container container--narrow contact-details">
      <div><strong>Studio</strong><br />DeWitt, NY</div>
      <div><strong>Email</strong><br /><a href="mailto:hello@henceco.com">hello@henceco.com</a></div>
      <div><strong>Phone</strong><br /><a href="tel:+13155551234">315-555-1234</a></div>
    </div>
  </section>
</DefaultLayout>

<style>
.contact-form { display: grid; gap: var(--sp-3); }
.field-grid {
  display: grid; gap: var(--sp-3);
  grid-template-columns: 1fr 1fr;
}
.field { display: flex; flex-direction: column; gap: 0.375rem; }
.field span {
  font-size: var(--fs-xs); letter-spacing: 0.08em;
  text-transform: uppercase; color: var(--color-ink-muted);
}
.field input, .field select, .field textarea {
  padding: 0.75rem 1rem;
  border: 1px solid color-mix(in srgb, var(--color-ink) 15%, transparent);
  background: var(--color-bg); border-radius: 0;
  font-size: var(--fs-base);
  transition: border-color var(--dur-fast) var(--ease-out);
}
.field input:focus, .field select:focus, .field textarea:focus {
  outline: none; border-color: var(--color-gold);
}
.field--full { grid-column: 1 / -1; }
.contact-details {
  display: grid; gap: var(--sp-3);
  grid-template-columns: repeat(3, 1fr);
}
@media (max-width: 700px) {
  .field-grid, .contact-details { grid-template-columns: 1fr; }
}
</style>
```

**Step 2: Verify form renders and the Formspree endpoint is reachable**

Run: `npm run dev`. Visit `/contact`. Fill out a test submission; confirm it arrives in the Formspree inbox (use a fake but deliverable address). Kill the server.

**Step 3: Commit**

```bash
git add src/pages/contact.astro
git commit -m "feat: build Contact page with Formspree wiring"
```

---

### Task 13: Add placeholder `/work` page to keep nav links valid

**Files:**
- Create: `src/pages/work.astro`

**Step 1: Write `src/pages/work.astro`**

```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import CtaBand from "../components/CtaBand.astro";
---
<DefaultLayout title="Work — Hence Co.">
  <Hero
    title="Selected work."
    subtitle="Project case studies coming with Phase 3."
    image="/placeholders/hero-work.jpg"
  />
  <section class="container" style="padding: var(--sp-7) var(--sp-3); text-align: center;">
    <p style="color: var(--color-ink-muted);">Our full portfolio publishes shortly. In the meantime, tell us about yours.</p>
    <a href="/contact" class="btn btn--ghost" style="margin-top: var(--sp-3);">Begin a Project</a>
  </section>
  <CtaBand />
</DefaultLayout>
```

**Step 2: Commit**

```bash
git add src/pages/work.astro
git commit -m "feat: placeholder Work page until Phase 3 portfolio engine lands"
```

---

### Task 14: Add sitemap, robots, and 404 page

**Files:**
- Install: `@astrojs/sitemap`
- Modify: `astro.config.mjs`
- Create: `public/robots.txt`, `src/pages/404.astro`

**Step 1: Install sitemap integration**

Run: `npm install @astrojs/sitemap`

**Step 2: Update `astro.config.mjs`**

```js
import { defineConfig } from "astro/config";
import sitemap from "@astrojs/sitemap";

export default defineConfig({
  site: "https://henceco.com",
  integrations: [sitemap()],
});
```

**Step 3: Write `public/robots.txt`**

```
User-agent: *
Allow: /

Sitemap: https://henceco.com/sitemap-index.xml
```

**Step 4: Write `src/pages/404.astro`**

```astro
---
import DefaultLayout from "../layouts/DefaultLayout.astro";
---
<DefaultLayout title="Page not found — Hence Co.">
  <section class="container" style="padding: var(--sp-8) var(--sp-3); text-align: center;">
    <hr class="rule-gold" style="margin: 0 auto;" />
    <h1 style="margin-top: var(--sp-4);">Not here.</h1>
    <p style="margin-top: var(--sp-3); color: var(--color-ink-muted);">That page moved or never existed. Try starting from the beginning.</p>
    <a href="/" class="btn btn--primary" style="margin-top: var(--sp-4);">Home</a>
  </section>
</DefaultLayout>
```

**Step 5: Verify build**

Run: `npm run build`
Expected: build completes; `dist/sitemap-index.xml` exists; `dist/404.html` exists.

**Step 6: Commit**

```bash
git add astro.config.mjs public/robots.txt src/pages/404.astro package.json package-lock.json
git commit -m "feat: add sitemap, robots.txt, and 404 page"
```

---

### Task 15: Final Phase-1-2 verification

**Step 1: Full build**

Run: `npm run build`
Expected: build passes; all five pages exist under `dist/` (index, work, process, about, contact, 404).

**Step 2: Preview the production build**

Run: `npm run preview`
Expected: site serves at `http://localhost:4321` (or similar). Click through every nav link, submit the contact form, toggle mobile nav at 400px width. Kill the server.

**Step 3: Lighthouse spot-check (optional but recommended)**

Run a Lighthouse report on the home page in Chrome DevTools. Confirm scores ≥90 on Performance and ≥95 on Accessibility/Best Practices/SEO. Record any regressions as follow-up issues, not blockers for Phase 1–2 completion.

**Step 4: Commit any accumulated fixes**

```bash
git status
# if anything needs committing:
git add .
git commit -m "chore: phase 1-2 verification cleanups"
```

---

## Deferred to Future Plans

- **Phase 3 plan** — Portfolio content engine: content collection schema, Work index with filters, dynamic project pages, 3 seed projects
- **Phase 4 plan** — TinaCMS integration: schema matching content collections, admin UI, image uploads, local editing, cloud editing
- **Phase 5 plan** — Content load: remaining 7 projects, professional copy pass, SEO meta per page, Open Graph images
- **Phase 6 plan** — Launch: hosting setup (Cloudflare Pages or Netlify), DNS cutover, 301 redirects from legacy URLs, analytics wiring

Those plans should be written after Phase 1–2 is shipped and reviewed.
