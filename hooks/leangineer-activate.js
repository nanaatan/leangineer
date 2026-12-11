#!/usr/bin/env node
// leangineer — Claude Code SessionStart hook
//
// Runs on startup, resume, clear, and compact:
//   - On compact, preserves the current session state (on or off).
//   - Otherwise loads the configured default mode (default: on).
//   - When active, records state and injects the entry ruleset.

const { getDefaultMode } = require('./leangineer-config');
const { getLeangineerInstructions } = require('./leangineer-instructions');
const { clearMode, readMode, setMode, writeHookOutput } = require('./leangineer-runtime');

function activate(mode) {
  if (mode === 'off') {
    clearMode();
    return;
  }

  try {
    setMode('on');
  } catch (e) {
    // Flag persistence is best-effort; never block session start.
  }

  try {
    writeHookOutput('SessionStart', getLeangineerInstructions());
  } catch (e) {
    // Ignore stdout/EPIPE errors at exit.
  }
}

let input = '';
let done = false;

function finish() {
  if (done) return;
  done = true;

  let source = '';
  try {
    const parsed = JSON.parse(input.replace(/^\uFEFF/, ''));
    source = String(parsed.source || '');
  } catch (e) {
    // Empty or malformed stdin defaults to a fresh session.
  }

  const mode = source === 'compact' ? (readMode() || 'off') : getDefaultMode();
  activate(mode);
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
