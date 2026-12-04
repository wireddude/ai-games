#!/bin/bash
# Commit everything, then stamp the resulting short hash into skyfusion-v2.html's
# BUILD constant (a commit can't contain its own hash, so the stamp is a tiny
# follow-up commit). Pushes to ai-games with the store→osxkeychain fallback.
# Usage: ./stamp.sh "<commit message>"
set -e
cd "$(dirname "$0")"

git add -A
if ! git diff-index --quiet HEAD --; then
  git -c commit.gpgsign=false commit -m "${1:-update}" --quiet
fi
H=$(git rev-parse --short HEAD)

# Replace the BUILD constant with the real hash.
sed -i '' "s/const BUILD = \"[^\"]*\";/const BUILD = \"$H\";/" skyfusion-v2.html
if ! git diff-index --quiet HEAD --; then
  git add skyfusion-v2.html
  git -c commit.gpgsign=false commit -m "build stamp $H" --quiet
fi

echo "Stamped build $H — pushing..."
GIT_TERMINAL_PROMPT=0 GIT_CONFIG_NOSYSTEM=1 git -c credential.helper=store push ai-games master 2>&1 \
  || GIT_TERMINAL_PROMPT=0 git -c credential.helper=osxkeychain push ai-games master 2>&1 | grep -v -- '-25308'
echo "Done. The game will show: build $H"