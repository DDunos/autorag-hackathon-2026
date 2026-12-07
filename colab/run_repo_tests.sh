#!/bin/bash
# Runs on the Colab VM (Linux): clones AutoRAG main, applies /content/pr.patch, and runs the repo checks
# plus the test files that cannot run on Windows (they spawn shebang scripts and use ~/.cache paths).
# Detached; progress in /content/repo-tests.log, final line "REPO-TESTS-DONE <exit codes>".
set -u
BASE="${BASE:-82c7a6b}"
cd /content
export PATH="$HOME/.bun/bin:$PATH"
command -v bun > /dev/null || curl -fsSL https://bun.sh/install | bash > /dev/null 2>&1
node --version
rm -rf AutoRAG && git clone -q https://github.com/Marker-Inc-Korea/AutoRAG.git && cd AutoRAG
git checkout -q "$BASE" && git apply --whitespace=nowarn /content/pr.patch && git status --short
bun install --frozen-lockfile > /dev/null 2>&1; echo "install=$?"
node_modules/.bin/biome check . | tail -2; LINT=${PIPESTATUS[0]}
bun run typecheck > /dev/null 2>&1; TYPE=$?
FILES="test/embedding/device.test.ts test/embedding/daemon.test.ts test/agent/embedding-controls.test.ts test/cli/setup.test.ts test/embedding/resolve.test.ts"
node node_modules/vitest/vitest.mjs run $FILES 2>&1 | grep -E "✓|×|❯|Test Files|Tests |FAIL|Error" | head -60; TEST=${PIPESTATUS[0]}
echo "REPO-TESTS-DONE lint=$LINT typecheck=$TYPE test=$TEST"
