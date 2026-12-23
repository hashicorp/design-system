/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import fs from 'fs-extra';
import path, { dirname } from 'path';
import { fileURLToPath } from 'url';

import { extractColors } from './extractColors.ts';
import { extractMotion } from './extractMotion.ts';
import { extractLayout } from './extractLayout.ts';
import { extractTypography } from './extractTypography.ts';
import { extractThemes } from './extractThemes.ts';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
export const destinationCarbonFolder = path.resolve(__dirname, '../../../src/carbon-extracted/v11');

export async function extractCarbonV11Tokens(): Promise<void> {
  console.log('\n------------------');
  console.log('\nCarbon v11 tokens');
  console.log('\n------------------');

  console.log('\nCleaning up Carbon v11 target folder...');
  fs.emptyDirSync(destinationCarbonFolder);

  console.log('\nProcessing "@carbon/colors" (v11)');
  await extractColors();
  console.log('\nProcessing "@carbon/motion" (v11)');
  await extractMotion();
  console.log('\nProcessing "@carbon/layout" (v11)');
  await extractLayout();
  console.log('\nProcessing "@carbon/type" (v11)');
  await extractTypography();
  console.log('\nProcessing "@carbon/themes" (v11)');
  await extractThemes();
}
