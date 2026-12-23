/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import fs from 'fs-extra';

import { destinationCarbonFolder } from './extractCarbonV11Tokens.ts';

export async function saveCarbonDtcgTokensAsJsonFile({ obj, group, file } : { obj: object, group: string, file: string }): Promise<void> {

  const destFolderPath = `${destinationCarbonFolder}/${group}`;
  const destFilePath = `${destFolderPath}/${file}.json`;

  const content = {
    'carbon-v11': {
      [group]: { ...obj }
    }
  };

  try {
    await fs.ensureDir(destFolderPath);
    await fs.writeJson(destFilePath, content, { spaces: 2 });
    console.log(`- saved "${group}/${file}.json" file`);
  } catch (err) {
    console.error(err);
  }
}
