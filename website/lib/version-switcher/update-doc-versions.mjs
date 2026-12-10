/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const COMPONENTS_PACKAGE_JSON_PATH = path.resolve(
  __dirname,
  '../../../packages/components/package.json',
);
const DOC_VERSIONS_PATH = path.resolve(
  __dirname,
  '../../public/doc-versions.json',
);

const CANONICAL_URL = 'https://helios.hashicorp.design/';
// This format is defined in `.github/workflows/create-vercel-alias.yml`
const getArchivedUrl = (version) =>
  `https://hds-website-${version.replaceAll('.', '-')}.vercel.app/`;

const STABLE_VERSION_REGEX = /^\d+\.\d+\.\d+$/;

const readJson = (filePath) => JSON.parse(fs.readFileSync(filePath, 'utf8'));

// Keeps the format already used in the file (one version per line)
const serialize = ({ $comment, latest, versions }) => {
  const entries = versions
    .map(
      ({ version, url }) =>
        `    { "version": ${JSON.stringify(version)}, "url": ${JSON.stringify(url)} }`,
    )
    .join(',\n');

  return `{\n  "$comment": ${JSON.stringify($comment)},\n  "latest": ${JSON.stringify(latest)},\n  "versions": [\n${entries}\n  ]\n}\n`;
};

const main = () => {
  const { version } = readJson(COMPONENTS_PACKAGE_JSON_PATH);

  if (!STABLE_VERSION_REGEX.test(version)) {
    console.log(
      `Skipping: "${version}" is not a stable "x.y.z" version, doc-versions.json left untouched.`,
    );
    return;
  }

  const manifest = readJson(DOC_VERSIONS_PATH);

  const versions = [
    version,
    ...manifest.versions
      .map((entry) => entry.version)
      .filter((existing) => existing !== version),
  ];

  // Only the `latest` version points to the canonical website, all the others to their archived deployment.
  // Rebuilding every URL makes the script idempotent and demotes the previous "latest" when a new release is added.
  const updated = {
    ...manifest,
    latest: version,
    versions: versions.map((entry) => ({
      version: entry,
      url: entry === version ? CANONICAL_URL : getArchivedUrl(entry),
    })),
  };

  fs.writeFileSync(DOC_VERSIONS_PATH, serialize(updated));

  console.log(`doc-versions.json updated: latest is now ${version}`);
};

main();
