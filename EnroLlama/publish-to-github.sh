#!/bin/bash
# Publish EnroLlama to GitHub. Run this after creating the repo on GitHub.
#
# BEFORE RUNNING:
#   1. Go to https://github.com/new
#   2. Repository name: EnroLlama (or your choice)
#   3. Public, leave "Add README" UNCHECKED
#   4. Create repository
#   5. Edit this file: replace ganidran below with your GitHub username
#
set -e

cd "$(dirname "$0")"

GITHUB_USERNAME="ganidran"
REPO_NAME="enrollama"
# Full repo: https://github.com/ganidran/enrollama

# Commit if there are uncommitted changes
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    git add .
    git commit -m "Initial release v1.0.0"
fi

# Add remote (skip if already added)
if ! git remote get-url origin 2>/dev/null; then
    git remote add origin "https://github.com/${GITHUB_USERNAME}/${REPO_NAME}.git"
fi

# Push
git branch -M main
git push -u origin main

echo ""
echo "Done! Your repo is at: https://github.com/${GITHUB_USERNAME}/${REPO_NAME}"
