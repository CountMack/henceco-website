# Phase 4 — TinaCMS Wiring Design

**Date:** 2026-04-21
**Status:** Approved design, ready for implementation plan
**Prior phases:**
- Phase 1–2 foundation: `2026-04-16-henceco-redesign-design.md`
- Phase 2.5 visual pivot: `2026-04-21-visual-pivot-design.md`
- Phase 3 portfolio engine: `2026-04-21-phase-3-portfolio-engine-design.md` + `-implementation.md`

## Goal

Add a visual CMS so the owner can edit any text or swap any image across the site without touching code. TinaCMS (Tina Cloud, free tier) handles the visual editor and git sync; Astro stays the static site generator.

## Strategic decisions (locked in during brainstorm)

- **TinaCMS with visual editing.** "Click on the text on the page to edit it" is the primary interaction. Form-based editor for structured content (schema-heavy fields like testimonials, galleries) as fallback.
- **Tina Cloud, not self-hosted.** Zero backend for the owner to run. Free tier covers 2 users + 2 GB media + 10 GB bandwidth — plenty for a solo brochure site. Git-native means the exit ramp is always a working copy of the repo.
- **Editable scope: projects + editable blocks on static pages.** Projects are already a content collection (Phase 3). We add `pages` and `site` collections so page copy and shared values (phone, email, address) become editable. Structural layout and component composition stay in code — no full page-builder.
- **Site Settings pattern.** A single `src/content/site/settings.json` holds shared values (studioName, tagline, contact, socials, footer). Per-page collections hold page-specific content. Shared values change in one place.
- **Images commit to the repo.** Uploads land in `public/work/<slug>/` (same pattern Phase 3 established). Defer move to Cloudinary/Tina Media to Phase 5 when real photography reveals actual volume.
- **Repo goes public on GitHub at `github.com/CountMack/henceco-website`.** No secrets in the codebase; public simplifies host OAuth and signals confidence. Tina Cloud connects to this repo.
- **Direct-to-main edit workflow.** Tina saves → commit pushed to `main` → CI rebuilds → site updates in ~1-2 min. Solo editor, no review step. `git revert` is the safety net.

## Architecture

**External services:**
- **GitHub** (`CountMack/henceco-website`, public) — source of truth for content + code.
- **Tina Cloud** — hosts the GraphQL backend, handles GitHub OAuth auth, syncs saves to the connected repo.

**Local structure added in Phase 4:**

```
henceco-website/
├── tina/
│   ├── config.ts                 # Tina schema — mirrors Zod
│   └── __generated__/            # auto-generated, gitignored
├── src/content/
│   ├── site/
│   │   └── settings.json         # NEW — site-wide values
│   ├── pages/                    # NEW — per-page content
│   │   ├── home.md
│   │   ├── about.md
│   │   ├── contact.md
│   │   ├── process.md
│   │   ├── relocating.md
│   │   ├── work.md
│   │   └── 404.md
│   └── work/                     # UNCHANGED from Phase 3
├── src/components/
│   └── SectionRenderer.astro     # NEW — maps sections[] to components
├── .env.local                    # gitignored — Tina Cloud credentials
└── package.json                  # adds: tinacms, @tinacms/cli; adds: dev:tina script
```

**Admin route:** Tina generates a static `/admin/index.html` at build time. The admin UI is a React SPA that runs entirely client-side against the Tina Cloud GraphQL API. Astro itself does not ship a server — the admin is a pre-built static asset served like any other page.

**Dev vs production:**
- Dev: `npm run dev:tina` runs Astro + a local Tina GraphQL server. Edits write to the local working tree; nothing commits until the user runs `git commit`. `localhost:4321/admin` works with local auth.
- Production: site deploys normally. `henceco.com/admin` uses Tina Cloud auth (GitHub OAuth). Saves commit directly to `main` via Tina Cloud's GitHub API integration.

## Content model — three collections

### 1. `site` (one file: `settings.json`)

Site-wide values every page can read. Single JSON document, no list semantics.

```ts
{
  studioName: string,
  tagline: string,
  established: number,
  contact: {
    phone: string,
    email: string,
    address: { street, city, state, zip },
    hours: string,
  },
  socials: {
    // all optional; UI shows each as a single text field
    instagram?: string,
    facebook?: string,
    linkedin?: string,
    houzz?: string,
    pinterest?: string,
  },
  footer: {
    copyrightLine?: string,  // optional override
  },
}
```

### 2. `pages` (one markdown file per page)

Each page has a uniform shape: `title` + `metaDescription` + `hero` + optional page-specific blocks + `sections[]`. The `sections[]` is a typed discriminated union of known section types matching existing Astro components.

**Section-type whitelist (locked in during brainstorm):**
- `centeredText` — wraps an HTML body string
- `asymmetricSplit` — image + content column with optional CTA
- `threeUpGrid` — 3 items with title/body/optional href/optional image
- `navyBreak` — full-bleed CTA block
- `fullBleedQuote` — oversized testimonial block
- `faq` — accordion list

Adding a 7th section type is a code change (new Astro component + new Tina template + new `SectionRenderer` branch) — by design, to keep the visual editor from enabling arbitrary layouts.

**Example `home.md` frontmatter shape:**

```yaml
---
title: "Hence Co. — Design Build, Since 1998"
metaDescription: "..."
hero:
  variant: home
  eyebrow: "Design / Build / Renew"
  title: "Design-build for homes in Central New York."
  subtitle: "Thoughtful renovations and additions, delivered under one roof — since 1998."
  image: /placeholders/hero.jpg
  cta: { href: "/contact", label: "Start a Project" }
featuredStrip:
  eyebrow: "Selected Work"
  title: "Recent projects."
  # project list queried from work collection where featured: true
caseStudy: true  # if true, pull the single caseStudy:true project
sections:
  - type: threeUpGrid
    eyebrow: "Our Process"
    title: "How we work."
    items:
      - { title: "01 · Concept", body: "...", href: "/process" }
      - { title: "02 · Preconstruction", body: "...", href: "/process" }
      - { title: "03 · Construction", body: "...", href: "/process" }
  - type: asymmetricSplit
    eyebrow: "About"
    title: "A family of builders, since 1998."
    image: /placeholders/about.jpg
    body: "..."
    cta: { href: "/about", label: "More about us" }
  - type: navyBreak
    eyebrow: "Begin"
    title: "Ready to start a project?"
    cta: { href: "/contact", label: "Begin a Project" }
---
```

### 3. `work` (unchanged from Phase 3)

`src/content/work/*.md` stays exactly as it is — the 9 placeholder projects and the Zod schema at `src/content.config.ts`. Phase 4 adds a parallel Tina schema in `tina/config.ts` that mirrors the Zod fields one-for-one. Both schemas are manually kept in sync; drift fails fast at build.

## Page refactor — moving hard-coded strings into collections

Each existing Astro page currently has its copy inline in frontmatter or markup. Phase 4 refactors them to read from the `pages` collection.

**Refactor template (applied to every page):**

```astro
---
import { getEntry, getCollection } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import SectionRenderer from "../components/SectionRenderer.astro";

const page = await getEntry("pages", "home");  // slug varies by page
const settings = await getEntry("site", "settings");
// page-specific queries (e.g., featured projects on home) also here
---
<DefaultLayout title={page.data.title} description={page.data.metaDescription}>
  <Hero {...page.data.hero} />
  <!-- page-specific blocks here (e.g., FeaturedStrip on home, WorkGrid on /work) -->
  <SectionRenderer sections={page.data.sections} />
</DefaultLayout>
```

**New component: `src/components/SectionRenderer.astro`** — single switch that dispatches each `section` entry to its typed Astro component:

```astro
---
import CenteredText from "./CenteredText.astro";
import AsymmetricSplit from "./AsymmetricSplit.astro";
import ThreeUpGrid from "./ThreeUpGrid.astro";
import NavyBreak from "./NavyBreak.astro";
import FullBleedQuote from "./FullBleedQuote.astro";
import FAQ from "./FAQ.astro";

const { sections } = Astro.props;
---
{sections.map(s => {
  if (s.type === "centeredText") return <CenteredText set:html={s.body} />;
  if (s.type === "asymmetricSplit") return <AsymmetricSplit {...s} />;
  if (s.type === "threeUpGrid") return <ThreeUpGrid {...s} />;
  if (s.type === "navyBreak") return <NavyBreak {...s} />;
  if (s.type === "fullBleedQuote") return <FullBleedQuote {...s} />;
  if (s.type === "faq") return <FAQ {...s} />;
  throw new Error(`Unknown section type: ${s.type}`);
})}
```

**Footer + Nav changes:**
- `Footer.astro` reads from `settings` — contact info, socials, copyright line.
- `Nav.astro` stays structural (logo + route links). Nav links are not editable content.

**What stays hard-coded (by design):**
- Nav link labels and destinations (structural routing)
- Form labels and field IDs on `/contact` (UX/accessibility, not copy)
- Component CSS (visual system)
- Page-level Astro frontmatter imports + queries
- The 9 project markdown files — already a content collection from Phase 3
- Nav + Footer structural markup (only their content varies)

## Dev & auth flow

**Local dev (typical loop):**
1. `npm run dev:tina` — starts Astro on `:4321` + Tina GraphQL on `:4001`.
2. Open `localhost:4321/admin` → log in with Tina Cloud (GitHub OAuth, one-time per session).
3. Click into a page, click text to edit inline, save.
4. Tina writes the edit to the local working tree. Nothing is pushed until you run `git commit + git push` manually (in dev mode).
5. Refresh the page at `localhost:4321/<path>` to see the change.

**Production (after Phase 6 wires deployment):**
1. Open `henceco.com/admin` → log in with Tina Cloud (GitHub OAuth).
2. Edit, save.
3. Tina Cloud commits to `main` via GitHub API.
4. CI picks up the push, rebuilds the site, deploys. Live in ~1-2 min.

**Auth & access control:**
- Only users with GitHub collaborator access to `CountMack/henceco-website` can log in.
- Default: only CountMack. Adding a second editor = inviting them as a repo collaborator + Tina Cloud invite.
- Anonymous visitors trying `henceco.com/admin` get the Tina login screen and bounce off if they fail OAuth.

## Error handling

- **Schema validation at build:** Tina + Zod both validate content. If Tina saves malformed data (edge case — the admin UI prevents this for typed fields), the next `astro build` fails loudly. Bad commit stays on `main`; fix via `git revert <sha>` or another edit in Tina.
- **Required fields:** Tina's admin won't let you save a required field empty. Maps from Zod `.optional()` vs required in schema.
- **Broken image references:** if you delete an image still referenced in frontmatter, build fails. Fix by re-uploading or removing the reference.
- **Tina Cloud outage:** local dev works (local GraphQL server is independent). Production admin login fails until Tina Cloud recovers. Site itself is unaffected (static).
- **Offline editing:** dev mode works fully offline. Production admin requires online (OAuth + GitHub API writes).

## Verification (after Phase 4 ships)

**Must-pass checks before Phase 4 is considered complete:**
- `/admin` loads at `localhost:4321/admin` and `henceco.com/admin`
- GitHub OAuth login works
- Editing a project's title in Tina saves to `src/content/work/<slug>.md` and the detail page updates
- Editing the home hero title updates `/`
- Editing `site.contact.phone` updates every page that displays the phone
- Uploading a new gallery image to a project lands in `public/work/<slug>/<file>.jpg` and the gallery shows it
- Adding a `section` to a page via the visual editor renders the new section on the page
- Build passes cleanly: `npm run build` returns 16 pages (existing set) + no new errors

## Out of scope for Phase 4

- **Real photography and real copy** — Phase 5. Phase 4 is infrastructure. Placeholders stay.
- **Deployment & CI** — Phase 6. Phase 4 works locally; production admin + auto-deploy come later.
- **Media optimization** (`@astrojs/image`, responsive srcsets) — Phase 5/6.
- **Multi-user access control** — single editor. Tina Cloud's invite flow handles future additions without code.
- **Draft/review workflow** — direct-to-main chosen. Tina's branch workflow is a config change if needed later.
- **Migration of placeholder seed projects to real content** — Phase 5.
- **Analytics / form handling / email notifications** — separate, different phases.
- **Third-party media host (Cloudinary/S3)** — revisit in Phase 5 after real photography lands.
- **Content migration from legacy site** — historical content stays in `legacy/`; `work` collection starts from placeholder seeds and is populated in Phase 5.

## Future-phase hooks

- **Phase 5 content load** benefits directly from Phase 4: owner can fill in real copy and photography via the visual editor, no developer involvement needed per edit.
- **Phase 6 deployment** needs to wire a CI build: GitHub push → build → deploy. The build command (`tinacms build && astro build`) is Phase 4's contribution; Phase 6 chooses the host and sets up the webhook.
- **Draft workflow** (if ever needed): Tina's `branch`-based edit flow can be turned on via config. Would shift edits from `main` to a `preview` branch with a merge step. Deferred but cheap to add.
- **Additional editors** (if ever needed): invite-as-GitHub-collaborator + Tina Cloud team invite. Tina Cloud free tier includes 2 users; beyond that is paid.
- **Cloudinary / external media** (if repo size becomes a concern): Tina has a one-line media config swap to point at Cloudinary. Existing images in the repo would need to be migrated (one-time script).
