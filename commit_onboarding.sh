#!/usr/bin/env bash
# ─────────────────────────────────────────────────────
# commit_onboarding.sh
#
# Commits a client onboarding JSON file to the repository.
#
# Usage:
#   ./commit_onboarding.sh <path-to-json-file>
#
# Example:
#   ./commit_onboarding.sh ~/Downloads/siemens_energy_onboarding.json
#
# The script will:
#   1. Validate the JSON file exists and is valid JSON
#   2. Extract the company name from the JSON
#   3. Copy it into the responses/ directory
#   4. Stage and commit with a descriptive message
# ─────────────────────────────────────────────────────

set -euo pipefail

RESPONSES_DIR="$(cd "$(dirname "$0")" && pwd)/responses"

# ── Check arguments ──
if [ $# -lt 1 ]; then
    echo "Usage: $0 <path-to-onboarding-json>"
    echo ""
    echo "Example:"
    echo "  $0 ~/Downloads/siemens_energy_onboarding.json"
    exit 1
fi

INPUT_FILE="$1"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: File not found: $INPUT_FILE"
    exit 1
fi

# ── Validate JSON ──
if ! python3 -m json.tool "$INPUT_FILE" > /dev/null 2>&1; then
    echo "Error: Invalid JSON in $INPUT_FILE"
    exit 1
fi

# ── Extract company name for the commit message ──
COMPANY_NAME=$(python3 -c "
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
print(data.get('company', {}).get('name', 'Unknown'))
" "$INPUT_FILE" 2>/dev/null || echo "Unknown")

# ── Copy into responses/ directory ──
mkdir -p "$RESPONSES_DIR"
BASENAME=$(basename "$INPUT_FILE")
DEST="$RESPONSES_DIR/$BASENAME"

cp "$INPUT_FILE" "$DEST"
echo "Copied to $DEST"

# ── Stage and commit ──
cd "$(dirname "$0")"
git add "responses/$BASENAME"
git commit -m "Add onboarding data for $COMPANY_NAME"

echo ""
echo "Done. Committed onboarding data for: $COMPANY_NAME"
echo "File: responses/$BASENAME"
echo ""
echo "To push:  git push"
