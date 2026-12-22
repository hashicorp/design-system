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
  - **Decision**: Consume **`v12-beta`** pinned to exact versions via pnpm `npm:` aliases in `packages/tokens/package.json`.
- **Exact v11 → v12 diffs across the 5 Carbon token packages (verified via `git diff main..remotes/origin/next` & `src/`/`tokens/` inspection)**:
  - **`@carbon/colors`**: Now generated from DTCG `tokens/colors.tokens.json`; JS `colors` palette keys and hex values are identical to v11.
  - **`@carbon/layout`**: Now generated from DTCG `tokens/layout.tokens.json`; adds **`borderRadius`** (`border-radius-00`, `02`, `04`, `08`, `16`, `24`, `max`) and `2XLarge` (`size-2xl`) compared to HDS's currently extracted v11 set (`^11.56.0`). All v12 component shape updates in `docs/migration/v12.md` rely on these `border-radius-*` tokens.
  - **`@carbon/motion`**: Only package with a breaking v11 → v12 diff on `origin/next`: removes deprecated v10 aliases (`fast01`..`slow02`), adds new durations (`durationFast00`, `durationModerate03`, `durationSlow03`), and introduces `surfaces` (`tokens/surfaces.tokens.json`).
  - **`@carbon/type`**: Unchanged between `main` (v11) and `origin/next` (v12-beta); still authored in `src/*.ts` (no `tokens/` DTCG folder yet).
  - **`@carbon/themes`**:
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

### 2.2 Verified in `hashicorp/design-system` (`packages/tokens`)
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
2. **Target Carbon v12 dist-tag**: Use **`v12-beta`** (`12.0.0-beta.*`, pinned to exact versions) via pnpm `npm:` aliases in `packages/tokens/package.json`.
3. **Symmetrical folder & root-key naming**:
   - Rename `packages/tokens/src/carbon-extracted/` → `packages/tokens/src/carbon-v11-extracted/` with top-level JSON key `"carbon-v11"` (updating existing `{carbon.*}` references across the 47 token files to `{carbon-v11.*}`).
   - Create `packages/tokens/src/carbon-v12-extracted/` with top-level JSON key `"carbon-v12"`.
4. **Scope of `carbon-v12-extracted/`**:
   - Extract **all 5 Carbon packages** at v12 (`color`, `motion`, `layout`, `typography`, `themes`), with `themes/` containing **only** the `next` themes (`light` and `dark`, no classic `white/g10/g90/g100` or v11 component token sets).
5. **Key casing for `next` theme tokens**:
   - Preserve the exact key casing used in Carbon's `tokens/next` source (`kebab-case`, e.g. `{carbon-v12.themes.light.border-strong-01}`).
6. **Deferred decisions (to be made incrementally as we reach each phase)**:
   - **Phase 3 gate**: How to handle unmigrated classic/component theme tokens and numbered `next` tokens (`textHelper` vs `text-helper-01..03`, `textPlaceholder` vs `text-placeholder-01..03`) once all `$modes` are seeded and we have the concrete alias inventory in front of us.
   - **Phase 4 gate**: Where `v12-light` and `v12-dark` CSS bundles should be emitted in `generateThemingCssFiles.ts` (`with-root-selector/v12-{light,dark}/` only vs also `with-css-selectors--advanced` and `with-scss-mixins`).

---

## 4. Incremental Exploration & Execution Plan

### Phase 1 — Deep-Dive Inspection of `v12-beta` Package Tarballs & Extraction Inputs
- Inspect the published tarballs/exports of the pinned `v12-beta` packages (`@carbon/colors@12.0.0-beta.2`, `@carbon/layout@12.0.0-beta.2`, `@carbon/motion@12.0.0-beta.3`, `@carbon/themes@12.0.0-beta.2`, `@carbon/type@12.0.0-beta.2`).
- Compare JS exports vs new DTCG `tokens/*.tokens.json` files shipped in `@carbon/{colors,layout,motion,themes}`:
  - Understand whether `extractColors`, `extractLayout`, `extractMotion`, and `extractTypography` can share the exact same JS-module extraction path for both v11 and v12 (extending `extractLayout` for `borderRadius`/`2XLarge` and `extractMotion` for `durationFast00`/`durationModerate03`/`durationSlow03`), or whether reading DTCG `.tokens.json` where available in v12 is cleaner.
  - Confirm exact DTCG structure of `tokens/next/themes/{light,dark}/theme.tokens.json` for `extractThemes` in v12: preserving `kebab-case` keys, `$type: "color"`, DTCG OKLCH `$value` (`{ colorSpace: "oklch", components, alpha?, hex }`), `private: true`, `group: "cds-themes"`, and `$extensions.com.ibm.carbon` (`status`, `source`).
- **Checkpoint**: Update this plan with the exact file/schema design for `carbon-v12-extracted/` and confirm any extractor choices before modifying `packages/tokens`.

### Phase 2 — Dual v11 + v12 Extraction Pipeline (`packages/tokens`)
- Add pinned `v12-beta` devDependencies in `packages/tokens/package.json` using pnpm `npm:` aliases alongside v11 packages.
- Refactor `packages/tokens/scripts/extract-carbon-tokens.ts` and `scripts/extract-carbon-parts/*` to support parameterized targets (`rootKey`, `destFolder`, injected Carbon modules including `baseFontSize`) without duplicating shared conversion/saving logic:
  - Target 1 (`v11`): writes `packages/tokens/src/carbon-v11-extracted/` under root key `"carbon-v11"`.
  - Target 2 (`v12`): writes `packages/tokens/src/carbon-v12-extracted/` under root key `"carbon-v12"` (with `themes/` populated from `tokens/next` `light` and `dark` in `kebab-case`).
- Remove old `packages/tokens/src/carbon-extracted/`, update existing `{carbon.*}` references across the 47 files in `packages/tokens/src/{global,products}` to `{carbon-v11.*}`, and update `source` globs in `getStyleDictionaryConfig.ts`.
- **Verification & Checkpoint**:
  - Verify `carbon-v11-extracted/` matches the previous `carbon-extracted/` token-for-token (aside from root key `"carbon"` → `"carbon-v11"`).
  - Run `pnpm build`, `pnpm lint`, and `pnpm typecheck` in `packages/tokens` and confirm **zero diff** in `dist/` CSS output.
  - Inspect generated `carbon-v12-extracted/` files together and update this plan.

### Phase 3 — `v12-light` / `v12-dark` Mode Seeding & Alias Exploration
- **Sub-step 3a (Baseline seeding)**:
  - Add `"v12-light"` (seeded with the token's `"cds-g0"` value) and `"v12-dark"` (seeded with the token's `"cds-g100"` value) to every token carrying `$modes` in `packages/tokens/src/{global,products}` (~788 tokens across 64 files).
- **Sub-step 3b (Inventory & decision gate on alias mapping)**:
  - Generate an exact report from the codebase of all `{carbon-v11.*}` references appearing in `v12-light` / `v12-dark`, grouped into:
    1. Non-theme Carbon tokens (`color`, `layout`, `motion`, `typography`) → 1:1 `{carbon-v12.*}` candidates.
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
  - **OKLCH value preservation & `alpha` transform handling**:
    - Design an OKLCH-aware color + alpha transform pipeline in `build.ts` so:
      - DTCG OKLCH `$value` objects emit `oklch(l c h)` / `oklch(l c h / a)` instead of being converted to hex by Style Dictionary's built-in `color/css`.
      - Tokens applying HDS `"alpha"` overrides on top of OKLCH aliases (such as `alert.json`) produce `oklch(l c h / <alpha>)` (and fix the `!color.isValid()` bug in `color/with-alpha`).
      - Each transformed OKLCH token retains its sRGB fallback (`$value.hex` when opaque, or `rgba(r, g, b, alpha)` / `#rrggbbaa` when `alpha < 1`, matching Carbon's `generate-color-fallbacks.js`).
  - **Post-processing `@supports not (color: oklch(0 0 0))` fallbacks**:
    - Design post-processing for themed CSS outputs so any selector block containing `oklch(...)` custom properties gets a matching `@supports not (color: oklch(0 0 0))` fallback block with sRGB values.
    - Verify compatibility with `validateThemingCssFiles.ts` (`common-tokens.css` equality across all 7 modes and no orphan `--hds-*` variables) and `customFormatDocsJson.ts` (`dist/docs/products/tokens.json`).
