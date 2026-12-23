# Carbon v12 "next" theme tokens: working notes

Context file for follow-up prompts. Source: reading the `carbon-design-system/carbon`
monorepo (local checkout on `main`, latest relevant commit `c5d8f44c78`, 2026-12-08),
`gh` queries on PRs/issues, and the `carbon-compare` repo. Paths are relative to the repo
root. Items marked **(inferred)** were not verified by running code.

This file has two parts:

- **Part 1 (sections 1 to 7):** how the Carbon `next` (v12) theme tokens are built, how they relate to v11, and whether anything consumes them.
- **Part 2 (sections 8 to 15):** HDS spike context: what ships on npm, how the HDS `packages/tokens` pipeline works today, the coverage gap, the blast radius of adding `v12-light` / `v12-dark` modes, and a proposed plan.

## 1. TL;DR

- `packages/themes/tokens/next/` holds **generated, committed** DTCG tokens for two v12
  themes (`light`, `dark`), 71 tokens each, defined in **OKLCH** with an sRGB hex fallback.
- They come from an OKLCH **specification + generator** (TypeScript), not from hand-edited
  JSON and not from the `@carbon/colors` palette.
- A DTCG **resolver** (`themes.resolver.json`) + a tiny adapter (`style-dictionary/resolver.js`)
  feed **Style Dictionary v5**, which emits Sass maps + JS modules. No precompiled CSS is
  produced.
- **No shipped component consumes them yet.** They are a preview, "not a public API"
  (`docs/migration/v12.md`). Only an unregistered React Storybook story uses them.
- Relationship to v11: same token **naming convention** and custom property names for a
  subset (51 of 71 names overlap with v11), 20 new v12-only names, and 183 v11 tokens that
  have no v12 equivalent yet. Values are derived mathematically, not aliased to palette steps.

## 2. Pipeline (packages/themes)

```
src/theme-generator/*.ts  --(yarn generate:v12)-->  tokens/next/themes/{light,dark}/theme.tokens.json   (committed)
tokens/next/themes.resolver.json --(style-dictionary/resolver.js)--> file lists per theme
sd.config.js runV12(): one Style Dictionary run per theme + transform `color-flatten`
   --> scss/generated/_v12-{light,dark}.scss     (Sass map $light / $dark, no selectors)
   --> js/generated/v12/{light,dark}.{js,d.ts}
tasks/builders/generate-color-fallbacks.js (reads resolver + JSON directly, bypasses SD)
   --> scss/generated/_v12-fallbacks.scss        (@supports not (color: oklch(0 0 0)) hex/rgba block)
```

### Stage 1: generate the source tokens

- `src/theme-generator/specification.ts` (`defaultSpecification`, `tokenRules`): plain OKLCH
  numbers. Neutral hue 262 / chroma 0.004, brand `L0.5565 C0.243 H262` (fallback `#0f62fe`),
  per-mode `surfaceLightness` (light 0.97), `surfaceStep` (0.03), deltas for field/accent/
  borders/skeleton/interactive states, support colours converted from v11 palette anchors
  (each with a hex `fallback`), contrast targets (helper text 4.5, strong border 3).
  `tokenRules` records how each token is derived (`fixed`, `lightness-delta`, `contrast`,
  `alias`) and a design-review `status` (`confirmed` / `experimental` / `unresolved`).
- `generate-theme.ts` (`generateTheme(mode)`): computes every token as `{lightness, chroma, hue}`.
  Surfaces = base lightness ± step (contexts `surface`, `surface-light`, `surface-dark` map to
  `-01`, `-02`, `-03`). Fields/accents/borders/skeleton/states are lightness deltas from the
  surface. Helper text, placeholder text and strong borders are **solved** with a binary
  search for the lightness that meets a WCAG ratio (`contrast.ts`), then nudged so the **hex
  fallback** also meets it. Disabled tokens use reduced chroma + `alpha`.
- `color.ts`: OKLCH to/from sRGB math, gamut mapping (`mapToSrgbGamut` reduces chroma only),
  `oklchToHex`. `validate-theme.ts`: fails the generation if contrast targets are missed
  (checked for both OKLCH and hex fallbacks).
- `tasks/generate-v12-tokens.js` (`yarn generate:v12`) runs generate, validate, write JSON.
  It is **not** part of `yarn build`. A test fails if committed JSON drifts from the spec.

### Token file shape (next)

```json
"layer-01": {
  "$type": "color",
  "$value": { "colorSpace": "oklch", "components": [0.97, 0.004, 262], "hex": "#f4f5f8" },
  "$description": "Contextual surface for surface context 1.",
  "$extensions": { "com.ibm.carbon": { "status": "confirmed", "source": { "type": "fixed" } } }
}
```

`alpha` is added only when < 1. `$extensions` carries `status` and `source` (derivation rule),
not the v11 `group` / `properties` / `layer-set` metadata.

### Stage 2: resolver

- `tokens/next/themes.resolver.json`: DTCG 2025.10 resolver doc, one `theme` modifier with
  `light` / `dark` contexts, each pointing at one token file (default `light`). No palette set.
- Style Dictionary cannot read resolver documents (stated in the `resolver.js` header comment;
  not otherwise verified). `style-dictionary/resolver.js` `readResolver(file).resolve({theme})`
  returns `{include, source}` file lists; `contexts('theme')` lets the build loop themes. It is
  shared with the legacy v11 resolver (`tokens/themes.resolver.json`) and supports only what
  the repo's resolver files use. It does **not** resolve tokens; Style Dictionary does that.

### Stage 3: Style Dictionary (`style-dictionary/sd.config.js`, `runV12()`)

One instance per theme. A custom parser strips root `$schema`/`$description`. The custom
transform `transforms/color-flatten.js` converts the DTCG colour object to a CSS string
`oklch(l c h)` or `oklch(l c h / a)`. The `hex` is **not** used here. Output is written by plain
format functions (`formats/js-themes.js`, `formats/scss-themes.js`).
The v12 path has no palette set and no JSON-pointer preprocessor (tokens are self-contained).

### Stage 4: orchestration and fallbacks

- `tasks/build.js` (`yarn build`): legacy compat SCSS, `runScss()`, `runV12()`, fallbacks,
  `docs/generated/theme-tokens.md`. `yarn build:js-tokens` = `runJs()`. `yarn build:v12`
  (`tasks/build-v12.js`) = v12 only + fallbacks.
- `generate-color-fallbacks.js`: reads the token JSON, writes `--<prefix>-<token>` as hex (or
  `rgba()` if alpha < 1) inside `@supports not (color: oklch(0 0 0))`. Selectors are
  `:root, [data-carbon-theme='light']` and `[data-carbon-theme='dark']` (hard-coded; **inferred**
  that other attribute values, e.g. `white`, would not get fallbacks). Prefix comes from
  `@carbon/themes/scss/config` `$prefix`.

### Generated output locations (all gitignored, under `packages/themes`)

- `scss/generated/_v12-light.scss`, `_v12-dark.scss`, `_v12-fallbacks.scss` (+ legacy `_themes.scss`, `_tokens.scss`, component token files)
- `js/generated/v12/{light,dark}.{js,d.ts}` (+ `themes/`, `component-tokens/`, `metadata.*`)
- `docs/generated/theme-tokens.md` (legacy tokens)

Themed files are **separate** (`$light`, `$dark` maps with no selectors). The consumer picks
selectors via `theme.theme(map)`. The Storybook story does it with
`[data-carbon-theme='light'|'dark']` in one stylesheet, so class/attribute switching works.

### Local build commands

From `packages/themes`: `yarn build` (full), `yarn build:v12` (v12 Sass/JS + fallbacks),
`yarn build:js-tokens` (legacy JS tokens), `yarn generate:v12` (regenerate the committed JSON).

## 3. How `next` relates to the v11 tokens

### Layout / format

| Aspect | v11 (`tokens/themes/{white,g10,g90,g100}/`) | v12 next (`tokens/next/themes/{light,dark}/`) |
|---|---|---|
| Themes | 4 (`white`, `g10`, `g90`, `g100`) | 2 (`light`, `dark`) |
| Files per theme | `theme.tokens.json` + `button`, `tag`, `notification`, `status`, `content-switcher` tokens | `theme.tokens.json` only |
| Token count | 234 in `white` theme file | 71 |
| Values | alias to palette, e.g. `"{gray.10}"`, resolved via `@carbon/colors` (`packages/colors/tokens/colors.tokens.json`) | OKLCH object + `hex`, computed from the spec |
| Resolver | `tokens/themes.resolver.json` (palette set + per-theme files) | `tokens/next/themes.resolver.json` (modifier only) |
| Build extras | JSON-pointer preprocessor, legacy ordering, compat builders | none |
| Authoring | hand-edited JSON | generated by `yarn generate:v12`, do not edit |
| Extension metadata | `group`, `properties`, `layer-set` | `status`, `source` (derivation rule) |
| Output | Sass maps/variables + JS | Sass maps (`$light`/`$dark`) + JS, plus hex fallback block |

### Name overlap (checked with a script against the `white` theme file)

- v12: 71 tokens. v11 `white`: 234. **Overlap 51**, **v12-only 20**, **v11-only 183**.
- **Overlapping (51)**: `background-brand`; `layer-01..03`, `layer-hover-*`, `layer-active-*`,
  `layer-selected-*`, `layer-accent-*`, `layer-accent-hover-*`, `layer-accent-active-*`;
  `field-01..03`, `field-hover-*`; `text-primary|secondary|on-color|disabled`;
  `icon-primary|secondary|disabled`; `border-inverse`, `border-interactive`;
  `border-strong-01..03`, `border-subtle-01..03`; `support-error|success|warning|info` and
  their `-inverse` variants.
- **v12-only (20)**: `base`; `text-helper-01..03`; `text-placeholder-01..03`;
  `icon-helper-01..03`; `icon-placeholder-01..03`; `skeleton-background-01..03`;
  `state-hover`, `state-selected`, `state-active`, `state-disabled`.
  (v11 has un-numbered `text-helper`, `text-placeholder`, `skeleton-background` and no `state-*`.)
- **v11-only (183)**, by prefix: `syntax-*` (88), `ai-*` (21), `chat-*` (21), `background`
  (7: `background`, `-hover`, `-active`, `-selected`, `-selected-hover`, `-inverse`, `-inverse-hover`),
  `layer-*` extras (8, e.g. `layer-background-0N`, `layer-selected-hover-0N`, `layer-selected-inverse`,
  `layer-selected-disabled`), `border-*` extras (8, e.g. `border-subtle-00`, `border-tile-0N`,
  `border-disabled`), `link-*` (8), `text-*` extras (5: `text-error`, `text-inverse`,
  `text-on-color-disabled`, un-numbered `text-helper`/`text-placeholder`), `icon-*` extras (4:
  `icon-inverse`, `icon-on-color`, `icon-on-color-disabled`, `icon-interactive`),
  `support-caution-*` (3), `focus`, `focus-inset`, `focus-inverse`, `interactive`,
  `highlight`, `overlay`, `toggle-off`, `shadow`, `skeleton-background`, `skeleton-element`.
- The 71 are called "foundational" in `docs/migration/v12.md`; other families are explicitly
  out of scope so far (overlay, link, tag, notification tokens, v11 migration).

### Value comparison examples (light/dark vs v11 themes)

| token | v12 light | v12 dark | v11 white | g10 | g90 | g100 |
|---|---|---|---|---|---|---|
| layer-01 | `#f4f5f8` | `#151618` | gray.10 | white | gray.80 | gray.90 |
| layer-02 | `#ffffff` | `#1e1f21` | white | gray.10 | gray.70 | gray.80 |
| layer-03 | `#eaebee` | `#0c0d0f` | gray.10 | white | gray.60 | gray.70 |
| field-01 | `#eaebee` | `#0c0d0f` | gray.10 | white | gray.80 | gray.90 |
| text-primary | `#1e1f21` | `#eaebee` | gray.100 | gray.100 | gray.10 | gray.10 |
| border-subtle-01 | `#d6d7da` | `#323335` | gray.30 | gray.20 | gray.60 | gray.70 |
| border-strong-01 | `#8d8e91` | `#626365` | gray.50 | gray.50 | gray.50 | gray.60 |
| background-brand | `#0f62fe` | `#0f62fe` | blue.60 | blue.60 | blue.60 | blue.60 |
| support-error | `#da1e28` | `#fa4d56` | red.60 | red.60 | red.40 | red.50 |

Observations: v12 `light` is slightly cool-tinted (hue 262, chroma 0.004) instead of pure
palette greys; `layer-01/02` resemble `white` but `layer-03` is darker than white's. White
and g10 collapse into one theme (their layer order is inverted in v11), so the v12 model relies
on `<Layer>` context for the difference. g90 and g100 collapse into one `dark`. Brand and support
colours are the v11 palette anchors converted to OKLCH (hex fallbacks equal the v11 hex values).
Interactive tokens (`layer-hover-*`, `state-*`, ...) are **experimental** and lightness-delta based.

### Contextual (un-numbered) tokens

Components use `--cds-layer`, `--cds-field`, `--cds-border-subtle`, etc. These are produced by
the layer-set mechanism (`packages/styles/scss/layer/_layer-sets.scss`, `layer-tokens` in
`@carbon/styles`) from the numbered tokens, not from theme JSON. v12 supplies the numbered
tokens (`-01..-03`) with the same names, so the same mechanism would work **(inferred)**.

## 4. Are they consumed by components?

**No, not at this commit.**

- A search of `packages/` for `v12-light`, `v12-dark`, `v12-fallbacks`, `generated/v12` finds only:
  the React story `packages/react/.storybook-v12/stories/Theming/GeneratedThemes.stories.scss`
  (+ `GeneratedThemes.featureflag.stories.js`, **intentionally unregistered**: no `export default`),
  themes build tasks, and `packages/themes/__tests__/theme-generator/build-pipeline-test.js`.
- Nothing in `@carbon/styles`, `@carbon/react` or `@carbon/web-components` source uses them.
  `packages/themes/src/index.ts` exports only white/g10/g90/g100 + component tokens.
- `docs/migration/v12.md` "OKLCH theme tokens (preview, not a public API)": reachable only by
  deep imports like `@carbon/themes/scss/generated/v12-light`; "Do not depend on them in production."
- Intended wiring (from the story):
  ```scss
  [data-carbon-theme='light'] { @include theme.theme(v12-light.$light); }
  [data-carbon-theme='dark']  { @include theme.theme(v12-dark.$dark); }
  ```
  Components read `var(--cds-<token>)`, so the 51 overlapping names would be overridden with no
  component change **(inferred)**. The 20 v12-only names are not referenced by `packages/styles/scss`
  (searched for Sass-variable and `--#{...}-name` forms; other forms could be missed). With only 71
  tokens, the other v11 tokens (links, focus, buttons, syntax, AI, chat...) would be undefined unless a
  v11 theme stays layered underneath **(inferred)**.
- Components in the repo still resolve colours from the v11 themes. Recent v12 component
  commits (Tearsheet, Modal, DatePicker, spacing, border-radius) are not about theme tokens.

## 5. History, PRs and issues

| Item | State | Note |
|---|---|---|
| #23376 `feat(v12 theming): add initial V12 OKLCH theme generation pipeline` (@2nikhiltom) | merged 2026-11-18 (`02c35ff288`) | "isolated, tested, scoped down", Storybook preview hidden, follow-ups in separate PRs |
| #24364 type generator overrides, remove dead code (@kennylam) | merged 2026-12-08 (`c5d8f44c78`) | |
| #23738, #23867, #23217, #22870 (@kennylam and others) | merged | DTCG 2025.10 token source in `tokens/`, registry metadata, Style Dictionary v5 |
| Issue #23429 (closed) | done | POC pipeline; out of scope: overlay/support/link/tag/notification tokens, v11 migration strategy |
| Issue #22660 (closed) | | "Modernize color systems with OKLCH" research |
| Epic #23334 "V12 Contextual Theming with OKLCH" | open | umbrella |
| Issue #23537 + draft PR #23536 "v12 theme name aliases" (@2nikhiltom, last updated 2026-09-30) | open / draft | see below |
| PR #23723 v12 automatic layering for contained and vertical tabs | open | layering, adjacent |
| PR #23671 "V11 vs V12 compare tooling" | open draft | port of `carbon-compare` |
| PR #22778, #23382 | closed | earlier OKLCH-in-colors.ts attempt; DTCG ADR |

### Draft PR #23536 (theme-name aliasing and migration)

Stale vs `main` (uses `src/oklch/`, `src/dtcg/v12/themes.json`, `$experimental-v12-light`; `main`
uses `src/theme-generator/`, `tokens/next/`, `$light`/`$dark`). It needs a rebase. It proposes:

1. `scss/_v12.scss`: forwards the generated maps (prefixed `experimental-v12-*`), the fallbacks and
   `v12-compat`. Importing it emits CSS (side effect).
2. `scss/_v12-compat.scss`: runtime aliases that apply v12 properties under legacy selectors:
   `[data-carbon-theme='white'], [data-carbon-theme='g10']` get the light map;
   `'g90'`, `'g100'` get the dark map. Selectors are intentionally non-specific.
3. `src/index.ts`: exports `experimentalV12Light` / `experimentalV12Dark` and deprecated aliases
   `v12White`, `v12G10` (light), `v12G90`, `v12G100` (dark).
4. Codemod `enable-v12-theme-names` (`packages/upgrade`): `<Theme theme="white|g10">` to `light`,
   `g90|g100` to `dark`; nested same-group `<Theme>` becomes `<Layer>` (adds import); dynamic
   `theme={expr}` gets a `data-v12-theme-todo` attribute; `g100` gets a comment (no separate
   high-contrast variant). It only handles JSX elements named `Theme` in JS/JSX/TS/TSX; HTML
   attributes and Sass `theme.theme(themes.$g10)` are not covered in what I read.
5. Docs: only the experimental exports are documented in `docs/migration/v12.md`.

Planned mapping (also in `docs/migration/v12.md`): `white` and `g10` to `light`; `g90` and `g100` to `dark`.

## 6. carbon-compare (`carbon-design-system/carbon-compare`)

Playwright tool comparing the published v11 and v12 Storybooks (screenshots, computed styles, CSS
declarations, token diffs) and producing a changelog site. Last capture 2026-12-17: `v12.0.0-alpha.30`
vs `v11.123.0`. Its `data/tokens.json` lists only `button-*` layout/radius additions and three layout
changes (side-panel padding, popover radius): **no colour tokens differ and there is no `oklch`** in the
changelog, with colour changes still hex. This corroborates section 4. It can be used later as a
tripwire: colour custom properties and `oklch(...)` values should start showing up once components
consume the new tokens. It only sees published Storybooks, not local or unmerged work.

## 7. Caveats / unverified

- I did not run the generator, the build, Storybook or any test; findings come from reading code and CLI output.
- Statements marked **(inferred)** are reasoning from code, not observed behaviour.
- The claim that Style Dictionary cannot read DTCG resolver documents relies on the comment in `resolver.js`.
- The #23536 diff is a snapshot of an out-of-date draft; names and structure will change on rebase.
- A staged but unreferenced file `packages/themes/src/dtcg/color-palette.json` exists locally; no pipeline code
  referenced it (`color-palette|dtcg` search under `packages/themes`).

---

# Part 2: HDS spike context (added for a fresh session)

Goal of the spike: extend the `packages/tokens` pipeline of the Helios Design System (HDS, repo
`hashicorp/design-system`, this monorepo) so it can **import/extract the `next` tokens** into a second token group,
and later **consume them in new `v12-light` / `v12-dark` modes** (`$modes` entries). Items marked
**(verified by running)** were checked with a small script in the HDS workspace; **(inferred)** were not.
Part 1 describes the Carbon monorepo; Part 2 describes what the published packages contain and how HDS would use them.

## 8. The `next` tokens as shipped on npm (not just in the Carbon monorepo)

Checked by unpacking the tarballs (`npm pack`), at the versions the `v12-alpha` / `v12-beta` dist-tags pointed to
on 2026-12-21:

| Package | `v12-alpha` | `v12-beta` |
|---|---|---|
| `@carbon/web-components` | `3.0.0-alpha.26` | `3.0.0-beta.17` |
| `@carbon/styles` | `2.0.0-alpha.21` | `2.0.0-beta.12` |
| `@carbon/themes` | `12.0.0-alpha.12` | `12.0.0-beta.1` |
| `@carbon/colors` | `12.0.0-alpha.9` | `12.0.0-beta.1` |
| `@carbon/layout` | `12.0.0-alpha.10` | `12.0.0-beta.1` |
| `@carbon/type` | `12.0.0-alpha.10` | `12.0.0-beta.1` |
| `@carbon/motion` | `12.0.0-alpha.12` | `12.0.0-beta.2` |

Dist-tags move: **pin exact versions** in the spike. Everything below about `@carbon/themes` is `12.0.0-beta.1`.

- The package **does ship the generated files** (they are gitignored in the Carbon monorepo but built at publish time):
  - `tokens/next/themes/{light,dark}/theme.tokens.json` and `tokens/next/themes.resolver.json` (the DTCG source)
  - `js/generated/v12/{light,dark}.{js,d.ts}`: camelCase exports (`layer01`, `textPrimary`...) whose values are
    **`oklch(...)` strings only** (no hex)
  - `scss/generated/_v12-light.scss`, `_v12-dark.scss` (Sass maps `$light` / `$dark`), `_v12-fallbacks.scss`
  - also `src/theme-generator/*.ts` and `tokens/themes/*` (v11, DTCG)
- **No `exports` map** in its `package.json`, so deep imports work
  (`@carbon/themes/js/generated/v12/light.js`, `@carbon/themes/tokens/next/themes/light/theme.tokens.json`).
- The v12 tokens are **not** re-exported from the main entry (`src/index.ts`, `lib/index.js`, `es/index.js` have no `v12`).
- Published-package grep: **no reference** to `oklch`, `v12-light`, `v12-dark`, `v12-fallbacks`, `data-carbon-theme`
  in `@carbon/styles@2.0.0-beta.12` or `@carbon/web-components@3.0.0-beta.17`.
  `@carbon/styles/scss/_themes.scss` still does `@forward '@carbon/themes/scss/themes' show $white, $g10, $g90, $g100;`.
  This agrees with section 4.
- Feature flags in `@carbon/styles/scss/_feature-flags.scss` (beta.12): `enable-v12-release: true`,
  `enable-v12-tile-radio-icons: false`, `enable-v12-structured-list-visible-icons: false`. In the web-components
  alpha-to-beta diff, `enable-v12-tile-default-icons`, `enable-v12-tile-radio-icons`,
  `enable-v12-toggle-reduced-label-spacing`, `enable-focus-wrap-without-sentinels` were removed (now default behaviour).

### What the v12 betas actually change (so you know what a "v12" column would show)

- **Colours are NOT part of it yet.** Compared v11 (`@carbon/colors@11.55.0`, `@carbon/themes@11.78.0`) with the v12 beta
  packages by loading both:
  - `@carbon/colors`: all 731 leaf values and keys identical. The package is now generated from
    `tokens/colors.tokens.json` (DTCG) but the palette is unchanged. The ESM namespace only gains a `default` key.
    **Pitfall I hit:** a naive deep-compare of the whole module reported "not identical" because of key ordering
    and that `default` key. Normalise (sort keys) before comparing, and compare the ESM entry, not only CJS.
  - `@carbon/themes` classic maps (`white`, `g10`, `g90`, `g100`): same token names and values as v11.78
    **(verified by running)**. The new tokens are only in `tokens/next` / `js/generated/v12`.
  - `@carbon/type`: identical. `@carbon/layout`: adds `borderRadius*` and `size*` tokens.
    `@carbon/motion`: removes the deprecated v10 aliases (`$fast-01`, `$fast-02`, `$moderate-01`, `$moderate-02`,
    `$slow-01`, `$slow-02`, JS `fast01`...`slow02`); adds `durationFast00`, `durationModerate03`, `durationSlow03`.
  - `@carbon/styles` alpha to beta: compiled `css/styles.css` gains `--cds-button-radius: 999999px`,
    `--cds-side-panel--actions-height`, `--cds-side-panel--title-padding-right` (2 rules); nothing removed or changed.
    The visible v12 changes are shapes: button/tag/toggle/tile/notification radius, side-panel, tearsheet, popover.
- **`@carbon/web-components@beta` still renders with the classic theme tokens.** Its compiled component styles
  reference 403 distinct `var(--cds-*)` custom properties:

  | group | count |
  |---|---|
  | defined by the classic v11 themes (theme + component tokens) | 202 |
  | of those, also defined by the `next` light tokens | 51 |
  | of those, **classic-only** (no `next` equivalent) | 151 (button-*, tag-*, ai-*, chat-*, `background`, `focus`, `border-subtle-00`...) |
  | not theme tokens at all (layout, popover, ...) | 201 |
  | `next`-only names used by web components | 0 |

  Consequence: applying the `next` map alone to web components would leave 151 theme variables undefined. Any
  experiment needs the classic theme layered underneath.

## 9. Current HDS tokens pipeline (what the spike changes)

Package: `packages/tokens` (`@hashicorp/design-system-tokens`). Style Dictionary `^5.5.0` (same major as Carbon's
themes build), `tsx` for the scripts, `tinycolor2` for alpha handling. Read `.bob/rules/directories/tokens/**` first
(`scripts.instructions.md`, `tokens/{context,format,naming}.instructions.md`).

```
scripts/extract-carbon-tokens.ts  (pnpm extract-carbon-tokens)
  empties src/carbon-extracted/  --> extractColors/Motion/Layout/Typography/Themes
  scripts/extract-carbon-parts/*   imports from '@carbon/colors|motion|layout|type|themes' (hard-coded names)
  --> src/carbon-extracted/{color,motion,layout,typography,themes}/*.json   (root key `carbon`, committed)
scripts/build.ts  (pnpm build)
  for each mode in `modes`: SD build "web/themed-css-variables--mode-<mode>" + preprocessors
     `replace-value-for-mode-<mode>` and `resolve-comments-for-mode-<mode>`
  then the standard targets: products, cloud-email; generateMigrationGuides
  --> dist/ (themed-tokens/..., tokens.css, docs/products/tokens.json)
  postbuild copies themed CSS into showcase/public/assets/styles/@hashicorp/themed-tokens/
```

Key facts:

- `scripts/build-parts/getStyleDictionaryConfig.ts` defines `modes = ['default','cds-g0','cds-g10','cds-g90','cds-g100']`
  and the source globs per target (the Carbon inputs are listed there: a new folder must be added to those globs,
  products target at least).
- **Extracted Carbon tokens are `private: true`** (also carry `group: 'cds-themes'` and `cds-original-value`), so they
  are used as alias targets but **never emitted** in the published CSS. A new `next` group must follow this, otherwise
  it would add 71 x 2 new variables to the output.
- `saveCarbonDtcgTokensAsJsonFile` hard-codes the root key `carbon` (and `destinationCarbonFolder`);
  `extract-carbon-tokens.ts` runs `fs.emptyDirSync(destinationCarbonFolder)` first, so a second folder must not be wiped
  by the first run, nor wipe the first.
- Carbon theme tokens in `src/carbon-extracted/themes/themes.json` are keyed `carbon.themes.<white|g10|g90|g100>.<camelCaseName>`
  (e.g. `carbon.themes.white.layer01`, value `#f4f4f4`); component tokens are `carbon.themes.<buttonTokens|tagTokens|
  notificationTokens|statusTokens|contentSwitcherTokens>.<name>.<theme>`.
  HDS token files alias them from `$modes`, e.g. in `src/global/color/semantic-border.json`:
  `"cds-g0": "{carbon.themes.white.borderSubtle03}"`, `"cds-g100": "{carbon.themes.g100.borderSubtle03}"`.
  There are **1281** such references in `src/` (excluding `carbon-extracted`).
- The `next` token **keys are kebab-case** (`layer-01`); the extracted Carbon ones are **camelCase** (`layer01`). HDS's own
  naming rules want lowercase kebab for HDS tokens, but the extracted Carbon group has its own (generated, never hand-edited)
  convention. Decide which one the `next` group uses (see section 12).
- `convertThemeValueToDtcg` in `extractThemes.ts` only classifies strings starting with `#` or `rgb` as colours;
  anything else logs "string but not a color or a size" and becomes `$type: 'unknown'`. An `oklch(...)` string would hit this path.
- The `color/with-alpha` transform in `scripts/build.ts` uses `tinycolor2` (HDS tokens that set `alpha`), and `extractThemes.ts`
  has a comment that TinyColor 1.6.0 does not support modern colour syntax (it already converts `rgb(r g b / a%)` to `rgba()` for that reason).

### Run results that shape the extractor (verified by running)

Using the repo's own `style-dictionary` and `tinycolor2`:

- `tinycolor('oklch(0.97 0.004 262)').isValid()` is **false**. So an `oklch(...)` string as `$value` breaks
  `color/with-alpha` (any HDS token with `alpha` aliasing it) and any HDS code that reads the value with tinycolor.
- Style Dictionary 5.5 `color/css` **passes an `oklch(...)` string through unchanged**.
- Style Dictionary 5.5 `color/css` **accepts the DTCG colour object** (`{ colorSpace: 'oklch', components, hex }`, `$type: 'color'`)
  and outputs sRGB: `#f4f5f8` when there is no alpha, and `rgba(45, 46, 48, 0.4)` when `alpha` is present
  (computed from `components`; the `hex` field is not used in that case, so the rgba can differ slightly from the `hex`
  fallback). An alias to such a token resolved to the same value.
  => **Using the `next` JSON `$value` objects as-is gives sRGB output with no custom transform.** Only 3 tokens per theme
  have `alpha` (`text-disabled`, `icon-disabled`, `state-disabled`, all `0.25`).
- Temporary scripts were removed; `git status` was clean afterwards.

## 10. Coverage: what HDS can actually alias to `next`

HDS references **47 distinct classic theme tokens** (each x4 themes) and **32 component tokens**
(button 13, tag 14, notification 4, status 1; each x4 themes). Matching against the 71 `next` tokens:

- **25 of 47 theme tokens** have a `next` equivalent (kebab form):
  `border-interactive`, `border-inverse`, `border-strong-01`, `border-subtle-01|02|03`, `field-01`, `icon-disabled`,
  `icon-primary`, `layer-01`, `layer-02`, `layer-accent-01`, `layer-accent-active-01`, `layer-accent-hover-01`,
  `layer-active-01`, `layer-hover-01`, `layer-selected-01`, `support-error|info|success|warning`, `text-disabled`,
  `text-on-color`, `text-primary`, `text-secondary`.
- **22 have none** (camelCase as referenced): `background`, `backgroundActive`, `backgroundHover`, `backgroundInverse`,
  `backgroundSelected`, `borderSubtle00`, `focus`, `focusInset`, `iconInteractive`, `iconOnColor`, `iconOnColorDisabled`,
  `interactive`, `layerSelectedHover01`, `linkPrimary`, `linkPrimaryHover`, `shadow`, `textError`, `textHelper`,
  `textInverse`, `textOnColorDisabled`, `textPlaceholder`, `toggleOff`.
- **0 of 32 component tokens** have an equivalent (`next` has only `theme.tokens.json`).

So `v12-light` / `v12-dark` cannot alias everything. Only a **partial overlay** is possible today: alias the 25, keep
the rest on the existing aliases. Reasonable fallback mapping (matches Carbon's own planned mapping, and HDS's defaults
`DEFAULT_THEMING_OPTION_LIGHT_THEME = cds-g0`, `DEFAULT_THEMING_OPTION_DARK_THEME = cds-g100`):
`v12-light` falls back to `cds-g0` (`white`), `v12-dark` falls back to `cds-g100`. Decide if dark should fall back to g90 instead.
Values will visibly differ from the fallback tokens (cool tint, hue 262), so mixed-source surfaces may look inconsistent. Treat the
modes as experimental and label them so.

## 11. Everything that enumerates modes (blast radius of adding `v12-light` / `v12-dark`)

Inside `packages/tokens`:

- **788 `cds-g100` entries across 64 JSON files** in `src/{global,products}` carry `$modes`. The preprocessor
  `preprocessorReplaceValueForMode.ts` **throws if a token with `$modes` lacks an entry for a requested mode**, so every
  one needs the two new keys (a codemod can seed them with the matching `cds-g0` / `cds-g100` value, then selected tokens are
  re-pointed to the `next` alias). Note `$modes.default` must equal the base `$value`.
- `scripts/build-parts/getStyleDictionaryConfig.ts` (`modes`, `Mode` type, source globs), `scripts/build.ts` (per-mode
  preprocessor registration ~lines 44-52, build loop ~292, `tokensByMode`), `generateThemingCssFiles.ts` (themed output
  files + selectors), `validateThemingCssFiles.ts` (iterates `modes`: requires the "common" file to be **identical across all
  modes**, and no orphan CSS variables), `customFormatDocsJson.ts` (`$modes` values for the docs JSON),
  `preprocessorResolveCommentsForMode.ts` (comment key is `cds` for any non-default mode when the token has `$modes`; no change
  needed unless you want `v12`-specific comments). Build time: one SD run per mode (5 now, 7 after).
- Outputs consumed elsewhere: `dist/products/css/themed-tokens/**` (the `postbuild` script copies three of the selector bundles
  to the showcase), `dist/docs/products/tokens.json` (website).

Outside the package (grep for `cds-g100` / `cds-g90`, excluding generated and `node_modules`):

- `packages/components/src/services/hds-theming.ts` (`HdsModesLightValues`, `HdsModesDarkValues`, `MODES*`,
  `DEFAULT_THEMING_OPTION_*`, types), `packages/components/src/styles/mixins/_carbonization.scss`, `.../components/tabs.scss`,
  `packages/components/component-catalog.json` (generated)
- showcase: `app/components/shw/carbonization/comparison-grid/item.gts`, `app/styles/showcase-components/carbonization/comparison-grid.scss`,
  `app/styles/showcase-theming/index.scss`, `app/styles/showcase-pages/carbonization/focus-ring.scss`,
  `app/components/mock/app/header/app-header.gts`, theme switcher components under `app/components/shw/theme-switcher/`,
  tests `tests/unit/services/hds-theming-test.js`, `tests/integration/components/hds/theme-context/index-test.gts`
- website: `app/components/doc/carbonization/comparison-group/item.gts`, its SCSS, `app/styles/app.scss`,
  `app/components/doc/code-group/index.gts`, `tests/acceptance/patterns/theme-selection-test.js`, docs under
  `docs/foundations/theming`, `docs/theming/**`, `docs/testing/components/comparison-group.md`
- `packages/mcp`: `src/stores/tokens/schema.ts`, `src/tools/tokens/search-tokens.ts` (text literally lists the five modes),
  `tests/integration/resources/token-catalog.test.ts`, `docs-catalog.json` (generated; `pnpm catalog:docs`)
- `.changeset/warm-modes-surface.md` shows the recent changeset convention; the tokens/components/MCP changes would each need one.

**Recommendation for the spike:** first do the extraction + a **build-only** mode pair confined to `packages/tokens`
(feature branch, not published), and defer the components / showcase / website / MCP wiring until the tokens output is
validated. The `hds-theming` service and its types are public API of `@hashicorp/design-system-components`; do not widen
them in the first pass.

## 12. Proposed plan and open decisions

Plan (smallest steps first, each independently checkable):

1. **Dependencies:** add pnpm aliases in `packages/tokens/package.json` (exact versions, no ranges), e.g.
   `"@carbon/themes-next": "npm:@carbon/themes@12.0.0-beta.1"`. Each alias brings its own `@carbon/colors|layout|type` tree in
   pnpm's isolated store, so it does not conflict with the v11 packages. No `exports` map, so deep paths resolve.
2. **Refactor extraction for a destination/root parameter** without changing v11 output: make `saveCarbonDtcgTokensAsJsonFile` take
   the root key and folder, and `extract-carbon-tokens.ts` clean only the folders it owns.
   **Regression guard:** after the refactor `pnpm extract-carbon-tokens` must produce **zero diff** in `src/carbon-extracted/`.
3. **New extractor** `extractNextThemes.ts` writing e.g. `src/carbon-extracted-next/themes/{light,dark}.json`
   under a distinct root (suggested `carbon-next`), tokens `private: true`, `group: 'cds-themes-next'`, keep
   `$extensions.com.ibm.carbon.status` (confirmed / experimental / unresolved) because it tells you which tokens are safe to alias.
4. **Wire the sources** into the SD config globs and run `pnpm build` with **no new modes yet**: output must be unchanged
   (the new tokens are private).
5. **Add the two modes** (`modes`, `Mode`, the codemod seeding all 788 entries with the `cds-g0` / `cds-g100` values),
   get `pnpm build` green and `dist` for the new modes **equal to g0 / g100**, then re-point the 25 tokens.
6. Only then showcase / components / website / MCP wiring, and the web-components v12 iframe harness (section 13).

Open decisions to take at the start of the new session:

- **Naming of the extracted keys:** keep the `next` kebab names (`layer-01`, easier to diff with the source, path
  `{carbon-next.themes.light.layer-01}`) or convert to camelCase to mirror `carbon.themes.white.layer01`.
- **Source of truth:** read the DTCG JSON (recommended: object colour values, has `hex`, `$description`, `$extensions.status`) or the
  generated JS (`oklch(...)` strings only, camelCase). The JSON route works with SD `color/css` as shown in section 9.
- **Colour output:** SD converts the OKLCH objects to sRGB hex/rgba (default, safe with the rest of HDS and with tinycolor). Emitting real
  `oklch(...)` plus a fallback would need a custom transform and would break `color/with-alpha` for aliasing tokens.
- **Dark fallback:** `cds-g100` (HDS default dark) or `cds-g90`.
- **Scope/gating:** ship the new modes in `dist` or keep them behind a build flag / separate bundle. Carbon calls these tokens
  "not a public API"; shipping new mode names in a public package is hard to retract.
- **Naming of the modes:** `v12-light` / `v12-dark` as requested; Carbon's own draft PR #23536 uses `experimental-v12-light` /
  `experimental-v12-dark` for its Sass names and `v12White|G10|G90|G100` aliases. Consider an `experimental` marker.

Acceptance checks for the spike (run in `packages/tokens`): `pnpm extract-carbon-tokens` (zero diff for the v11 folder), `pnpm build`,
`pnpm typecheck`, `pnpm lint`; then inspect `dist/products/css/themed-tokens/with-root-selector/v12-*/`, the docs JSON `$modes` of a few
aliased tokens (e.g. `border.color.primary`), and that the "common" CSS file is still identical across modes.

## 13. Side-by-side Carbon web components v11 / v12 in the showcase (separate from the tokens work)

- **How the showcase loads Carbon today:** not via npm. `showcase/app/index.html` loads the Carbon web components from IBM's CDN
  (`v2.50.0` scripts) and the `cds-theme-zone-*` `themes.css` on every route. `showcase/package.json` only has `@carbon/*` helpers at
  v11 (icons, grid, layout, themes, type). The existing comparison is `ShwCarbonizationComparisonGrid`
  (`app/components/shw/carbonization/comparison-grid/`) looping the HDS `MODES` and rendering both HDS and `cds-*` side by side.
- **v11 and v12 cannot share a document:** both register `cds-*` tags in the single global custom element registry (v12's
  `defineCustomElement` warns and keeps the first definition) and both define the same `--cds-*` / `cds-theme-zone-*` CSS. v12 does expose
  `defineCustomElement(clazz, { name, registry })` for custom names/scoped registries, but the `index.js` barrels self-register as `cds-*`
  and templates render child components by literal tag, so treat that route as unproven.
- **Recommended isolation:** an iframe (the showcase already has `ShwFrame` with `@src`) pointing at a separate static HTML entry, e.g.
  `showcase/public/carbon-v12/`, which bundles the aliased v12 package. It cannot be an Ember route (`index.html` would load v11 again).
  The v12 package ships `es/`+`lib/` with bare `lit` imports and no prebuilt `dist/*.min.js`, so it needs a bundler. IBM's CDN returned 404 for the
  v3 beta path I tried; jsDelivr `+esm` was not tested. `mock-state-*` hover/focus mocks cannot reach into an iframe.
- Because the betas render with the classic tokens (section 8), the v12 column will show v12 shapes with v11 colours unless the `next` CSS is layered
  on top by the harness (as the hidden React story does with `[data-carbon-theme]` + `theme.theme(v12-light.$light)`), and then only the 51 shared
  names change.
- **Light DOM `<cds-layer>` level resolution (beta):** `CDSLayer` resolves its own level in `connectedCallback` via
  `parentElement.closest('cds-layer')` (`isLevelProvided` freezes an author-set level), and a parent only pushes to direct child layers.
  Known edge cases (from reading the code, not run): layers copied with `cloneNode`/`outerHTML` carry the reflected `level="N"` attribute and are
  treated as explicit; layers inside a shadow root do not see an outer layer (CSS custom properties still inherit); a modal portalled to `<body>`
  resets to level 0. Relevant when the harness renders layered UI.

## 14. Follow-ups worth watching in the Carbon repo

- Flip signs: the React story gains `export default`, `@carbon/styles/scss/_themes.scss` forwards `$light`/`$dark`, `src/index.ts` of
  `@carbon/themes` exports the v12 maps, or `docs/migration/v12.md` gains the v11-to-v12 token mapping. At that point the extractor
  should point at the final, supported API (and the `experimental` flag in `$extensions` disappears).
- The 20 `next`-only names and the spec `status` values (`experimental` / `unresolved`) will change as the token set is completed;
  re-run the coverage numbers of section 10 against each new beta.
- Draft PR #23536 (theme name aliases) would add `v12White|G10|G90|G100` and Sass `experimental-v12-*` names; if merged it changes how a
  consumer should reference the tokens.

## 15. Commands used (to reproduce the checks)

```bash
# resolve dist-tags and pin exact versions
npm view @carbon/web-components dist-tags --json
npm view @carbon/themes dist-tags --json
# unpack to inspect (no install needed)
npm pack @carbon/themes@12.0.0-beta.1 && tar xzf carbon-themes-12.0.0-beta.1.tgz
# diff two tags of a package
npm diff --diff=@carbon/web-components@3.0.0-alpha.26 --diff=@carbon/web-components@3.0.0-beta.17 --diff-name-only
# Carbon repo lookups (needs gh auth)
gh api "search/code?q=repo:carbon-design-system/carbon+v12-light&per_page=30" --jq '.items[].path'
gh api repos/carbon-design-system/carbon/contents/docs/migration/v12.md -H "Accept: application/vnd.github.raw"
```
