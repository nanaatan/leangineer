#!/usr/bin/env node
// leangineer — loads entry rules from skills/leangineer/SKILL.md

const fs = require('fs');
const path = require('path');

const SKILL_PATH = path.join(__dirname, '..', 'skills', 'leangineer', 'SKILL.md');

function stripFrontmatter(body) {
  return String(body || '').replace(/^---[\s\S]*?---\s*/, '').trim();
}

function getFallbackInstructions() {
  return [
    'LEANGINEER MODE ACTIVE',
    '',
    'Two loops: release loop (proposal -> slices -> release report; design up front only what slices share: data model, contracts, security, SLOs) and slice loop (one thin end-to-end feature: design -> build -> test -> slice report).',
    'Sessions: a session is not a loop — keep it while cache is warm and context small; end it at an approval wait, a slice end, or bloated context. The repo holds the state.',
    'Use /leangineer:proposal to draft or amend a spec, /leangineer:lean for Lean-first model rules, /leangineer:report for slice/release reports, /leangineer:audit for claim-drift and coverage checks, and /leangineer:help for the command card.',
    'Pause for this session with /leangineer off; resume with /leangineer on.',
    'Loop control: classify every gap (bug, design gap, goal change, nice-to-have). Only a gap blocking a must requirement or SLO reopens the proposal. At most 2 amendments per release and open blocking gaps must decrease each round; otherwise stop for a human decision.',
    'Honesty and safety: mark facts verified or unverified, never self-approve a gate, and require an explicit yes before irreversible actions.',
  ].join('\n');
}

function getLeangineerInstructions() {
  try {
    const body = stripFrontmatter(fs.readFileSync(SKILL_PATH, 'utf8'));
    if (body) {
      return 'LEANGINEER MODE ACTIVE\n\n' + body;
    }
  } catch (e) {
    // Fall back to embedded summary if SKILL.md is unreadable.
  }
  return getFallbackInstructions();
}

module.exports = {
  SKILL_PATH,
  stripFrontmatter,
  getFallbackInstructions,
  getLeangineerInstructions,
};
