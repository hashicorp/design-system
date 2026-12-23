# Initial prompt for Carbon v12 initial spike and problem space exploration

The file `ai-plans/project-carbon-v12/initial-spike-problem-space-exploration/v12-next-tokens-notes.md` is a dump of a couple of separate sessions, where I started to investigate now the `v12/next` tokens and defined, processed, and consumed in the `carbon-design-system/carbon` repo (available at `~/src/ibm/carbon`). Use it as starting point, for initial context, but don't assume things said in such document are necessarily true (check things, if you pick from it).

In particular, the complex part was around understanding how the new tokens defined in `~/src/ibm/carbon/packages/themes/tokens/next` are distributed via packages like `@carbon/styles` and `@carbon/themes`, and if/how theu are consumed in the `@carbon/web-components@v12-alpha` and/or `@carbon/web-components@v12-beta`.

---

OK, now let's move to the current session. I want to come up with a plan to extend the current design tokens pipeline (`packages/tokens`) to include Carbon `v12/next` tokens in terms of extraction and consumption.

What I want you to do is to come up with a plan. Ask questions if something is not clear. Do not make assumptions. Ask me access to folders/files that may help you in building a proper context when building the initial plan that should be stored in the `ai-plans/project-carbon-v12/initial-spike-problem-space-exploration/initial-plan` folder.

During our questions/answers back and forth iterations, keep the initial plan file updated.

I like to work by exploring the problem space, little by little, so I am OK with an initial plan that is not 100% defined, but is oriented to the incremenental exploration of what we don't know yet. Essentially a list of things that we have to understand/explore, building on top of one another.

## Carbon v12 tokens extraction

Relevant files
- script `packages/tokens/scripts/extract-carbon-tokens.ts`
- extracted files `packages/tokens/src/carbon-extracted/`

We want to understand
- if/how it would be possible to include both the `v11` and `v12-alpha` or `v12-beta` packages as dependencies in the `packages/tokens`, so we can extract Carbon tokens from both.
- if it's better to consume the `v12-alpha` or the `v12-beta` (at the moment my understanding is that there are no significative differences)
- what are the new things and the changes to the tokens that have been introduced in `v12/next` that we have to resolve in order to be able to extract them correctly (eg. OKHLC color definitions, tokens removed/renamed, etc)

In the plan we need to decide how to:
- update the script `packages/tokens/scripts/extract-carbon-tokens.ts` (and its "parts") to support a parallel extraction pipeline for a different target package/folder (without duplicating things)
- extract the `v12` tokens to a separate folder `carbon-v12-extracted` (so the `carbon-extracted` should be renamed to `carbon-v11-extracted`)
- take into account the changes to the `v12/next` tokens mentioned above


## Extracted Carbon v12 tokens consumption (aliasing)

Relevant files
- tokens source files (`packages/tokens/src`)

We want to understand
- for every token that has a `$modes` property we want to add two new keys, `v12-light` and `v12-dark`
- initially, we want to use as values the `cds-g0` for the `v12-light` and `cds-g100` for the `v12-dark`;

In the plan we need to decide how to:
- for the tokens that have `cds-g0 → v12-light` and `cds-g100 → v12-dark` entries that alias an extracted Carbon v11 token (eg. `carbon.color.blue.80` or `{carbon.themes.g100.borderStrong01}`) and point to a Carbon v12 token instead.


## Updated HDS tokens with `v12-light/dark` modes processing

Relevant files
- script (`packages/tokens/scripts/build.ts`)

We want to understand
- what will likely need to be changed (without making the changes yet)
- how we can handle the OKLHC colors, preserving them as values, but also finding a way to generate fallbacks as well (via post-processing)

This part is less clear in my mind, because a lot depends on what we discover in the previous parts of the exploration plan.

## Open questions

- Should we use the `@carbon-design-system/carbon` repo as submodule so we can reuse some of the existing logic (eg. compute the fallback for the OKHLC colors)?