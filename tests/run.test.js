// node --test tests/run.test.js   (needs `lean` on PATH)
const test = require('node:test');
const assert = require('node:assert');
const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const root = path.join(__dirname, '..');
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'leangineer-'));
const env = { ...process.env, HOME: tmp, CLAUDE_CONFIG_DIR: tmp, CLAUDE_PLUGIN_ROOT: root, CLAUDE_PLUGIN_DATA: tmp };
const hook = (name, input) =>
  spawnSync('node', [path.join(root, 'hooks', name)], { input: JSON.stringify(input), env, encoding: 'utf8' });

test('hooks load the rules, and off silences them', () => {
  assert.match(hook('leangineer-activate.js', {}).stdout, /LEANGINEER MODE ACTIVE/);
  assert.match(hook('leangineer-mode-tracker.js', { prompt: '/leangineer off' }).stdout, /OFF/);
  assert.doesNotMatch(hook('leangineer-subagent.js', {}).stdout, /Loop control/);
});

test('the template passes and a hand-typed number fails it', () => {
  const model = path.join(root, 'template', 'Model.lean');
  assert.strictEqual(spawnSync('lean', [model]).status, 0);
  const src = fs.readFileSync(model, 'utf8');
  const broken = src.replace('Deliver a {pickup_code_digits}-digit', 'Deliver a 9-digit');
  assert.notStrictEqual(broken, src);
  const copy = path.join(tmp, 'Model.lean');
  fs.writeFileSync(copy, broken);
  assert.notStrictEqual(spawnSync('lean', [copy]).status, 0);
});
