# Carbon v12 (`next`) Tokens Spike — Incremental Exploration Plan

## 1. Problem Statement & Exploration Approach

We want to extend `@hashicorp/design-system-tokens` (`packages/tokens`) to:
1. Extract Carbon `v12` (`v12-beta`) tokens alongside Carbon `v11` tokens into symmetrical folders (`packages/tokens/src/carbon-v11-extracted/` under root key `"carbon-v11"` and `packages/tokens/src/carbon-v12-extracted/` under root key `"carbon-v12"`) without duplicating pipeline logic.
2. Add two new modes — `v12-light` and `v12-dark` — to every HDS token carrying a `$modes` object, initially seeded from `cds-g0` and `cds-g100` respectively, and repoint Carbon v11 aliases to Carbon v12 equivalents where available.
3. Understand and design the `packages/tokens/scripts/build.ts` updates needed to build `v12-light` and `v12-dark` while **preserving `oklch(...)` color values** and **generating sRGB fallbacks via post-processing**.

Because Carbon v12 `next` theming is still a preview (`tokens/next` defines 71 foundational tokens in OKLCH vs 234 classic theme tokens plus component token sets), this plan is organized as **incremental exploration phases**, where findings from each step directly inform the design of the next.

---

## 2. Verified Findings So Far

### 2.1 Verified in `~/src/ibm/carbon` & npm Registry (`v12-alpha` vs `v12-beta`)
- **`v12-beta` supersedes `v12-alpha` (verified via npm publish timestamps & `remotes/origin/next`)**:
  - `v12-alpha` froze on its last cut (`@carbon/themes@12.0.0-alpha.12`, before `v12-beta.0` launched). All active v12 releases from Carbon's `next` branch now publish to the **`v12-beta`** dist-tag:
    - `@carbon/colors`: `12.0.0-beta.2`
    - `@carbon/layout`: `12.0.0-beta.2`
    - `@carbon/motion`: `12.0.0-beta.3`
    - `@carbon/themes`: `12.0.0-beta.2`
    - `@carbon/type`: `12.0.0-beta.2`
    - (`@carbon/web-components`: `3.0.0-beta.18`)
  - **Versioning lifecycle strategy**: Consume **`v12-beta`** (pinned to exact versions) for now, keeping the setup ready to switch to **`v12-rc`** (or equivalent pre-release tag) later, and upon Carbon v12 GA point `v12` to `latest` while keeping `v11` pinned to a fixed `11.x` version.
- **Exact v11 → v12 diffs across the 5 Carbon token packages (verified via `git diff main..remotes/origin/next` & tarball inspection)**:
  - **`@carbon/colors`**: Ships `tokens/colors.tokens.json` in tarball; JS `colors` palette keys and hex values are identical to v11. *(Note: in `colors.tokens.json`, `black` and `white` are top-level tokens rather than `black.100` / `white.0`, and `*Hover` swatches are colocated inside each color family.)*
  - **`@carbon/layout`**: Ships `tokens/layout.tokens.json` in tarball; adds **`borderRadius`** (`border-radius-00`, `02`, `04`, `08`, `16`, `24`, `max`) and `2XLarge` (`size-2xl`) compared to HDS's currently extracted v11 set (`^11.56.0`). All v12 component shape updates in `docs/migration/v12.md` rely on these `border-radius-*` tokens. *(Note: `layout.tokens.json` omits `breakpoints` and `base-unit`, which remain in JS `src/index.ts`, and uses `rem` `{ value, unit }` objects + `spacing-01` / `size-xs` key names.)*
  - **`@carbon/motion`**: Ships `tokens/motion.tokens.json` and `tokens/surfaces.tokens.json` in tarball; only package with breaking v11 → v12 changes on `origin/next`:
    - Removes deprecated v10 JS/Sass aliases (`fast01`..`slow02`).
    - Adds new durations (`fast.00` = `40ms`, `moderate.03` = `300ms`, `slow.03` = `660ms`).
    - **Updates existing duration & easing values in v12**: `fast.01` (`70ms` → `80ms`), `fast.02` (`110ms` → `120ms`), `moderate.01` (`150ms` → `160ms`), `moderate.02` (`240ms` → `220ms`), `slow.02` (`700ms` → `520ms`), and updates easing cubic-bezier curves (e.g. `standard.productive` `[0.2, 0, 0.38, 0.9]` → `[0.4, 0, 0.2, 1]`).
  - **`@carbon/type`**: **Ships NO `tokens/` folder in `12.0.0-beta.2`** (still 100% authored in `src/*.ts`, unchanged between `main` and `origin/next`). HDS currently has 132+ `{carbon.typography.*}` alias references across 13 files.
  - **`@carbon/themes`**:
    - Ships `tokens/next/themes/{light,dark}/theme.tokens.json` (plus `themes.resolver.json` and classic `tokens/themes/**`) in tarball.
    - `tokens/next/themes/{light,dark}/theme.tokens.json` contains **71 foundational tokens** per theme in DTCG 2025.10 format:
      ```json
      "layer-01": {
        "$type": "color",
        "$value": { "colorSpace": "oklch", "components": [0.97, 0.004, 262], "hex": "#f4f5f8" },
        "$description": "Contextual surface for surface context 1.",
        "$extensions": { "com.ibm.carbon": { "status": "confirmed", "source": { "type": "fixed" } } }
      }
      ```
      *(Tokens with opacity < 1, such as `text-disabled`, `icon-disabled`, `state-disabled`, include `"alpha": 0.25` inside `$value`.)*
    - Per `docs/migration/v12.md` and `tasks/builders/generate-color-fallbacks.js`, every token's `$value.hex` is **already gamut-mapped and contrast-nudged** to pass WCAG AA (4.5:1 / 3:1) in 8-bit sRGB; when `alpha < 1`, Carbon computes the fallback directly from `(hex, alpha)` → `rgba(r, g, b, alpha)`.
    - No git submodule of `carbon-design-system/carbon` is needed: published `@carbon/themes@12.0.0-beta.2` ships `tokens/next/themes/{light,dark}/theme.tokens.json` with precomputed `hex`, and any HDS `alpha` override can derive its fallback directly from that `hex` (plus `colorjs.io@0.5.2` is already installed via `style-dictionary@5.5.0` if ever needed).

### 2.2 Investigation: Can HDS Consume Carbon v12's DTCG `.tokens.json` Files Directly Without Extraction?

Inspecting the published `12.0.0-beta.*` tarballs and testing their structure against HDS's `build.ts` reveals **why raw direct consumption from `node_modules` into Style Dictionary `source` is not plug-and-play**, while also showing how DTCG can dramatically simplify v12 extraction:

#### Blockers for raw `node_modules/@carbon-v12/*/tokens/*.tokens.json` consumption (no extraction step)
1. **Incomplete DTCG coverage across the 5 packages**:
   - `@carbon/type@12.0.0-beta.2` has **no `.tokens.json` files at all** (JS-only), and `@carbon/layout`'s `layout.tokens.json` omits `breakpoints` and `base-unit`. We would still need an extraction step for `typography` (and `breakpoints`/`base-unit`) regardless.
2. **Un-namespaced root keys & file collisions in Style Dictionary**:
   - Carbon's `.tokens.json` files have no `"carbon-v12"` or category root wrapper (`colors.tokens.json` starts at `"black"`, `"blue"`, ...; `layout.tokens.json` starts at `"spacing"`, `"size"`, `"border-radius"` — risking direct collisions with HDS's own top-level namespaces).
   - `next/themes/light/theme.tokens.json` and `next/themes/dark/theme.tokens.json` share the exact same top-level keys (`"layer-01"`, `"border-strong-01"`, ...). Feeding both into Style Dictionary `source` causes `dark` to overwrite `light` (Carbon's own `sd.config.js` runs separate SD instances per theme via `themes.resolver.json` and uses a custom parser to strip root `$schema` / `$description`).
3. **Missing `"private": true` flags**:
   - HDS relies on `"private": true` on every Carbon token so `excludePrivateTokens` keeps raw Carbon tokens out of `dist/` CSS/JSON and `shouldOutputReferences` resolves Carbon aliases to literal values instead of `var(--hds-...)`. Raw files in `node_modules` lack `"private": true`.
4. **Unit & transform differences with HDS `build.ts`**:
   - `layout.tokens.json` uses `rem` (`{ "value": 1, "unit": "rem" }`), whereas HDS converts Carbon layout dimensions to `px` (`16px`) during extraction (`build.ts`'s `dimension/unit` outputs `${rawValue}${unit}` without `rem → px` conversion).
   - `motion.tokens.json` uses DTCG duration objects in `ms` (`{ "value": 80, "unit": "ms" }`), whereas `build.ts`'s `time/duration` transform currently expects scalar `$value` + sibling `unit` (`"s"`).
5. **Loss of git diff auditability on beta bumps**:
   - Because `v12-beta` and `tokens/next` are preview APIs that may rename/remove tokens between betas, committing `src/carbon-v12-extracted/` surfaces exact token diffs in PRs instead of hiding them inside `node_modules`.

#### Three Architectural Options for Carbon v12 Ingestion (Detailed Trade-Off Matrix)

Exact HDS codebase alias counts informing this comparison:
- `{carbon.themes.*}`: **~1,400+ refs** (must come from DTCG `tokens/next` in v12 regardless, so `hex` fallback and `status` metadata are preserved).
- `{carbon.color.*}`: **~370+ refs**, including **26 refs to `{carbon.color.white.0}`** across 5 files (`core-neutrals.json`, `dropdown.json`, `advanced-table.json`, `card.json`, `code-block.json`) and **0 refs to `black.100`**.
- `{carbon.typography.*}`: **148 refs across 13 files** (`@carbon/type` has **no** DTCG `.tokens.json` yet, so JS extraction is required under all options).
- `{carbon.layout.*}`: **only 8 mode lines (2 tokens)** in the entire repo — both `{carbon.layout.spacing.05}` in `products/shared/tooltip.json` (**0** refs to `breakpoints` or `base-unit`).
- `{carbon.motion.*}`: **0 refs** currently in HDS.

| Dimension | Option A: Hybrid Extraction (JS for `colors`/`layout`/`motion`/`type` + DTCG for `themes/next`) | Option B: DTCG-First Extraction (`.tokens.json` for `colors`/`layout`/`motion`/`themes`, JS only for `type`) | Option C: Direct `node_modules` via Custom SD Parser in `build.ts` (+ extracted `type`) |
|---|---|---|---|
| **Committed files in `src/carbon-v12-extracted/`** | Yes (all 5 groups) | Yes (all 5 groups) | Only `typography` (4 DTCG groups read from `node_modules` at build time) |
| **Git diff visibility when bumping `v12-beta`** | Full PR diff of any changed/removed Carbon tokens | Full PR diff of any changed/removed Carbon tokens + upstream `$description`s | Hidden in `pnpm-lock.yaml` (except `typography`) |
| **Extractor maintenance & future v11 removal** | Shares JS extractors with v11; still maintains hardcoded JS import lists (`spacing01..13`, `borderRadius`, `durationFast00..Slow03`) and CSS-string regexes | Leaves v11 JS extractors untouched/frozen; v12 uses **one ~40-line generic DTCG normalizer** (strip `$schema`/`$description`, wrap under `carbon-v12.<group>`, add `private: true`). Deleting v11 later deletes all legacy JS-scraping code cleanly | Moves wrapping + `private: true` mutation into a path-sensitive custom SD parser executed 7× per `pnpm build`; splits v12 across `node_modules` and `src/` |
| **Token key shapes in `carbon-v12`** | Matches v11 JS shapes (`color.white.0`, `layout.spacing.05`) except `themes.light.border-strong-01` (`kebab-case`) | Consistent native Carbon DTCG shapes everywhere (`color.white`, `layout.spacing.spacing-05`, `layout.border-radius.border-radius-08`, `themes.light.border-strong-01`) + includes `*Hover` colors & `fluid-spacing` automatically | Same as Option B |
| **Units & `build.ts` impact** | Converts `rem → px` and `ms → s` in JS extractors (no change to `dimension/unit` or `time/duration` in `build.ts`) | Uses DTCG `{ value, unit }` objects (`build.ts` `dimension/unit` *already* supports `{ value, unit }`; `time/duration` needs a 5-line `{ value, unit }` check; `rem → px` for `layout` can be normalized in the DTCG wrapper in ~5 lines so HDS stays in `px`) | Same as Option B, plus custom parser registration in `build.ts` |
| **Alias remapping impact in Phase 3** | 1:1 path swap `carbon-v11.* → carbon-v12.*` for non-theme tokens | Same, plus 2 trivial rules in the Phase 3 remapper: `color.white.0 → color.white` (26 refs) and `layout.spacing.05 → layout.spacing.spacing-05` (2 tokens in `tooltip.json`) | Same as Option B |

### 2.3 Verified in `hashicorp/design-system` (`packages/tokens`)
- **Current extraction (`packages/tokens/scripts/extract-carbon-tokens.ts` & `extract-carbon-parts/*`)**:
  - Imports directly from bare specifiers `@carbon/colors`, `@carbon/motion`, `@carbon/layout`, `@carbon/type`, and `@carbon/themes` (including `{ baseFontSize } from '@carbon/layout'` inside `convertObjectToDtcgFormat.ts`).
  - `saveCarbonDtcgTokensAsJsonFile.ts` hardcodes top-level key `"carbon"` and `destinationCarbonFolder`.
  - `extractThemes.ts` classifies string values starting only with `#` or `rgb` as `$type: "color"`.
- **Current Carbon alias usage (`packages/tokens/src/{global,products}`)**:
  - **1,952 `{carbon.*}` references across 47 JSON files**, spanning `themes` (classic + component tokens), `color`, `typography`, and `layout`.
  - **Edge case 1 (`alpha` overrides on Carbon theme tokens)**: `packages/tokens/src/products/shared/alert.json` applies `"alpha": "0.4"` on top of `{carbon.themes.white.borderStrong01}` and `supportInfo|Success|Warning|Error` — all of which exist in v12 `next` (OKLCH).
  - **Edge case 2 (cross-theme references)**: Some `cds-g100` entries intentionally reference `carbon.themes.white.*` (e.g. `alert.border.color.*`), so alias remapping must inspect the referenced theme (`white`/`g10` → `light`, `g90`/`g100` → `dark`) rather than blindly using the target mode name.
- **Current Style Dictionary build (`packages/tokens/scripts/build.ts` & `build-parts/*`)**:
  - `preprocessorReplaceValueForMode.ts` requires every token with `$modes` to include every configured mode.
  - `validateThemingCssFiles.ts` enforces byte-identical `common-tokens.css` across all modes and checks for orphan `--hds-*` references.
  - Style Dictionary 5.5's built-in `color/css` flattens DTCG OKLCH objects into sRGB hex/rgba (losing `oklch(...)`), while custom `color/with-alpha` uses `tinycolor2@1.6.0`, which cannot parse OKLCH and has a `!color.isValid` bug (missing `()`).
  - Duplicate inline CSS custom property declarations (`--hds-x: #hex; --hds-x: oklch(...);`) **do not fall back** in non-OKLCH browsers per the CSS Custom Properties spec; `@supports not (color: oklch(0 0 0))` is required.

---

## 3. Confirmed Architectural Decisions

1. **Git submodule**: Do **not** add `carbon-design-system/carbon` as a git submodule; rely on pinned npm packages + precomputed `$value.hex` from `@carbon/themes` (and inspect `~/src/ibm/carbon` locally during exploration).
2. **Target Carbon dist-tags, symmetrical dependency aliases & version lifecycle**:
   - Use symmetrical pnpm `npm:` aliases in `packages/tokens/package.json` for **both** versions (`@carbon-v11/{colors,layout,motion,themes,type}` pinned to `11.x` and `@carbon-v12/{colors,layout,motion,themes,type}` pinned to exact `12.0.0-beta.*` versions) so bare `@carbon/*` imports cannot be used ambiguously.
   - Keep `@carbon-v12/*` ready to transition from `v12-beta` → `v12-rc` → `latest` upon v12 GA while `@carbon-v11/*` remains pinned.
3. **Symmetrical folder & root-key naming**:
   - Rename `packages/tokens/src/carbon-extracted/` → `packages/tokens/src/carbon-v11-extracted/` with top-level JSON key `"carbon-v11"` (updating existing `{carbon.*}` references across the 47 token files to `{carbon-v11.*}`).
   - Create `packages/tokens/src/carbon-v12-extracted/` with top-level JSON key `"carbon-v12"`.
4. **Scope of `carbon-v12-extracted/`**:
   - Extract **all 5 Carbon packages** at v12 (`color`, `motion`, `layout`, `typography`, `themes`), with `themes/` containing **only** the `next` themes (`light` and `dark`, no classic `white/g10/g90/g100` or v11 component token sets).
5. **Key casing & native DTCG naming in `v12`**:
   - Preserve the exact key names and casing used in Carbon's DTCG `.tokens.json` sources (e.g. `kebab-case` `{carbon-v12.themes.light.border-strong-01}`, `{carbon-v12.layout.border-radius.border-radius-08}`, `{carbon-v12.layout.spacing.spacing-05}`, `{carbon-v12.color.white}`).
6. **DTCG-first normalization for `v12` (Option B)**:
   - Keep `src/carbon-v11-extracted/` produced by the existing v11 JS extractors (frozen for v11, updated only to write under `"carbon-v11"` into `carbon-v11-extracted/`).
   - Produce `src/carbon-v12-extracted/` using a thin DTCG normalizer that reads Carbon's published `.tokens.json` files directly for **`colors`**, **`layout`**, **`motion`**, and **`themes/next`** (`light` and `dark`), strips root `$schema`/`$description`, wraps under `"carbon-v12.<category>"`, and marks leaf tokens `"private": true` + `"group"` — plus a self-contained JS extractor for `@carbon-v12/type` (confirmed via `carbon-design-system/carbon#24153` to remain JS-based in v12).
7. **Pure `v11/` and `v12/` script isolation (no `shared/` folder)**:
   - Because `v11` (legacy JS-to-DTCG scraping) and `v12` (native DTCG normalization + self-contained `type` extraction) are distinct pipelines, split `packages/tokens/scripts/extract-carbon-parts/` strictly into **`v11/`** and **`v12/`** subfolders with **zero cross-imports** (allowing small, intentional duplication such as the ~20-line JSON file writer rather than premature coupling).
   - Keep **all file and function names inside `v11/` and `v12/` clean and version-free** (the parent folder already qualifies the version, and when `v11/` is eventually removed, `v12/*` can be lifted up with zero file/function renames):
     ```text
     packages/tokens/scripts/
     ├── extract-carbon-tokens.ts                  # Imports { extractCarbonTokens as extractCarbonV11Tokens } from v11/index.ts (and v12/index.ts)
     └── extract-carbon-parts/
         ├── v11/                                  # Self-contained legacy JS extraction -> src/carbon-v11-extracted
         │   ├── @types/
         │   │   └── CarbonDesignTokens.d.ts
         │   ├── index.ts                          # Exports extractCarbonTokens() + destinationCarbonFolder
         │   ├── convertModernRgbToRgba.ts
         │   ├── convertObjectToDtcgFormat.ts      # Imports @carbon-v11/layout
         │   ├── extractColors.ts                  # Imports @carbon-v11/colors
         │   ├── extractLayout.ts                  # Imports @carbon-v11/layout
         │   ├── extractMotion.ts                  # Imports @carbon-v11/motion
         │   ├── extractThemes.ts                  # Imports @carbon-v11/themes
         │   ├── extractTypography.ts              # Imports @carbon-v11/type
         │   └── saveCarbonDtcgTokensAsJsonFile.ts # Writes { 'carbon-v11': { [group]: ... } }
         └── v12/                                  # Self-contained DTCG v12 pipeline -> src/carbon-v12-extracted
             ├── @types/
             │   └── CarbonDesignTokens.d.ts
             ├── index.ts                          # Exports extractCarbonTokens() + destinationCarbonFolder
             ├── normalizeCarbonDtcgTokens.ts      # Strips $schema/$description, sets private: true & group, handles layout rem->px
             ├── saveCarbonDtcgTokensAsJsonFile.ts # Writes { 'carbon-v12': { [group]: ... } }
             ├── extractColors.ts                  # Normalizes @carbon-v12/colors/tokens/colors.tokens.json
             ├── extractLayout.ts                  # Normalizes @carbon-v12/layout/tokens/layout.tokens.json
             ├── extractMotion.ts                  # Normalizes @carbon-v12/motion/tokens/motion.tokens.json
             ├── extractThemes.ts                  # Normalizes @carbon-v12/themes/tokens/next/themes/{light,dark}/theme.tokens.json (no "Next" in file/fn name)
             └── extractTypography.ts              # Self-contained @carbon-v12/type extractor (no dependency on v11/)
     ```
8. **Deferred decisions (to be made incrementally as we reach each phase)**:
   - **Phase 2 gate**: Confirm whether `layout.tokens.json`'s `rem` dimensions (`{ value: 1, unit: "rem" }`) should be converted to `px` (`{ value: 16, unit: "px" }`) inside `v12/normalizeCarbonDtcgTokens.ts` to match HDS's `px` convention for non-font dimensions.
   - **Phase 3 gate**: How to handle unmigrated classic/component theme tokens and numbered `next` tokens (`textHelper` vs `text-helper-01..03`, `textPlaceholder` vs `text-placeholder-01..03`) once all `$modes` are seeded and we have the concrete alias inventory in front of us.
   - **Phase 4 gate**: Where `v12-light` and `v12-dark` CSS bundles should be emitted in `generateThemingCssFiles.ts` (`with-root-selector/v12-{light,dark}/` only vs also `with-css-selectors--advanced` and `with-scss-mixins`).

---

## 4. Incremental Exploration & Execution Plan

### Phase 1 — Isolate `v11/` Extraction Pipeline & Rename to `carbon-v11-extracted`
- Move all existing files in `packages/tokens/scripts/extract-carbon-parts/` into `packages/tokens/scripts/extract-carbon-parts/v11/`, preserving their clean file and function names, and add `v11/index.ts` exporting `extractCarbonTokens()` + `destinationCarbonFolder` (`../src/carbon-v11-extracted`).
- Alias v11 Carbon dependencies in `packages/tokens/package.json` as `@carbon-v11/{colors,layout,motion,themes,type}` (`npm:@carbon/<pkg>@...`) and update imports inside `extract-carbon-parts/v11/`.
- Update `v11/saveCarbonDtcgTokensAsJsonFile.ts` to write root key `"carbon-v11"`, replace `packages/tokens/src/carbon-extracted/` with `packages/tokens/src/carbon-v11-extracted/`, update `{carbon.*}` → `{carbon-v11.*}` across the 47 token files in `packages/tokens/src/{global,products}`, and update `source` globs in `getStyleDictionaryConfig.ts`.
- **Verification & Checkpoint**:
  - Run `pnpm extract-carbon-tokens`, `pnpm build`, `pnpm lint`, and `pnpm typecheck` in `packages/tokens`.
  - Confirm `carbon-v11-extracted/` matches the previous `carbon-extracted/` token-for-token (aside from root key `"carbon"` → `"carbon-v11"`) and `dist/` has **zero diff**.

### Phase 2 — Add `v12/` DTCG Normalizer & Generate `carbon-v12-extracted`
- Inspect the exact schemas of the 4 DTCG `.tokens.json` inputs (`colors`, `layout`, `motion`, `themes/next` `light` & `dark`) and `@carbon-v12/type`:
  - **Decision Gate**: Confirm `rem → px` handling for `layout.tokens.json` dimensions and exact output file layout under `packages/tokens/src/carbon-v12-extracted/{color,layout,motion,themes,typography}/`.
- Add pinned `v12-beta` devDependencies in `packages/tokens/package.json` (`@carbon-v12/{colors,layout,motion,themes,type}` via `npm:@carbon/<pkg>@12.0.0-beta.*`).
- Implement `packages/tokens/scripts/extract-carbon-parts/v12/` (`index.ts`, `normalizeCarbonDtcgTokens.ts`, `saveCarbonDtcgTokensAsJsonFile.ts`, `extractColors.ts`, `extractLayout.ts`, `extractMotion.ts`, `extractThemes.ts`, `extractTypography.ts`) and wire `extractCarbonV12Tokens` into `extract-carbon-tokens.ts`.
- Add `src/carbon-v12-extracted/**/*.json` to `getStyleDictionaryConfig.ts` `source` globs (plus the 5-line DTCG `{ value, unit }` check in `time/duration` and `srgb` DTCG object support so Style Dictionary parses all private `carbon-v12` tokens cleanly).
- **Verification & Checkpoint**:
  - Run `pnpm extract-carbon-tokens`, `pnpm build`, `pnpm lint`, and `pnpm typecheck` in `packages/tokens` and confirm **zero diff** in `dist/` CSS output (since all `carbon-v12` tokens are `private: true` and not yet aliased).
  - Inspect generated `carbon-v12-extracted/` files together and update this plan.

### Phase 3 — `v12-light` / `v12-dark` Mode Seeding & Alias Exploration
- **Sub-step 3a (Baseline seeding)**:
  - Add `"v12-light"` (seeded with the token's `"cds-g0"` value) and `"v12-dark"` (seeded with the token's `"cds-g100"` value) to every token carrying `$modes` in `packages/tokens/src/{global,products}` (~788 tokens across 64 files).
- **Sub-step 3b (Inventory & decision gate on alias mapping)**:
  - Generate an exact report from the codebase of all `{carbon-v11.*}` references appearing in `v12-light` / `v12-dark`, grouped into:
    1. Non-theme Carbon tokens (`color`, `layout`, `motion`, `typography`) → `{carbon-v12.*}` candidates (including the 2 DTCG path updates: `color.white.0 → color.white` across 26 refs, and `layout.spacing.05 → layout.spacing.spacing-05` across 2 tokens in `tooltip.json`).
    2. Theme tokens with an exact `next` match (~25 tokens, accounting for `white|g10` → `light` and `g90|g100` → `dark`, including cross-theme cases like `alert.json`) → `{carbon-v12.themes.<light|dark>.<kebab-name>}`.
    3. Numbered/split `next` candidates (`textHelper` → `text-helper-01..03`, `textPlaceholder` → `text-placeholder-01..03`) and `status` metadata (`confirmed` vs `experimental` vs `unresolved`).
    4. Unmigrated classic theme tokens (~22) and component tokens (~32: `buttonTokens`, `tagTokens`, `notificationTokens`, `statusTokens`).
  - **Decision Gate**: Review this concrete list together to decide exact remapping rules (including unmigrated & numbered tokens), then apply the remapping to `v12-light` / `v12-dark` and update this plan.

### Phase 4 — `build.ts` Exploration: Modes, OKLCH Preservation & CSS Fallbacks
- Explore and design the required updates in `packages/tokens/scripts/build.ts` and `scripts/build-parts/*` before implementing:
  - **Mode registration & bundle exposure (Decision Gate)**:
    - Add `'v12-light'` and `'v12-dark'` to `modes` in `getStyleDictionaryConfig.ts`.
    - Decide whether `generateThemingCssFiles.ts` should expose `v12-light`/`v12-dark` in `with-css-selectors--advanced` + `with-scss-mixins`, a separate experimental bundle, or keep them in `with-root-selector/v12-{light,dark}/` only.
    - Check `postbuild` copy behavior into `showcase/public/assets/styles/@hashicorp/themed-tokens/` and keep `packages/components`, `showcase`, `website`, and `packages/mcp` untouched unless decided otherwise.
  - **DTCG color (`srgb` + `oklch`) & `alpha` transform handling**:
    - Design a DTCG-aware color + alpha transform pipeline in `build.ts` (modeled on Carbon's `color-flatten.js` + HDS's `alpha` override semantics) so:
      - DTCG `srgb` objects (`colors.tokens.json`) resolve to `#hex` / `rgba(...)` (and work seamlessly with HDS `"alpha"` overrides).
      - DTCG `oklch` objects (`themes/next`) emit `oklch(l c h)` / `oklch(l c h / a)` instead of being converted to hex by Style Dictionary's built-in `color/css`.
      - Tokens applying HDS `"alpha"` overrides on top of OKLCH aliases (such as `alert.json`) produce `oklch(l c h / <alpha>)` (and fix the `!color.isValid()` bug in `color/with-alpha`).
      - Each transformed OKLCH token retains its sRGB fallback (`$value.hex` when opaque, or `rgba(r, g, b, alpha)` / `#rrggbbaa` when `alpha < 1`, matching Carbon's `generate-color-fallbacks.js`).
  - **Post-processing `@supports not (color: oklch(0 0 0))` fallbacks**:
    - Design post-processing for themed CSS outputs so any selector block containing `oklch(...)` custom properties gets a matching `@supports not (color: oklch(0 0 0))` fallback block with sRGB values.
    - Verify compatibility with `validateThemingCssFiles.ts` (`common-tokens.css` equality across all 7 modes and no orphan `--hds-*` variables) and `customFormatDocsJson.ts` (`dist/docs/products/tokens.json`).
