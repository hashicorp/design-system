/**
 * Copyright IBM Corp. 2021, 2026
 * SPDX-License-Identifier: MPL-2.0
 */

import { extractCarbonV11Tokens } from './extract-carbon-parts/v11/extractCarbonV11Tokens.ts';

// PROCESS THE CARBON DEPENDENCIES TO EXTRACT THEIR TOKENS

(async () => {
  try {
    console.log('\n==============================================\n');
    console.log('Carbon tokens extraction started...');

    await extractCarbonV11Tokens();

    console.log('\nCarbon tokens extraction completed!');
    console.log('\n==============================================');
  } catch (err) {
    console.error(err);
    process.exit(1);
  }
})();
