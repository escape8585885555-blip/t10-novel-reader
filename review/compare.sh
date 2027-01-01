#!/usr/bin/env bash
# Run from the PR repository root. Pass the reference repository root as $1.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
driver="$PWD/device/reader/testdata/layout.go"
compare() {
  cd "$1/device"
  go run "$driver" > "$work/$2.txt"
  cp -R preview_data "$work/$2-data"
  go run ./cmd/preview -dir "$work/$2-data" -out "$work/$2-png"
}
(compare "$1" old)
(compare . new)
test "$(wc -l < "$work/old.txt")" -eq 2000
diff -q "$work/old.txt" "$work/new.txt"
test "$(find "$work/old-png" -name '*.png' | wc -l)" -eq 16
diff -qr "$work/old-png" "$work/new-png"
echo "2000 identical layout results, 16 identical PNG files"
