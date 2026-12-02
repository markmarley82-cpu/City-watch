// Runs tools/bake-startup-cache.js with Chrome from CHROME_PATH when Playwright's own browser
// is not installed:  CW_BAKE_CMD="node tools/jam-itch/bake.js" python3 tools/jam-itch/build.py
const pw = require('playwright');
if (process.env.CHROME_PATH) {
  const launch = pw.chromium.launch.bind(pw.chromium);
  pw.chromium.launch = (opts = {}) => launch({ ...opts, executablePath: process.env.CHROME_PATH });
}
// The bake tool reads its site folder from argv[2]; this wrapper keeps that position.
require('../bake-startup-cache.js');
