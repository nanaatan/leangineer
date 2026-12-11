#!/usr/bin/env node
// leangineer — Claude Code SubagentStart hook
//
// Injects the entry ruleset into spawned subagents whenever leangineer is
// active. Optional scoping: set LEANGINEER_SUBAGENT_MATCHER to a regex tested
// against agent_type (case-insensitive, fails open on invalid regex or error).

const vm = require('vm');
const { getLeangineerInstructions } = require('./leangineer-instructions');
const { readMode, writeHookOutput } = require('./leangineer-runtime');

const mode = readMode();
if (mode !== 'on') {
  process.exit(0);
}

function inject() {
  try {
    writeHookOutput('SubagentStart', getLeangineerInstructions());
  } catch (e) {
    // Never fail a subagent spawn on stdout error.
  }
}

let matcherRe = null;
try {
  if (process.env.LEANGINEER_SUBAGENT_MATCHER) {
    matcherRe = new RegExp(process.env.LEANGINEER_SUBAGENT_MATCHER, 'i');
  }
} catch (e) {
  matcherRe = null;
}

// Fast synchronous path when no matcher is configured.
if (!matcherRe) {
  inject();
  process.exit(0);
}

let input = '';
let done = false;

function finish() {
  if (done) return;
  done = true;

  let agentType = '';
  try {
    const parsed = JSON.parse(input.replace(/^\uFEFF/, ''));
    agentType = String(parsed.agent_type || '').trim();
  } catch (e) {
    // Malformed payload fails open and injects.
  }

  let matches = true;
  try {
    if (agentType) {
      matches = vm.runInNewContext(
        're.test(s)',
        { re: matcherRe, s: agentType },
        { timeout: 100 },
      );
    }
  } catch (e) {
    matches = true;
  }

  if (matches) {
    inject();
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
