#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "Run this script on Linux." >&2
    exit 1
fi

build_dir="${SWIFT_BUILD_PATH:-/tmp/swift-talk-size-build}"

swift build --scratch-path "$build_dir" -c release --product swift-talk
cp "$build_dir/release/swift-talk" "$build_dir/release/swift-talk-dynamic"

swift build --scratch-path "$build_dir" -c release --product swift-talk --static-swift-stdlib
cp "$build_dir/release/swift-talk" "$build_dir/release/swift-talk-static-swift"

echo
echo "Sizes"
ls -lh "$build_dir/release/swift-talk-dynamic" "$build_dir/release/swift-talk-static-swift"

echo
echo "Dynamic dependencies"
file "$build_dir/release/swift-talk-dynamic"
ldd "$build_dir/release/swift-talk-dynamic" || true

echo
echo "Static Swift standard library dependencies"
file "$build_dir/release/swift-talk-static-swift"
ldd "$build_dir/release/swift-talk-static-swift" || true
