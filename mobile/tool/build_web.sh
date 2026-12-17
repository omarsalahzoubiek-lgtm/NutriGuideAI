#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Keep the SQLite module aligned with pubspec.lock. Never ship an unchecked download.
sha=efd308be92a34f3aa15f289a37f213b0230fd80888a1364326ee29579d892d37
if ! echo "$sha  web/sqlite3.wasm" | sha256sum --check --status 2>/dev/null; then
  curl --fail --location --retry 3 --proto '=https' --proto-redir '=https' \
    https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.8.0/sqlite3.wasm \
    -o web/sqlite3.wasm
fi
echo "$sha  web/sqlite3.wasm" | sha256sum --check
dart compile js -O2 --no-source-maps -o web/drift_worker.js tool/drift_worker.dart
rm -f web/drift_worker.js.deps
flutter build web --release --no-pub --no-web-resources-cdn --no-wasm-dry-run "$@"
