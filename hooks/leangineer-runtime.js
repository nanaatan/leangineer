#!/usr/bin/env node
// leangineer — shared runtime state and hook output formatting

const fs = require('fs');
const path = require('path');
const { createHash } = require('crypto');
const { getClaudeDir } = require('./leangineer-config');

const STATE_FILE = '.leangineer-active';

function getStatePaths() {
  const stateDir = getClaudeDir();
  const sharedPath = path.join(stateDir, STATE_FILE);
  const projectDir = (process.env.CLAUDE_PROJECT_DIR || '').trim();
  const projectPath = projectDir
    ? path.join(
        stateDir,
        'leangineer-modes',
        createHash('sha256').update(path.normalize(projectDir)).digest('hex'),
      )
    : null;
  return { projectPath, sharedPath };
}

function setMode(mode) {
  const { projectPath, sharedPath } = getStatePaths();
  for (const file of [projectPath, sharedPath]) {
    if (!file) continue;
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, mode, 'utf8');
  }
}

function clearMode() {
  const { projectPath, sharedPath } = getStatePaths();
  for (const file of [projectPath, sharedPath]) {
    if (!file) continue;
    try {
      fs.unlinkSync(file);
    } catch (e) {
      // Ignore already-absent state file.
    }
  }
}

function readMode() {
  const { projectPath, sharedPath } = getStatePaths();
  try {
    return fs.readFileSync(projectPath || sharedPath, 'utf8').trim() || null;
  } catch (e) {
    return null;
  }
}

// Write synchronously because hooks call process.exit(0) immediately after.
function writeOut(text) {
  fs.writeSync(1, text);
}

function writeHookOutput(event, context = '') {
  if (!context) return;
  // SubagentStart requires hookSpecificOutput JSON so Claude Code injects the
  // context into the spawned subagent; SessionStart and UserPromptSubmit accept
  // plain stdout.
  if (event === 'SubagentStart') {
    writeOut(
      JSON.stringify({
        hookSpecificOutput: {
          hookEventName: event,
          additionalContext: context,
        },
      }),
    );
    return;
  }
  writeOut(context);
}

module.exports = {
  STATE_FILE,
  getStatePaths,
  setMode,
  clearMode,
  readMode,
  writeHookOutput,
};
