#!/bin/bash
# Run each game's rule tests on the Mac (no Xcode needed): games/<Name>/Tests/main.swift
# is compiled together with games/<Name>/Sources/Rules/*.swift.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/tests
for tests in games/*/Tests/main.swift; do
  [ -e "$tests" ] || { echo "No tests yet"; exit 0; }
  dir="$(dirname "$(dirname "$tests")")"
  name="$(basename "$dir")"
  swiftc -o "build/tests/$name" "$dir"/Sources/Rules/*.swift "$tests"
  "build/tests/$name"
done
