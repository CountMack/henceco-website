import { defineCollection, z } from "astro:content";
import { glob } from "astro/loaders";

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

export const collections = { work };
