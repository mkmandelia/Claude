// Generates the Android wrapper project (./twa) from twa-manifest.json using @bubblewrap/core.
const path = require('path');
const fs = require('fs');
const { TwaManifest, TwaGenerator, ConsoleLog } = require(process.env.BW_CORE || '@bubblewrap/core');
(async () => {
  const json = JSON.parse(fs.readFileSync(path.join(__dirname, 'twa-manifest.json'), 'utf8'));
  const manifest = new TwaManifest(json);
  const errs = manifest.validate ? manifest.validate() : null;
  if (errs) { console.error('Manifest problem:', errs); process.exit(1); }
  const out = path.join(__dirname, 'twa');
  fs.mkdirSync(out, { recursive: true });
  await new TwaGenerator().createTwaProject(out, manifest, new ConsoleLog('gen'));
  console.log('Project written to', out);
})().catch(e => { console.error(e); process.exit(1); });
