# Phase 4 — TinaCMS Wiring Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Add TinaCMS (Tina Cloud, free tier) visual editing across the site so the owner can edit any text or swap any image without touching code. Three content collections: `site` (shared values), `pages` (per-page hero + section blocks), `work` (unchanged from Phase 3).

**Architecture:** Tina Cloud hosts the auth + GraphQL backend; content lives in the git repo. A new `tina/config.ts` mirrors the Zod schema in `src/content.config.ts`. Each existing page refactors to read from a new `pages` content collection via `getEntry()`, and a `SectionRenderer.astro` dispatches typed section blocks (centeredText, asymmetricSplit, threeUpGrid, navyBreak, fullBleedQuote, faq) to existing Astro components. Footer reads from a site-wide `settings.json`.

**Tech Stack:** Astro 6.1.7, TinaCMS (latest), `@tinacms/cli`, Tina Cloud (free), GitHub, Node 24.15, Lora + Cinzel + Inter fonts.

**Design doc:** `docs/plans/2026-04-21-phase-4-tinacms-design.md`

**Verification model:** No test framework on this project (consistent with Phases 2.5 + 3). Each task verifies via `npm run build` (passes cleanly), `npm run dev` + browser (content renders), and `localhost:4321/admin` interactive checks for CMS tasks.

---

## Prerequisites

- Tasks 1 and 2 are **user actions** (GitHub + Tina Cloud). The plan gives exact UI steps. Do NOT attempt these from a subagent — present them to the user and wait for confirmation before proceeding.
- All subsequent tasks are code. Working directory: `C:\Users\jhenc\CCode\.claude\worktrees\phase-4-tinacms`.
- Node.js from Git Bash: `export PATH="/c/Program Files/nodejs:$PATH"` per shell.
- Current HEAD when starting: `3d759e0` (design doc). `main` is at `14da5ad` (post Phase 3 merge).

---

## Task 1: Push repo to GitHub

**Type:** User action with assist.

**Step 1 (user, assisted):** Create the GitHub repo.

In a browser, the user goes to https://github.com/new and fills:
- Owner: `CountMack`
- Repository name: `henceco-website`
- Description: "Hence Co. website — Astro + TinaCMS (residential design-build firm, Central NY)"
- Public
- **Do NOT** initialize with README, .gitignore, or license — the local repo already has them.

Click "Create repository."

**Step 2 (assist):** Add remote + push from the worktree's main working directory.

```bash
cd /c/Users/jhenc/CCode
git remote add origin https://github.com/CountMack/henceco-website.git
git push -u origin main
```

Authentication: GitHub will prompt via browser (OAuth) or GitHub CLI. If the user has `gh` installed, `gh auth login` first. If they use HTTPS + PAT, that works too — but OAuth is smoother.

**Step 3: Verify**

```bash
cd /c/Users/jhenc/CCode
git remote -v
# expected:
# origin  https://github.com/CountMack/henceco-website.git (fetch)
# origin  https://github.com/CountMack/henceco-website.git (push)

git log --oneline origin/main -1
# expected: 14da5ad style: enlarge logo across Nav + Footer (~2x)
```

Browser: https://github.com/CountMack/henceco-website should show the code, including `docs/plans/`, `src/`, `public/`, `README.md`.

**Step 4: Push the Phase 4 branch too**

From the Phase 4 worktree:

```bash
cd /c/Users/jhenc/CCode/.claude/worktrees/phase-4-tinacms
git push -u origin claude/phase-4-tinacms
```

**No commit for this task.** Pure setup.

---

## Task 2: Create Tina Cloud project

**Type:** User action with assist.

**Step 1 (user):** Sign up for Tina Cloud.

Navigate to https://app.tina.io/register. Click "Sign up with GitHub." Approve the OAuth scope request (read/write to the `henceco-website` repo only). This creates a free-tier Tina Cloud account tied to the CountMack GitHub identity.

**Step 2 (user):** Create a Tina Cloud project.

In the Tina Cloud dashboard after login:
- Click "Create new project."
- Select the `CountMack/henceco-website` GitHub repo from the list.
- Branch: `claude/phase-4-tinacms` (for development; we'll switch to `main` after Phase 4 merges).
- Project name: `Hence Co.`
- Site URL: `http://localhost:4321` (placeholder; update in Phase 6 when production deploys).
- Click "Create."

**Step 3 (user):** Copy credentials into `.env.local`.

In the new Tina Cloud project's "Configuration" tab, copy:
- `Client ID` → into env var `PUBLIC_TINA_CLIENT_ID`
- `Content Token` → into env var `TINA_TOKEN`

From the Phase 4 worktree:

```bash
cd /c/Users/jhenc/CCode/.claude/worktrees/phase-4-tinacms

cat > .env.local <<'EOF'
# Tina Cloud credentials — see https://app.tina.io
PUBLIC_TINA_CLIENT_ID=<paste client id here>
TINA_TOKEN=<paste content token here>
EOF

# Confirm .env.local is gitignored (should already be from Phase 1)
grep -q "\.env\.local" .gitignore || echo ".env.local" >> .gitignore
```

**Step 4: Verify**

```bash
test -f .env.local && echo "env exists"
grep -c "PUBLIC_TINA_CLIENT_ID" .env.local  # expect 1
grep -c "TINA_TOKEN" .env.local  # expect 1
git check-ignore .env.local  # expected: .env.local (confirms gitignored)
```

**No commit needed for credentials.** If `.gitignore` was updated:

```bash
cd /c/Users/jhenc/CCode/.claude/worktrees/phase-4-tinacms
git add .gitignore
git commit -m "chore: ensure .env.local is gitignored for Tina Cloud credentials"
```

---

## Task 3: Install TinaCMS packages + init Tina

**Files:**
- Modify: `package.json` (add dependencies + scripts)
- Create: `tina/config.ts` (initial scaffold)
- Create: `public/admin/index.html` (Tina generates this, but we confirm the path)

**Step 1: Install packages**

```bash
cd /c/Users/jhenc/CCode/.claude/worktrees/phase-4-tinacms
npm install tinacms @tinacms/cli
```

Expected: both packages resolve, no peer dependency errors. If there's a React version mismatch (Tina needs React 18), install `react` and `react-dom` as peer deps explicitly.

**Step 2: Run `tinacms init` — then STOP and switch to the manual config**

```bash
npx @tinacms/cli init
```

The CLI will ask questions. Answer:
- Framework: **Astro** (or whatever options are presented — if Astro is listed, choose it; otherwise "Other").
- Content path: `src/content`
- Install prompts for npm install again: **skip** (we already did step 1).

After init finishes, `tina/config.ts` will exist with scaffolded content. We'll overwrite it in Task 4 — but keep the `tina/__generated__/` directory Tina created.

**Step 3: Verify `.gitignore` excludes `tina/__generated__/`**

```bash
grep -q "tina/__generated__" .gitignore || echo "tina/__generated__/" >> .gitignore
grep -q "^\.env$" .gitignore || echo ".env" >> .gitignore
```

**Step 4: Confirm Tina CLI is on PATH**

```bash
npx tinacms --version
# expected: a version number (e.g., 2.x.x)
```

**Step 5: Commit packages + gitignore**

```bash
git add package.json package-lock.json .gitignore
git commit -m "feat(tina): install TinaCMS + CLI, configure gitignore"
```

---

## Task 4: Write initial Tina schema matching Phase 3 Zod

**Files:**
- Modify: `tina/config.ts` (replace scaffold with real schema)

**Step 1: Overwrite `tina/config.ts` with the full schema.**

```ts
// tina/config.ts
import { defineConfig } from "tinacms";

const branch = process.env.HEAD || process.env.VERCEL_GIT_COMMIT_REF || "main";

export default defineConfig({
  branch,
  clientId: process.env.PUBLIC_TINA_CLIENT_ID!,
  token: process.env.TINA_TOKEN!,

  build: {
    outputFolder: "admin",
    publicFolder: "public",
  },

  media: {
    tina: {
      mediaRoot: "work",
      publicFolder: "public",
    },
  },

  schema: {
    collections: [
      // 1. Work collection — mirrors src/content.config.ts Zod schema
      {
        name: "work",
        label: "Projects",
        path: "src/content/work",
        format: "md",
        ui: {
          filename: { readonly: false },
        },
        fields: [
          { type: "string", name: "title", label: "Title", required: true },
          { type: "string", name: "category", label: "Category", required: true },
          { type: "string", name: "locale", label: "Locale", required: true },
          { type: "number", name: "year", label: "Year", required: true },
          { type: "string", name: "scope", label: "Scope" },
          { type: "image", name: "heroImage", label: "Hero image", required: true },
          { type: "string", name: "heroAlt", label: "Hero alt text", required: true },
          { type: "string", name: "intro", label: "Intro paragraph", ui: { component: "textarea" } },
          {
            type: "object",
            name: "gallery",
            label: "Gallery",
            list: true,
            ui: { itemProps: item => ({ label: item?.alt || "Gallery image" }) },
            fields: [
              { type: "image", name: "src", label: "Image", required: true },
              { type: "string", name: "alt", label: "Alt text", required: true },
            ],
          },
          {
            type: "object",
            name: "beforeAfter",
            label: "Before / After pairs",
            list: true,
            fields: [
              { type: "image", name: "before", label: "Before image", required: true },
              { type: "string", name: "beforeAlt", label: "Before alt", required: true },
              { type: "image", name: "after", label: "After image", required: true },
              { type: "string", name: "afterAlt", label: "After alt", required: true },
              { type: "string", name: "caption", label: "Caption" },
            ],
          },
          {
            type: "object",
            name: "testimonial",
            label: "Testimonial",
            fields: [
              { type: "string", name: "quote", label: "Quote", ui: { component: "textarea" } },
              { type: "string", name: "attribution", label: "Attribution" },
            ],
          },
          { type: "number", name: "order", label: "Order (grid sequence)", required: true },
          { type: "boolean", name: "featured", label: "Featured on home" },
          { type: "boolean", name: "caseStudy", label: "Case study (only one)" },
          { type: "string", name: "metaDescription", label: "SEO meta description", ui: { component: "textarea" } },
        ],
      },

      // 2. Site settings — single JSON doc
      {
        name: "site",
        label: "Site Settings",
        path: "src/content/site",
        format: "json",
        ui: {
          allowedActions: { create: false, delete: false },
        },
        fields: [
          { type: "string", name: "studioName", label: "Studio name", required: true },
          { type: "string", name: "tagline", label: "Tagline" },
          { type: "number", name: "established", label: "Year established" },
          {
            type: "object",
            name: "contact",
            label: "Contact",
            fields: [
              { type: "string", name: "phone", label: "Phone" },
              { type: "string", name: "email", label: "Email" },
              {
                type: "object",
                name: "address",
                label: "Address",
                fields: [
                  { type: "string", name: "street", label: "Street" },
                  { type: "string", name: "city", label: "City" },
                  { type: "string", name: "state", label: "State" },
                  { type: "string", name: "zip", label: "ZIP" },
                ],
              },
              { type: "string", name: "hours", label: "Hours" },
            ],
          },
          {
            type: "object",
            name: "socials",
            label: "Social links",
            fields: [
              { type: "string", name: "instagram", label: "Instagram URL" },
              { type: "string", name: "facebook", label: "Facebook URL" },
              { type: "string", name: "linkedin", label: "LinkedIn URL" },
              { type: "string", name: "houzz", label: "Houzz URL" },
              { type: "string", name: "pinterest", label: "Pinterest URL" },
            ],
          },
          {
            type: "object",
            name: "footer",
            label: "Footer",
            fields: [
              { type: "string", name: "copyrightLine", label: "Copyright line (optional override)" },
            ],
          },
        ],
      },

      // 3. Pages collection — per-page content with hero + section blocks
      {
        name: "page",
        label: "Pages",
        path: "src/content/pages",
        format: "md",
        ui: {
          allowedActions: { create: false, delete: false },
          filename: { readonly: true },
        },
        fields: [
          { type: "string", name: "title", label: "Page title", required: true },
          { type: "string", name: "metaDescription", label: "Meta description", ui: { component: "textarea" } },
          {
            type: "object",
            name: "hero",
            label: "Hero",
            fields: [
              { type: "string", name: "variant", label: "Variant", options: ["home", "page"], required: true },
              { type: "string", name: "eyebrow", label: "Eyebrow" },
              { type: "string", name: "title", label: "Title", required: true },
              { type: "string", name: "subtitle", label: "Subtitle", ui: { component: "textarea" } },
              { type: "image", name: "image", label: "Background image", required: true },
              {
                type: "object",
                name: "cta",
                label: "CTA (optional, home variant only)",
                fields: [
                  { type: "string", name: "href", label: "Link" },
                  { type: "string", name: "label", label: "Label" },
                ],
              },
            ],
          },
          {
            type: "object",
            name: "featuredStrip",
            label: "Featured strip (home only)",
            fields: [
              { type: "string", name: "eyebrow", label: "Eyebrow" },
              { type: "string", name: "title", label: "Title" },
            ],
          },
          { type: "boolean", name: "caseStudy", label: "Show featured case study (home only)" },
          {
            type: "object",
            name: "sections",
            label: "Sections",
            list: true,
            templates: [
              {
                name: "centeredText",
                label: "Centered text",
                fields: [
                  { type: "string", name: "body", label: "Body (HTML)", ui: { component: "textarea" }, required: true },
                ],
              },
              {
                name: "asymmetricSplit",
                label: "Asymmetric split (image + content)",
                fields: [
                  { type: "string", name: "eyebrow", label: "Eyebrow" },
                  { type: "string", name: "title", label: "Title" },
                  { type: "image", name: "image", label: "Image", required: true },
                  { type: "string", name: "imageAlt", label: "Image alt" },
                  { type: "string", name: "body", label: "Body", ui: { component: "textarea" } },
                  {
                    type: "object",
                    name: "cta",
                    label: "CTA",
                    fields: [
                      { type: "string", name: "href", label: "Link" },
                      { type: "string", name: "label", label: "Label" },
                    ],
                  },
                ],
              },
              {
                name: "threeUpGrid",
                label: "Three-up grid",
                fields: [
                  { type: "string", name: "eyebrow", label: "Eyebrow" },
                  { type: "string", name: "title", label: "Title" },
                  {
                    type: "object",
                    name: "items",
                    label: "Items",
                    list: true,
                    fields: [
                      { type: "string", name: "title", label: "Title" },
                      { type: "string", name: "body", label: "Body", ui: { component: "textarea" } },
                      { type: "string", name: "href", label: "Link" },
                      { type: "image", name: "image", label: "Image" },
                      { type: "string", name: "imageAlt", label: "Image alt" },
                    ],
                  },
                ],
              },
              {
                name: "navyBreak",
                label: "Navy break (CTA block)",
                fields: [
                  { type: "string", name: "eyebrow", label: "Eyebrow" },
                  { type: "string", name: "title", label: "Title" },
                  {
                    type: "object",
                    name: "cta",
                    label: "CTA",
                    fields: [
                      { type: "string", name: "href", label: "Link", required: true },
                      { type: "string", name: "label", label: "Label", required: true },
                    ],
                  },
                ],
              },
              {
                name: "fullBleedQuote",
                label: "Full-bleed quote",
                fields: [
                  { type: "string", name: "quote", label: "Quote", ui: { component: "textarea" }, required: true },
                  { type: "string", name: "attribution", label: "Attribution" },
                ],
              },
              {
                name: "faq",
                label: "FAQ",
                fields: [
                  {
                    type: "object",
                    name: "items",
                    label: "Questions",
                    list: true,
                    fields: [
                      { type: "string", name: "question", label: "Question" },
                      { type: "string", name: "answer", label: "Answer", ui: { component: "textarea" } },
                    ],
                  },
                ],
              },
            ],
          },
        ],
      },
    ],
  },
});
```

**Step 2: Verify Tina schema compiles**

```bash
npx @tinacms/cli build
```

Expected: "Tina schema successfully compiled." No errors. Generates `tina/__generated__/` files.

If the build errors, most likely cause is a typo or a Tina API version change — read the error, fix, retry.

**Step 3: Commit**

```bash
git add tina/config.ts
git commit -m "feat(tina): define schema for work, site, and page collections"
```

---

## Task 5: Extend Zod schema for `site` and `page` collections

**Files:**
- Modify: `src/content.config.ts`

**Step 1: Replace `src/content.config.ts` with the extended schema.**

```ts
import { defineCollection, z } from "astro:content";
import { glob, file } from "astro/loaders";

// ---- existing work collection (unchanged logic, just preserved) ----
const workImage = z.string().regex(/^\/work\//, {
  message: "Image path must start with /work/<slug>/ — copy placeholders into public/work/<slug>/ if needed.",
});

const work = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/work" }),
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

// ---- site settings (single JSON file) ----
const site = defineCollection({
  loader: file("./src/content/site/settings.json"),
  schema: z.object({
    studioName: z.string(),
    tagline: z.string().optional(),
    established: z.number().int().optional(),
    contact: z.object({
      phone: z.string().optional(),
      email: z.string().optional(),
      address: z.object({
        street: z.string().optional(),
        city: z.string().optional(),
        state: z.string().optional(),
        zip: z.string().optional(),
      }).optional(),
      hours: z.string().optional(),
    }).optional(),
    socials: z.object({
      instagram: z.string().optional(),
      facebook: z.string().optional(),
      linkedin: z.string().optional(),
      houzz: z.string().optional(),
      pinterest: z.string().optional(),
    }).optional(),
    footer: z.object({
      copyrightLine: z.string().optional(),
    }).optional(),
  }),
});

// ---- pages collection (per-page content with hero + sections) ----

// Re-usable sub-schemas
const heroSchema = z.object({
  variant: z.enum(["home", "page"]),
  eyebrow: z.string().optional(),
  title: z.string(),
  subtitle: z.string().optional(),
  image: z.string(),
  imageAlt: z.string().optional(),
  cta: z.object({
    href: z.string(),
    label: z.string(),
  }).optional(),
});

const ctaSchema = z.object({
  href: z.string(),
  label: z.string(),
}).optional();

const sectionSchema = z.discriminatedUnion("type", [
  z.object({
    type: z.literal("centeredText"),
    body: z.string(),
  }),
  z.object({
    type: z.literal("asymmetricSplit"),
    eyebrow: z.string().optional(),
    title: z.string().optional(),
    image: z.string(),
    imageAlt: z.string().optional(),
    body: z.string().optional(),
    cta: ctaSchema,
  }),
  z.object({
    type: z.literal("threeUpGrid"),
    eyebrow: z.string().optional(),
    title: z.string().optional(),
    items: z.array(z.object({
      title: z.string().optional(),
      body: z.string().optional(),
      href: z.string().optional(),
      image: z.string().optional(),
      imageAlt: z.string().optional(),
    })),
  }),
  z.object({
    type: z.literal("navyBreak"),
    eyebrow: z.string().optional(),
    title: z.string().optional(),
    cta: z.object({
      href: z.string(),
      label: z.string(),
    }),
  }),
  z.object({
    type: z.literal("fullBleedQuote"),
    quote: z.string(),
    attribution: z.string().optional(),
  }),
  z.object({
    type: z.literal("faq"),
    items: z.array(z.object({
      question: z.string(),
      answer: z.string(),
    })),
  }),
]);

const page = defineCollection({
  loader: glob({ pattern: "*.md", base: "./src/content/pages" }),
  schema: z.object({
    title: z.string(),
    metaDescription: z.string().optional(),
    hero: heroSchema,
    featuredStrip: z.object({
      eyebrow: z.string().optional(),
      title: z.string().optional(),
    }).optional(),
    caseStudy: z.boolean().optional(),
    sections: z.array(sectionSchema).default([]),
  }),
});

export const collections = { work, site, page };
```

**Step 2: Verify it compiles (but with no site/pages data yet it should warn, not fail)**

```bash
npm run build
```

Expected: build succeeds with warnings about missing `site` and `page` collection entries. Those are the next tasks.

**Step 3: Commit**

```bash
git add src/content.config.ts
git commit -m "feat(tina): extend Zod schema with site and page collections"
```

---

## Task 6: Seed `site/settings.json`

**Files:**
- Create: `src/content/site/settings.json`

**Step 1: Create the initial settings file with real known values**

```bash
mkdir -p src/content/site
```

```json
{
  "studioName": "Hence Co.",
  "tagline": "Design / Build / Renew",
  "established": 1998,
  "contact": {
    "phone": "315-555-1234",
    "email": "hello@henceco.com",
    "address": {
      "street": "",
      "city": "DeWitt",
      "state": "NY",
      "zip": ""
    },
    "hours": "By appointment"
  },
  "socials": {
    "instagram": "",
    "facebook": "",
    "linkedin": "",
    "houzz": "",
    "pinterest": ""
  },
  "footer": {
    "copyrightLine": ""
  }
}
```

Save at `src/content/site/settings.json`.

> Note: phone, email, address, socials are all placeholders from Phase 2.5 memory. Owner replaces with real values via Tina in Phase 5.

**Step 2: Verify build picks it up cleanly**

```bash
npm run build
```

Expected: `[content]` logs include syncing the `site` collection. No schema errors.

**Step 3: Commit**

```bash
git add src/content/site/settings.json
git commit -m "feat(tina): seed site/settings.json with current placeholders"
```

---

## Task 7: Seed the 7 page content files

**Files:**
- Create: `src/content/pages/home.md`
- Create: `src/content/pages/about.md`
- Create: `src/content/pages/contact.md`
- Create: `src/content/pages/process.md`
- Create: `src/content/pages/relocating.md`
- Create: `src/content/pages/work.md`
- Create: `src/content/pages/404.md`

Each file encodes the current hard-coded copy from its corresponding Astro page.

**Step 1: `src/content/pages/home.md`**

```yaml
---
title: "Hence Co. — Design Build, Since 1998"
metaDescription: "Residential design-build in Central New York. Kitchens, whole-home renovations, additions. Since 1998."
hero:
  variant: home
  eyebrow: "Design / Build / Renew"
  title: "Design-build for homes in Central New York."
  subtitle: "Thoughtful renovations and additions, delivered under one roof — since 1998."
  image: /placeholders/hero.jpg
  imageAlt: ""
  cta:
    href: /contact
    label: "Start a Project"
featuredStrip:
  eyebrow: "Selected Work"
  title: "Recent projects."
caseStudy: true
sections:
  - type: threeUpGrid
    eyebrow: "Our Process"
    title: "How we work."
    items:
      - title: "01 · Concept"
        body: "We start with listening — your routines, your constraints, the feel you want."
        href: /process
      - title: "02 · Preconstruction"
        body: "Drawings, selections, and a detailed budget you can trust before we break ground."
        href: /process
      - title: "03 · Construction"
        body: "One team, one schedule, one point of accountability from demo through punch list."
        href: /process
  - type: asymmetricSplit
    eyebrow: "About"
    title: "A family of builders, since 1998."
    image: /placeholders/about.jpg
    imageAlt: ""
    body: "For nearly three decades we've helped Central New York families shape homes around how they actually live. Design and build under one roof means fewer surprises, cleaner decisions, and a single team accountable from the first sketch to the last coat of paint."
    cta:
      href: /about
      label: "More about us"
  - type: navyBreak
    eyebrow: "Begin"
    title: "Ready to start a project?"
    cta:
      href: /contact
      label: "Begin a Project"
---
```

**Step 2: `src/content/pages/work.md`**

```yaml
---
title: "Work — Hence Co."
metaDescription: "Selected renovations, additions, and whole-home rebuilds across Central New York."
hero:
  variant: page
  eyebrow: "Selected Work"
  title: "Selected work."
  subtitle: "Renovations, additions, and whole-home rebuilds across Central New York."
  image: /placeholders/hero-work.jpg
  imageAlt: ""
sections:
  - type: centeredText
    body: "<p>A small, intentional portfolio — every project a collaboration between client, designer, and builder.</p>"
  - type: navyBreak
    title: "Begin a Project"
    cta:
      href: /contact/
      label: "Begin a Project"
---
```

**Step 3: `src/content/pages/about.md`**

Read the current `src/pages/about.astro` and extract:
- `title` attribute of `<DefaultLayout>` → `title` frontmatter
- `Hero` props → `hero` frontmatter
- Each `<AsymmetricSplit>`, `<ThreeUpGrid>`, `<NavyBreak>`, etc. in order → `sections[]` array

Format as shown in Step 1 for other pages. Match the current copy exactly — this is a content extraction, not a rewrite.

**Step 4: `src/content/pages/contact.md`**

Same as Step 3 for `src/pages/contact.astro`.

**Step 5: `src/content/pages/process.md`**

Same for `src/pages/process.astro`.

**Step 6: `src/content/pages/relocating.md`**

Same for `src/pages/relocating.astro`.

**Step 7: `src/content/pages/404.md`**

Same for `src/pages/404.astro`. The 404 page likely has minimal content — just a hero and maybe one centeredText.

**Step 8: Verify**

```bash
npm run build
```

Expected: no Zod validation errors on any of the 7 page files. Build succeeds.

If any page errors, fix the frontmatter to match the Zod schema — common mistakes:
- Missing required `hero.variant` field
- `sections[n].type` typo (must be one of: centeredText, asymmetricSplit, threeUpGrid, navyBreak, fullBleedQuote, faq)

**Step 9: Commit**

```bash
git add src/content/pages/
git commit -m "feat(tina): seed 7 page content files with current page copy"
```

---

## Task 8: Build `SectionRenderer.astro`

**Files:**
- Create: `src/components/SectionRenderer.astro`

**Step 1: Write the component**

```astro
---
import CenteredText from "./CenteredText.astro";
import AsymmetricSplit from "./AsymmetricSplit.astro";
import ThreeUpGrid from "./ThreeUpGrid.astro";
import NavyBreak from "./NavyBreak.astro";
import FullBleedQuote from "./FullBleedQuote.astro";
import FAQ from "./FAQ.astro";

interface Props {
  sections: any[];
}

const { sections } = Astro.props;
---
{sections.map(s => {
  if (s.type === "centeredText") {
    return <CenteredText><Fragment set:html={s.body} /></CenteredText>;
  }
  if (s.type === "asymmetricSplit") {
    return (
      <AsymmetricSplit
        eyebrow={s.eyebrow}
        title={s.title}
        image={s.image}
        imageAlt={s.imageAlt ?? ""}
        cta={s.cta}
      >
        <Fragment set:html={s.body ? `<p>${s.body}</p>` : ""} />
      </AsymmetricSplit>
    );
  }
  if (s.type === "threeUpGrid") {
    return <ThreeUpGrid eyebrow={s.eyebrow} title={s.title} items={s.items} />;
  }
  if (s.type === "navyBreak") {
    return <NavyBreak eyebrow={s.eyebrow} title={s.title} cta={s.cta} />;
  }
  if (s.type === "fullBleedQuote") {
    return <FullBleedQuote quote={s.quote} attribution={s.attribution} />;
  }
  if (s.type === "faq") {
    return <FAQ items={s.items} />;
  }
  throw new Error(`Unknown section type: ${s.type}`);
})}
```

> Note: `AsymmetricSplit` and `FullBleedQuote`, `FAQ` may have slightly different prop shapes from the current ones. Inspect `src/components/AsymmetricSplit.astro`, `FullBleedQuote.astro`, `FAQ.astro` and adapt prop names if needed. The important thing is that **the existing component API is preserved** — just add the mapping.

**Step 2: Verify build**

```bash
npm run build
```

Expected: build succeeds. Nothing uses `SectionRenderer` yet (Task 10+ does), so no render verification yet — only file parses.

**Step 3: Commit**

```bash
git add src/components/SectionRenderer.astro
git commit -m "feat(tina): SectionRenderer dispatches typed sections to components"
```

---

## Task 9: Refactor `Footer.astro` to read from `site` settings

**Files:**
- Modify: `src/components/Footer.astro`

**Step 1: Read the current Footer**

```bash
cat src/components/Footer.astro
```

Note every hard-coded string (studio name, address, phone, email, social links, copyright line).

**Step 2: Refactor to use `getEntry("site", "settings")`**

In the component frontmatter:

```astro
---
import { getEntry } from "astro:content";
const settings = await getEntry("site", "settings");
const s = settings.data;
const year = new Date().getFullYear();
const copyright = s.footer?.copyrightLine || `© ${year} ${s.studioName}. All rights reserved.`;
---
```

In the markup, replace hard-coded values with references:
- `{s.studioName}` for "Hence Co."
- `{s.contact?.phone}` for phone number
- `{s.contact?.email}` for email
- `{s.contact?.address?.city}, {s.contact?.address?.state}` for location line
- `{copyright}` for the copyright line
- Social links — only render if the URL is truthy:
  ```astro
  {s.socials?.instagram && <a href={s.socials.instagram}>Instagram</a>}
  ```

**Step 3: Verify build + visual**

```bash
npm run build
```

Confirm no errors. Then:

```bash
npm run dev
```

Open http://localhost:4321/ — scroll to footer. Confirm phone/email/address/socials render. They should match the seed data from Task 6.

**Step 4: Commit**

```bash
git add src/components/Footer.astro
git commit -m "feat(tina): Footer reads from site settings collection"
```

---

## Task 10: Refactor `src/pages/index.astro` to read from `pages.home`

**Files:**
- Modify: `src/pages/index.astro`

**Step 1: Rewrite wholesale.**

```astro
---
import { getEntry, getCollection } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import ProjectCard from "../components/ProjectCard.astro";
import FeaturedCaseStudy from "../components/FeaturedCaseStudy.astro";
import Eyebrow from "../components/Eyebrow.astro";
import SectionRenderer from "../components/SectionRenderer.astro";

const page = await getEntry("page", "home");
const d = page.data;

const all = await getCollection("work");
const featured = all
  .filter(p => p.data.featured)
  .sort((a, b) => a.data.order - b.data.order)
  .slice(0, 3);

const caseStudyMatches = all.filter(p => p.data.caseStudy);
if (caseStudyMatches.length > 1) {
  throw new Error(
    `Multiple projects have caseStudy: true — only one allowed. Found: ${caseStudyMatches.map(p => p.id).join(", ")}`
  );
}
const caseStudyProject = caseStudyMatches[0];

if (featured.length < 3 || featured.length > 6) {
  console.warn(`[build] featured: true count is ${featured.length}; target is 3\u20136.`);
}
---
<DefaultLayout title={d.title} description={d.metaDescription}>
  <Hero {...d.hero} />

  {d.featuredStrip && featured.length > 0 && (
    <section class="featured-strip">
      <div class="container">
        <header class="featured-strip__head">
          {d.featuredStrip.eyebrow && <Eyebrow>{d.featuredStrip.eyebrow}</Eyebrow>}
          {d.featuredStrip.title && <h2 class="featured-strip__title">{d.featuredStrip.title}</h2>}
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
  )}

  {d.caseStudy && caseStudyProject && <FeaturedCaseStudy project={caseStudyProject} />}

  <SectionRenderer sections={d.sections} />
</DefaultLayout>

<style>
.featured-strip { padding: var(--sp-section) 0; background: var(--color-bg); }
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
  font-family: var(--font-label);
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

**Step 2: Verify**

```bash
npm run build
npm run dev
```

Open http://localhost:4321/. Visually confirm:
- Hero title, subtitle, CTA match the seed `home.md`
- 3 featured project tiles render
- FeaturedCaseStudy block renders below tiles
- Process 3-up grid, About split, NavyBreak CTA all render (from `sections[]`)

Compare against a screenshot of the previous home page (or memory) — should be visually identical aside from any minor textual differences you introduced in the seed file.

**Step 3: Commit**

```bash
git add src/pages/index.astro
git commit -m "feat(tina): home page reads from pages.home collection"
```

---

## Task 11: Refactor other pages (about, contact, process, relocating, work, 404)

**Files:**
- Modify: `src/pages/about.astro`
- Modify: `src/pages/contact.astro`
- Modify: `src/pages/process.astro`
- Modify: `src/pages/relocating.astro`
- Modify: `src/pages/work.astro`
- Modify: `src/pages/404.astro`

Each page follows the same pattern. `/work` keeps its project-collection query (for the grid); the others are simpler.

**Step 1: Template for a generic page (about, process, relocating, 404)**

```astro
---
import { getEntry } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import SectionRenderer from "../components/SectionRenderer.astro";

const page = await getEntry("page", "about");  // <- change slug per page
const d = page.data;
---
<DefaultLayout title={d.title} description={d.metaDescription}>
  <Hero {...d.hero} />
  <SectionRenderer sections={d.sections} />
</DefaultLayout>
```

Use this template for: `about`, `process`, `relocating`, `404`. Change the `getEntry("page", "…")` slug each time.

**Step 2: `/work` keeps its project grid**

```astro
---
import { getEntry, getCollection } from "astro:content";
import DefaultLayout from "../layouts/DefaultLayout.astro";
import Hero from "../components/Hero.astro";
import WorkGrid from "../components/WorkGrid.astro";
import SectionRenderer from "../components/SectionRenderer.astro";

const page = await getEntry("page", "work");
const d = page.data;
const projects = await getCollection("work");
---
<DefaultLayout title={d.title} description={d.metaDescription}>
  <Hero {...d.hero} />

  {/* First section (centeredText intro) renders BEFORE the grid */}
  {d.sections.filter(s => s.type === "centeredText").length > 0 && (
    <SectionRenderer sections={d.sections.filter(s => s.type === "centeredText")} />
  )}

  <WorkGrid projects={projects} />

  {/* Any other sections (e.g., navyBreak CTA) render AFTER the grid */}
  <SectionRenderer sections={d.sections.filter(s => s.type !== "centeredText")} />
</DefaultLayout>
```

This preserves the current `/work` shape: intro → grid → CTA. The section ordering heuristic is "centeredText first, everything else last."

> Pragmatic tradeoff: this hard-codes a section-order assumption into the Astro file. If the owner later wants a `navyBreak` between the intro and the grid, this page would need a code change. Acceptable for Phase 4 — `/work` is structurally fixed and should stay that way.

**Step 3: `/contact` may have a form element**

If `src/pages/contact.astro` currently includes a `<form>` with hard-coded fields, keep the form hard-coded — forms are UX, not content. Refactor only the surrounding copy (hero, any intro paragraphs, any CTAs) to read from the `pages` collection. The form element stays as-is.

**Step 4: Verify each page**

```bash
npm run build
```

Expected: all 7 pages build cleanly (plus the 9 project detail pages from Phase 3 = 16 total + sitemap).

```bash
npm run dev
```

Visit each page in the browser, compare against memory/screenshots. Visually identical.

**Step 5: Commit per page**

```bash
git add src/pages/about.astro
git commit -m "feat(tina): about page reads from pages.about collection"

git add src/pages/contact.astro
git commit -m "feat(tina): contact page reads from pages.contact collection (form stays)"

git add src/pages/process.astro
git commit -m "feat(tina): process page reads from pages.process collection"

git add src/pages/relocating.astro
git commit -m "feat(tina): relocating page reads from pages.relocating collection"

git add src/pages/work.astro
git commit -m "feat(tina): work index reads from pages.work collection"

git add src/pages/404.astro
git commit -m "feat(tina): 404 page reads from pages.404 collection"
```

6 small commits. Easier to revert a single page's refactor if something goes wrong.

---

## Task 12: Update package.json scripts

**Files:**
- Modify: `package.json`

**Step 1: Add/modify scripts**

```json
{
  "scripts": {
    "dev": "astro dev",
    "dev:tina": "tinacms dev -c \"astro dev\"",
    "build": "tinacms build && astro build",
    "preview": "astro preview",
    "astro": "astro"
  }
}
```

Key changes:
- `dev:tina` runs the Tina local GraphQL server concurrently with Astro via the `-c` flag
- `build` now runs `tinacms build` first (regenerates types + validates schema) then `astro build`

**Step 2: Test both scripts**

```bash
npm run build
```

Expected: `tinacms build` step runs first ("Tina schema compiled"), then `astro build` runs ("16 pages built in Xs"). Total build time may be ~5-10s longer than before. No errors.

```bash
npm run dev:tina
```

Expected: Two servers start, logged interleaved in the terminal. Tina GraphQL on `localhost:4001`, Astro on `localhost:4321`. Navigate to `localhost:4321/admin` — you should see a Tina login screen.

Kill the dev server with Ctrl+C when verified.

**Step 3: Commit**

```bash
git add package.json
git commit -m "feat(tina): add dev:tina script, make build run tinacms build first"
```

---

## Task 13: Interactive smoke test — verify Tina admin + edit flow

**Type:** Interactive verification. No code changes.

**Step 1: Start dev server**

```bash
npm run dev:tina
```

**Step 2: Open admin**

Browser: http://localhost:4321/admin

Expected: Tina login screen. Click "Log in with Tina Cloud." GitHub OAuth flow (approve if first time). Land in the admin UI.

**Step 3: Verify collections are visible**

In the admin sidebar, you should see:
- Pages (7 entries)
- Projects (9 entries, matching the 9 seed projects)
- Site Settings (1 entry)

Click each to confirm the form loads with the current data from the markdown / JSON files.

**Step 4: Edit a page and verify save**

- Open Pages → home.
- Change the hero title from "Design-build for homes in Central New York." to "TEST — remove after smoke test."
- Click Save.
- Tina should commit the change locally (check `git status` in another terminal — `src/content/pages/home.md` modified).
- Navigate to `localhost:4321/` in another tab. Reload. The new hero title should render.

**Step 5: Revert the test edit**

```bash
git checkout -- src/content/pages/home.md
```

Confirm the home page hero returns to the original text.

**Step 6: Edit site settings and verify**

- Open Site Settings.
- Change phone to "315-TEST-0000."
- Save.
- Navigate to any page. Footer should show the new phone.
- Revert: `git checkout -- src/content/site/settings.json`.

**Step 7: Upload an image to a project**

- Open Projects → Sample Kitchen Renovation.
- In the Gallery section, click the image picker on one entry.
- Upload a new JPEG from disk (any image).
- Save.
- Confirm: `ls public/work/sample-kitchen-fayetteville/` now contains the new file. The project detail page `/work/sample-kitchen-fayetteville/` shows the new image in the gallery.
- Revert: delete the new file + `git checkout -- src/content/work/sample-kitchen-fayetteville.md`.

**Step 8: Kill dev server**

Ctrl+C.

**Step 9: Report results**

No commit for this task — pure verification. Document any issues encountered for follow-up.

---

## Task 14: README + progress memory update

**Files:**
- Modify: `README.md`
- Modify: `C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\memory\redesign-2026-progress.md`

**Step 1: Add Phase 4 section to README**

Create or extend `README.md` with:

```markdown
## Editing content (CMS)

1. Start dev server: `npm run dev:tina`
2. Open http://localhost:4321/admin
3. Log in with GitHub (via Tina Cloud)
4. Edit any page, project, or site setting visually. Save.
5. Changes write to files in `src/content/` and `public/work/`.
6. Refresh `localhost:4321/<path>` to preview.
7. Commit + push when ready to publish.

In production (Phase 6+), `/admin` at the live URL does the same thing, and saves commit directly to `main`.

## Scripts

- `npm run dev` — Astro dev server only (no CMS)
- `npm run dev:tina` — Astro + Tina GraphQL server (for CMS work)
- `npm run build` — Production build (Tina schema + Astro)
- `npm run preview` — Preview the built site locally
```

**Step 2: Update progress memory**

Amend `C:\Users\jhenc\.claude\projects\C--Users-jhenc-CCode\memory\redesign-2026-progress.md` with:

- Status line → "Phase 4 TinaCMS COMPLETE (YYYY-MM-DD)"
- Add "What Phase 4 delivered" section: Tina Cloud project connected to GitHub, three Tina+Zod collections (site/pages/work), SectionRenderer, 7 page files refactored to read from collections, Footer reads site settings, admin at /admin works end-to-end
- Move Phase 4 from "Next phases" to "Done"
- Phase 5 is now next-to-plan (content load — remaining copy, real photography, real phone/email/trade associations)
- Include `dev:tina` and `build` command changes in the Node detail section
- Note any Tina-specific surprises learned (e.g., schema API quirks, env var names)

**Step 3: Commit**

```bash
git add README.md
git commit -m "docs(phase-4): document dev:tina and admin URL in README"
```

Progress memory lives outside the repo — no commit needed.

---

## Summary of expected commits

After Task 14:

1. Task 2 (optional): `chore: ensure .env.local is gitignored for Tina Cloud credentials`
2. Task 3: `feat(tina): install TinaCMS + CLI, configure gitignore`
3. Task 4: `feat(tina): define schema for work, site, and page collections`
4. Task 5: `feat(tina): extend Zod schema with site and page collections`
5. Task 6: `feat(tina): seed site/settings.json with current placeholders`
6. Task 7: `feat(tina): seed 7 page content files with current page copy`
7. Task 8: `feat(tina): SectionRenderer dispatches typed sections to components`
8. Task 9: `feat(tina): Footer reads from site settings collection`
9. Task 10: `feat(tina): home page reads from pages.home collection`
10. Task 11 (6 commits): one per page refactor
11. Task 12: `feat(tina): add dev:tina script, make build run tinacms build first`
12. Task 14: `docs(phase-4): document dev:tina and admin URL in README`

~15 commits total.

---

## Open questions flagged for mid-implementation review

- **Tina schema ↔ Zod schema drift.** Both schemas are hand-maintained in parallel. If you edit one, update the other. If this becomes painful, consider a shared TypeScript source with a transformer — out of scope for Phase 4.
- **Section type whitelist is tight.** Six section types cover current pages. Adding a seventh (e.g., "video embed") is a three-file change: Tina template in `tina/config.ts`, Zod discriminator entry in `src/content.config.ts`, render case in `SectionRenderer.astro`. Plus the Astro component itself if new.
- **Section ordering on `/work` is hard-coded** (intro before grid, everything else after). Acceptable for Phase 4 but flagged for future refactor if the owner ever wants flexibility there.
- **Form on `/contact` stays hard-coded.** Form fields and Formspree action URL remain in Astro. This is correct for Phase 4 but Phase 5 should verify the Formspree endpoint (`mlgprkbg` per memory) is still active.
- **Tina Cloud branch config.** Set to `claude/phase-4-tinacms` during dev; must switch to `main` in the Tina Cloud UI before Phase 4 merges.
- **Image upload path convention.** Tina's media config is set to `mediaRoot: "work"` which matches the existing `/public/work/` pattern. New projects will upload their hero/gallery to the right folder automatically. But if the user uploads a project image while editing a non-Project content file (e.g., trying to use a project photo in a page hero), the upload will still go under `/work/` — intentional, but worth noting.
- **The Phase 4 branch is `claude/phase-4-tinacms`** on a new worktree; the old `brave-ellis-4c65c6` worktree is stale and should be cleaned up after session end.

---

## Out-of-scope reminders (deferred)

- Real content replacement (Phase 5)
- Deployment pipeline to Network Solutions or an alternative host (Phase 6)
- Image optimization / responsive srcsets (Phase 5 or 6)
- Multi-user CMS access
- Draft/review workflow
- Analytics + form handling
- Migration to Cloudinary or external media (Phase 5 revisit)
