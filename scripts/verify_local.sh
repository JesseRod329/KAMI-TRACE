#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PROJECT="KAMITrace.xcodeproj"
SCHEME="KAMITrace"

if [[ -f "project.yml" ]]; then
  xcodegen generate >/dev/null
fi

SIM_ID="$(xcrun simctl list devices available | awk -F '[()]' '/iPhone 16/ {print $2; exit}')"
if [[ -z "${SIM_ID}" ]]; then
  SIM_ID="$(xcrun simctl list devices available | awk -F '[()]' '/iPhone/ {print $2; exit}')"
fi

if [[ -z "${SIM_ID}" ]]; then
  echo "No available iOS simulator found."
  exit 1
fi

DESTINATION="id=${SIM_ID}"

printf "\n==> Building (%s)\n" "$SCHEME"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "$DESTINATION" build

printf "\n==> Testing (%s)\n" "$SCHEME"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "$DESTINATION" test

printf "\n==> Static Analyze (%s)\n" "$SCHEME"
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -destination "generic/platform=iOS Simulator" analyze

printf "\nLocal verification passed.\n"
