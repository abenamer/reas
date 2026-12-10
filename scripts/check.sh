#!/usr/bin/env bash
# The one place that lists this repository's checks (REAS-DOC-006).
# CI, the README, CLAUDE.md, and the examples README all point here.
#
#   scripts/check.sh docs     documentation checker and its unit tests
#   scripts/check.sh rust     stable Cargo checks for every example crate
#   scripts/check.sh nightly  expected-error-code doctests and the fuzz target
#   scripts/check.sh audit    advisory scan of every committed lockfile; needs cargo-audit
#   scripts/check.sh all      docs, rust, and audit
#
# Each command prints the exact command it runs, so a report can name it.
set -euo pipefail
cd "$(dirname "$0")/.."

CRATES=(examples/ports-and-adapters examples/typestate examples/trust-boundary)
NIGHTLY=nightly-2026-10-23
# REAS-SEC-001: adopters copy these lockfiles as data, so each one is scanned
# whether or not anything in this repository builds it.
LOCKFILES=(
  examples/ports-and-adapters/Cargo.lock
  examples/typestate/Cargo.lock
  examples/trust-boundary/Cargo.lock
  examples/trust-boundary/fuzz/Cargo.lock
)
PLANTED_LOCKFILE=tests/fixtures/planted-advisory.lock

run() { printf '\n$ %s\n' "$*"; "$@"; }

docs() {
  run python3 scripts/check_docs.py
  run python3 -m unittest discover -s tests -v
}

rust() {
  for crate in "${CRATES[@]}"; do
    run cargo check --locked --manifest-path "$crate/Cargo.toml" --all-targets
    run cargo test --locked --manifest-path "$crate/Cargo.toml"
    run cargo clippy --locked --manifest-path "$crate/Cargo.toml" --all-targets -- -D warnings
    run cargo fmt --manifest-path "$crate/Cargo.toml" --all -- --check
    RUSTDOCFLAGS="-D warnings" run cargo doc --locked --manifest-path "$crate/Cargo.toml" --no-deps
  done
  # The fuzz crate is outside --all-targets of its parent (REAS-DOC-006: no zero-gated path).
  run cargo clippy --locked --manifest-path examples/trust-boundary/fuzz/Cargo.toml --all-targets -- -D warnings
  run cargo fmt --manifest-path examples/trust-boundary/fuzz/Cargo.toml --all -- --check
}

nightly() {
  run cargo "+$NIGHTLY" test --locked --manifest-path examples/typestate/Cargo.toml --doc
  run cargo "+$NIGHTLY" test --locked --manifest-path examples/trust-boundary/Cargo.toml --doc
  # REAS-TEST-003 pull-request budget: 30 seconds from the seed corpus.
  (cd examples/trust-boundary && run cargo "+$NIGHTLY" fuzz build receive)
  (cd examples/trust-boundary && run cargo "+$NIGHTLY" fuzz run receive -- -max_total_time=30)
}

audit() {
  if ! cargo audit --version >/dev/null 2>&1; then
    echo "audit: cargo-audit is not installed (cargo install cargo-audit --locked)" >&2
    exit 1
  fi
  # A yanked or unmaintained dependency fails the scan too; a warning nobody reads is no check.
  for lockfile in "${LOCKFILES[@]}"; do
    run cargo audit --file "$lockfile" --deny warnings
  done
  # REAS-DOC-006 planted violation: the scan must fail on a lockfile with a published advisory.
  printf '\n$ ! cargo audit --file %s --deny warnings\n' "$PLANTED_LOCKFILE"
  if cargo audit --file "$PLANTED_LOCKFILE" --deny warnings >/dev/null 2>&1; then
    echo "audit: the planted lockfile passed; the scan is not detecting advisories" >&2
    exit 1
  fi
}

case "${1:-all}" in
  docs) docs ;;
  rust) rust ;;
  nightly) nightly ;;
  audit) audit ;;
  all) docs; rust; audit ;;
  *) echo "usage: scripts/check.sh {docs|rust|nightly|audit|all}" >&2; exit 2 ;;
esac
printf '\nPASS: %s\n' "${1:-all}"
