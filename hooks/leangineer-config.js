#!/usr/bin/env node
// leangineer — shared configuration resolver
//
// Resolution order for default mode:
//   1. LEANGINEER_DEFAULT_MODE environment variable ('on' | 'off')
//   2. Config file defaultMode field:
//      - $XDG_CONFIG_HOME/leangineer/config.json (if set)
//      - ~/.config/leangineer/config.json (POSIX fallback)
//      - %APPDATA%\leangineer\config.json (Windows fallback)
//   3. 'on'

const fs = require('fs');
const path = require('path');
const os = require('os');

const DEFAULT_MODE = 'on';
const VALID_MODES = ['on', 'off'];

function normalizeMode(mode) {
  if (typeof mode !== 'string') return null;
  const normalized = mode.trim().toLowerCase();
  return VALID_MODES.includes(normalized) ? normalized : null;
}

// Require the full message to be a standalone deactivation command so normal
// prose mentioning the words never turns leangineer off mid-task.
function isDeactivationCommand(text) {
  const t = String(text || '').trim().toLowerCase().replace(/[.!?\s]+$/, '');
  return t === 'stop leangineer' || t === 'leangineer off';
}

function getConfigDir() {
  if (process.env.XDG_CONFIG_HOME) {
    return path.join(process.env.XDG_CONFIG_HOME, 'leangineer');
  }
  if (process.platform === 'win32') {
    return path.join(
      process.env.APPDATA || path.join(os.homedir(), 'AppData', 'Roaming'),
      'leangineer',
    );
  }
  return path.join(os.homedir(), '.config', 'leangineer');
}

function getConfigPath() {
  return path.join(getConfigDir(), 'config.json');
}

function getClaudeDir() {
  return process.env.CLAUDE_CONFIG_DIR || path.join(os.homedir(), '.claude');
}

function getDefaultMode() {
  const envMode = normalizeMode(process.env.LEANGINEER_DEFAULT_MODE);
  if (envMode) return envMode;

  try {
    const raw = fs.readFileSync(getConfigPath(), 'utf8').replace(/^\uFEFF/, '');
    const config = JSON.parse(raw);
    const configMode = normalizeMode(config.defaultMode);
    if (configMode) return configMode;
  } catch (e) {
    // Missing or malformed config falls through to default.
  }

  return DEFAULT_MODE;
}

function writeDefaultMode(mode) {
  const normalized = normalizeMode(mode);
  if (!normalized) return null;

  const configPath = getConfigPath();
  fs.mkdirSync(path.dirname(configPath), { recursive: true });
  let config = {};
  try {
    const raw = fs.readFileSync(configPath, 'utf8').replace(/^\uFEFF/, '');
    const parsed = JSON.parse(raw);
    if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
      config = parsed;
    }
  } catch (e) {
    // Ignore missing or corrupt config and start fresh.
  }
  config.defaultMode = normalized;
  fs.writeFileSync(configPath, JSON.stringify(config, null, 2), 'utf8');
  return normalized;
}

module.exports = {
  DEFAULT_MODE,
  VALID_MODES,
  normalizeMode,
  isDeactivationCommand,
  getConfigDir,
  getConfigPath,
  getClaudeDir,
  getDefaultMode,
  writeDefaultMode,
};
