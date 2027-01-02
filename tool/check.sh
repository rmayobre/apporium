#!/usr/bin/env bash
# Everything that runs on every change (spec 011).
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed packages server client tool
flutter analyze --fatal-infos
(cd packages/shared && dart test)
(cd server && dart test)
(cd client && flutter test)
