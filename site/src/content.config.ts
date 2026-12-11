import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';
import { docsSchema } from '@astrojs/starlight/schema';

/**
 * Content lives deliberately outside the code folder (../content, CC BY-NC-SA 4.0).
 * The code in this folder is GPL-3.0-or-later.
 */
export const collections = {
  docs: defineCollection({
    loader: glob({ base: '../content', pattern: '**/*.{md,mdx}' }),
    schema: docsSchema({
      extend: z.object({
        /** Identifier for progress, quiz and prep script. A page without it is not a learning unit. */
        unit: z.string().regex(/^[a-z0-9-]+$/).optional(),
        /** LPI objectives covered by this unit, e.g. ["2.3", "2.4"] (provisional, see docs/konzept.md) */
        objectives: z.array(z.string()).optional(),
        /** Environments in which the unit works */
        environments: z.array(z.enum(['browser', 'pi', 'own'])).optional(),
        /** Environment in which the unit works best */
        bestEnv: z.enum(['browser', 'pi', 'own']).optional(),
        /** Entry ids of units that are helpful beforehand, e.g. "lernen/dateien-verzeichnisse" */
        prerequisites: z.array(z.string()).optional(),
        /** Estimated self-study time shown to learners, e.g. "ca. 45 Minuten" */
        duration: z.string().optional(),
      }),
    }),
  }),
};
