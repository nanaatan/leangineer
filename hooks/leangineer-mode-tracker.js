#!/usr/bin/env node
// leangineer — Claude Code UserPromptSubmit hook
//
// Tracks on/off toggles so SessionStart (compact) and SubagentStart stay in sync:
//   - /leangineer off (or "stop leangineer") -> turns off for this session
//   - /leangineer on                         -> turns on and loads entry rules
//   - /leangineer                            -> reports active, or turns on if off
//   - /leangineer default on|off             -> saves default for future sessions

const { isDeactivationCommand, normalizeMode, writeDefaultMode } = require('./leangineer-config');
const { getLeangineerInstructions } = require('./leangineer-instructions');
const { clearMode, readMode, setMode, writeHookOutput } = require('./leangineer-runtime');

let input = '';
let done = false;

function finish() {
  if (done) return;
  done = true;

  try {
    const parsed = JSON.parse(input.replace(/^\uFEFF/, ''));
    const prompt = String(parsed.prompt || '').trim().toLowerCase();
    if (!prompt) return;

    if (/^[/@$]leangineer(?:\b|:)/.test(prompt)) {
      const parts = prompt.split(/\s+/);
      const cmd = parts[0].replace(/^[@$]/, '/');
      const arg = parts[1] || '';

      // Only intercept the entry command; leave /leangineer:proposal, :audit, etc. alone.
      if (cmd === '/leangineer' || cmd === '/leangineer:leangineer') {
        if (arg === 'default') {
          const dmode = normalizeMode(parts[2]);
          if (dmode) {
            writeDefaultMode(dmode);
            writeHookOutput(
              'UserPromptSubmit',
              'LEANGINEER DEFAULT SET — new sessions start with leangineer ' + dmode + '.',
            );
          }
          return;
        }

        if (arg === 'off') {
          clearMode();
          writeHookOutput(
            'UserPromptSubmit',
            'LEANGINEER MODE OFF — paused for this session. Run /leangineer on to resume.',
          );
          return;
        }

        if (arg === 'on') {
          setMode('on');
          writeHookOutput(
            'UserPromptSubmit',
            'LEANGINEER MODE ON\n\n' + getLeangineerInstructions(),
          );
          return;
        }

        if (arg === '') {
          if (readMode() === 'on') {
            writeHookOutput('UserPromptSubmit', 'LEANGINEER MODE ACTIVE');
          } else {
            setMode('on');
            writeHookOutput(
              'UserPromptSubmit',
              'LEANGINEER MODE ON\n\n' + getLeangineerInstructions(),
            );
          }
          return;
        }
      }
    }

    if (isDeactivationCommand(prompt)) {
      clearMode();
      writeHookOutput(
        'UserPromptSubmit',
        'LEANGINEER MODE OFF — paused for this session. Run /leangineer on to resume.',
      );
    }
  } catch (e) {
    // Silent fail — never block user prompts.
  }
}

process.stdin.on('data', (chunk) => {
  input += chunk;
});
process.stdin.on('end', () => {
  finish();
  process.exit(0);
});
process.stdin.on('error', () => {
  finish();
  process.exit(0);
});
setTimeout(() => {
  finish();
  process.exit(0);
}, 1000);
