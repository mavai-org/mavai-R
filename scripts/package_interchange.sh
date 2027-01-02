#!/bin/sh
# Build a fresh interchange asset, retaining its historical root layout.
set -eu
out_dir=$(cd "$(dirname "$1")" && pwd)
archive="$out_dir/$(basename "$1")"
if [ -e "$archive" ]; then
  echo "Output already exists: $archive" >&2
  exit 1
fi
cd "$(dirname "$0")/.."
(cd schema && zip -q "$archive" mavai-explore-1.schema.json mavai-optimize-1.schema.json mavai-baseline-1.schema.json mavai-baseline-2.schema.json mavai-paired-test-1.schema.json mavai-decision-*.schema.json verdict-*.xsd mavai-mock-lm-1.schema.json)
(cd inst/interchange && zip -qg "$archive" *.yaml *.xml README.md && zip -qrg "$archive" decision-comparison judge-bindings paired-test)
zip -qg "$archive" scripts/judge_bindings/replay.py scripts/judge_bindings/check_invariants.py scripts/judge_bindings/validate_record.py
zip -qg "$archive" scripts/check_service_delivery.py
zip -qg "$archive" scripts/check_paired_test.py
