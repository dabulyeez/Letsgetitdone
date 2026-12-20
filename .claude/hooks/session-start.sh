#!/bin/bash
# SessionStart hook for Claude Code cloud sessions.
# This repo has no package manager or build step. The only tools it needs:
#   - node + the globally installed Playwright/Chromium (Daily Monitor smoke test)
#   - shellcheck (lint for the POSIX sh scripts in bin/)
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Linter for bin/*.sh scripts: install only if missing.
if ! command -v shellcheck >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y -qq shellcheck >/dev/null
fi

# Playwright comes preinstalled in cloud containers. Never install a second copy
# (it would not find the bundled browser); just warn if it is missing.
if ! node -e "require(require('child_process').execSync('npm root -g').toString().trim() + '/playwright')" >/dev/null 2>&1; then
  echo "session-start: global Playwright not found; the Daily Monitor smoke test will not run." >&2
fi
