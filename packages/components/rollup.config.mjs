/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { Addon } from '@embroider/addon-dev/rollup';
import { babel } from '@rollup/plugin-babel';
import { fileURLToPath } from 'url';
import copy from 'rollup-plugin-copy';
import process from 'process';
import path from 'node:path';
import * as sass from 'sass';
import { sanitizeGeneratedCssHeadersWithSourceMap } from './scripts/styles/sanitize-generated-css-headers.mjs';

const addon = new Addon({
  srcDir: 'src',
  destDir: 'dist',
});

// Custom SCSS compilation plugin for Rollup
function addScssCompilationPlugins(options) {
  return options.map(({ inputFile, outputFile, loadPaths }) => ({
    name: `rollup custom plugin to generate ${outputFile}`,
    generateBundle() {
      try {
        const inputFileFullPath = `src/styles/@hashicorp/${inputFile}`;
        const outputFileFullPath = `styles/@hashicorp/${outputFile}`;

        const result = sass.compile(inputFileFullPath, {
          sourceMap: true,
          loadPaths,
        });

        // Add all loaded files as watch dependencies in development mode
        if (process.env.development && result.loadedUrls) {
          for (const url of result.loadedUrls) {
            this.addWatchFile(fileURLToPath(url));
          }
        }

        const sanitizedOutput = sanitizeGeneratedCssHeadersWithSourceMap(
          result.css,
          result.sourceMap,
          {
            from: inputFileFullPath,
            to: outputFileFullPath,
          }
        );

        // Emit the compiled CSS
        this.emitFile({
          type: 'asset',
          fileName: outputFileFullPath,
          source: sanitizedOutput.css,
        });

        // Emit the source map
        if (sanitizedOutput.sourceMap) {
          this.emitFile({
            type: 'asset',
            fileName: `${outputFileFullPath}.map`,
            source: JSON.stringify(sanitizedOutput.sourceMap),
          });
        }
      } catch (error) {
        this.error(
          `Failed to compile SCSS file "${inputFile}": ${error.message}`
        );
      }
    },
  }));
}

const plugins = [
  // These are the modules that users should be able to import from your
  // addon. Anything not listed here may get optimized away.
  addon.publicEntrypoints(['**/*.{js,ts}', 'index.js', 'template-registry.js']),

  // These are the modules that should get reexported into the traditional
  // "app" tree. Things in here should also be in publicEntrypoints above, but
  // not everything in publicEntrypoints necessarily needs to go here.
  addon.appReexports(
    [
      'components/**/!(*types).js',
      'helpers/**/*.js',
      'modifiers/**/*.js',
      'services/**/!(*types).js',
      'instance-initializers/**/*.js',
    ],
    {
      // internal modules that live next to a component or modifier but aren't
      // one, so they must not be resolvable from the app
      exclude: [
        'components/hds/advanced-table/utils.js',
        'components/hds/composite/navigation.js',
        'modifiers/hds-advanced-table-cell/dom-management.js',
        'modifiers/hds-code-editor/highlight-styles/hds-highlight-style.js',
        'modifiers/hds-code-editor/languages/rego.js',
        'modifiers/hds-code-editor/languages/sentinel.js',
        'modifiers/hds-code-editor/linters/json-linter.js',
        'modifiers/hds-code-editor/themes/hds-theme.js',
        'modifiers/hds-code-editor/types.js',
      ],
      mapFilename: (filename) => {
        if (filename.endsWith('/index.js')) {
          return path.dirname(filename) + '.js';
        }
      },
    }
  ),

  // Follow the V2 Addon rules about dependencies. Your code can import from
  // `dependencies` and `peerDependencies` as well as standard Ember-provided
  // package names.
  addon.dependencies(),

  // We use a custom plugin for the Sass/SCSS compilation
  // so we can have multiple input and multiple outputs
  ...addScssCompilationPlugins(
    // files that will be compiled
    [
      {
        inputFile: 'design-system-components.scss',
        outputFile: 'design-system-components.css',
        loadPaths: [
          'node_modules/@hashicorp/design-system-tokens/dist/products/css',
        ],
      },
      {
        inputFile: 'design-system-components-common.scss',
        outputFile: 'design-system-components-common.css',
        loadPaths: [
          'node_modules/@hashicorp/design-system-tokens/dist/products/css',
        ],
      },
      {
        inputFile: 'design-system-power-select-overrides.scss',
        outputFile: 'design-system-power-select-overrides.css',
      },
      {
        inputFile: 'design-system-plex-fonts.scss',
        outputFile: 'design-system-plex-fonts.css',
        loadPaths: ['node_modules/@ibm'],
      },
    ]
  ),

  // Ensure that standalone .hbs files are properly integrated as Javascript.
  addon.hbs(),

  // Ensure that .gjs files are properly integrated as Javascript
  addon.gjs(),

  // Emit .d.ts declaration files via Glint v2
  addon.declarations(
    'declarations',
    'pnpm ember-tsc --declaration --project tsconfig.json'
  ),

  // This babel config should *not* apply presets or compile away ES modules.
  // It exists only to provide development niceties for you, like automatic
  // template colocation.
  //
  // By default, this will load the actual babel config from the file
  // babel.config.json.
  babel({
    extensions: ['.js', '.gjs', '.ts', '.gts'],
    babelHelpers: 'bundled',
  }),

  // Addons are allowed to contain imports of .css files, which we want rollup
  // to leave alone and keep in the published output.
  addon.keepAssets(['**/*.css', '**/*.scss']),

  copy({
    targets: [
      // Copy readme and license files into published package
      { src: 'README.md', dest: 'dist' },
      { src: 'LICENSE.md', dest: 'dist' },
      // Copy Sass files for consumers to use directly
      { src: 'src/styles', dest: 'dist' },
      // Copy the IBM Plex fonts from the @ibm packages to the public folder
      {
        src: 'node_modules/@ibm/plex-sans/LICENSE.txt',
        dest: 'dist/public/assets/fonts',
      },
      {
        src: [
          'node_modules/@ibm/plex-sans/fonts/complete/woff2/IBMPlexSans-Italic.woff2',
          'node_modules/@ibm/plex-sans/fonts/complete/woff2/IBMPlexSans-Regular.woff2',
          'node_modules/@ibm/plex-sans/fonts/complete/woff2/IBMPlexSans-SemiBold.woff2',
          'node_modules/@ibm/plex-sans/fonts/complete/woff2/IBMPlexSans-SemiBoldItalic.woff2',
          'node_modules/@ibm/plex-mono/fonts/complete/woff2/IBMPlexMono-Italic.woff2',
          'node_modules/@ibm/plex-mono/fonts/complete/woff2/IBMPlexMono-Regular.woff2',
          'node_modules/@ibm/plex-mono/fonts/complete/woff2/IBMPlexMono-SemiBold.woff2',
          'node_modules/@ibm/plex-mono/fonts/complete/woff2/IBMPlexMono-SemiBoldItalic.woff2',
        ],
        dest: 'dist/public/assets/fonts/complete/woff2',
      },
      {
        src: [
          'node_modules/@ibm/plex-sans/fonts/split/woff2/IBMPlexSans-Regular-*.woff2',
          'node_modules/@ibm/plex-sans/fonts/split/woff2/IBMPlexSans-Italic-*.woff2',
          'node_modules/@ibm/plex-sans/fonts/split/woff2/IBMPlexSans-SemiBold-*.woff2',
          'node_modules/@ibm/plex-sans/fonts/split/woff2/IBMPlexSans-SemiBoldItalic-*.woff2',
          'node_modules/@ibm/plex-mono/fonts/split/woff2/IBMPlexMono-Regular-*.woff2',
          'node_modules/@ibm/plex-mono/fonts/split/woff2/IBMPlexMono-Italic-*.woff2',
          'node_modules/@ibm/plex-mono/fonts/split/woff2/IBMPlexMono-SemiBold-*.woff2',
          'node_modules/@ibm/plex-mono/fonts/split/woff2/IBMPlexMono-SemiBoldItalic-*.woff2',
        ],
        dest: 'dist/public/assets/fonts/split/woff2',
      },
    ],
    hook: 'writeBundle',
    copySync: true,
    copyOnce: true,
    // verbose: true,
  }),

  // After bundle is written, copy built CSS to Showcase app
  copy({
    hook: 'writeBundle',
    targets: [
      {
        src: 'dist/styles/@hashicorp/*.css',
        dest: '../../showcase/public/assets/styles/@hashicorp',
      },
    ],
  }),
];

if (!process.env.development) {
  // Remove leftover build artifacts when starting a new build.
  plugins.push(addon.clean());
}

export default {
  // This provides defaults that work well alongside `publicEntrypoints` below.
  // You can augment this if you need to.
  output: addon.output(),
  plugins: plugins,
  external: ['ember-modifier', 'prismjs'],
};
