#!/usr/bin/env bash
# Download one season again, for example: scripts/refresh_data.sh 2026-27
set -euo pipefail
season="${1:?Give a season, such as 2026-27}"
cd "$(dirname "$0")/.."
curl -fsSL -o "data/raw/$season.json.tmp" \
  "https://raw.githubusercontent.com/openfootball/football.json/master/$season/en.1.json"
mv "data/raw/$season.json.tmp" "data/raw/$season.json"
