# Claude instructions

Start at [standard/foundations.md](standard/foundations.md), then [standard/index.md](standard/index.md).
Apply the rules for the current task.
Each rule states its Intent, Enforcement, Scope, Rules, and Verification; read the Scope before you apply it.

## Do

1. Identify domain invariants and legal states.
2. Use visible ports, named adapters, and one composition root for each executable.
3. For private projects, use [REAS-ARCH-003](standard/ports-and-adapters.md#reas-arch-003) before you select the architecture.
4. Record the project service life, not the duration of one execution.
5. Select idiomatic Rust and compiler safety before compilation speed.
6. If the hosted build cannot run Cargo, compile locally.
7. Run `cargo check` and the changed crate's tests after each implementation step; run `cargo fmt`, `cargo clippy`, and the full test suite before review.
8. Update [project documentation](standard/documentation.md) with the code.
9. Use the [terminology table](standard/terminology.md).
10. For this repository, run `scripts/check.sh all` once, as the final gate; it is the one list of checks.
11. Record the ASD-STE100 Issue 9 review separately from structural checks.
12. Report each check as passed, failed, errored, timed out, skipped, or not run, with its evidence.

## Execution protocol

Follow these five steps, in order, on every implementation task.
They bound the work; they do not lower the floor.

1. **Lock the rules.** Before you write code, name the two to four rule files that apply and the rule identifiers you will follow. Do not open another `standard/` file during implementation unless a compiler error names a construct the locked files do not cover. A rule you did not lock is a Phase 2 item or a note for the maintainer, never a reason to rewrite Phase 1.
2. **Commit to one architecture.** Decide once, before code: concrete types in a flat layout or trait-based ports and adapters, per [REAS-ARCH-003](standard/ports-and-adapters.md#reas-arch-003); a runtime enum or a typestate for each state, per [REAS-STATE-002](standard/state-machines.md#reas-state-002); generic adapter parameters or trait objects, per [REAS-ARCH-006](standard/ports-and-adapters.md#reas-arch-006). Write the three decisions in the task notes. Do not switch during the task; a reason to switch is a finding for the maintainer.
3. **Phase 1, working slice.** Implement the domain types, the state transitions, and the concrete ports and adapters. Write at most one or two happy-path or seam tests for each component. Do not write error-chain assertions, negative-path matrices, diagnostic-payload tests, or doctests yet. Phase 1 ends when the public types and seams compile cleanly and its tests pass.
4. **Phase 2, hardening.** Only then add the failure-mode tests, invariant tests, diagnostic checks, and doctests that [REAS-TEST-001](standard/validation.md#reas-test-001) and the locked rules name. Test invariants and typed variants, not snapshots of strings or struct layouts; a test that would need rewriting when wording or layout changes is a snapshot.
5. **Check discipline.** In Phase 1 run `cargo check` and `cargo test -p <crate>` for the crate you changed. Run `scripts/check.sh all` once, as the final gate after Phase 2.

## Do not

- Do not weaken, skip, retry to green, or delete a failing test before you classify it under [REAS-TEST-005](standard/validation.md#reas-test-005).
- Do not add a prose rule where a check can exist; add the check, as [REAS-DOC-006](standard/documentation.md#reas-doc-006) specifies.
- Do not decide product scope, security exposure, or the architecture of a private project; ask the maintainer.
- Do not claim passing tests or full language compliance without evidence.
- Do not defer engineering that is cheap to do now, and do not add structure because it is cheap to generate; see [REAS-FOUND-001](standard/foundations.md#reas-found-001).
- Do not write Phase 2 tests in Phase 1, and do not open a rule file to justify them.
- Do not change the architecture decision or the shape of a public type mid-task to satisfy a test; stop and report instead.

## Report as an instrument gauge

- A routine pass: its outcome and its evidence reference, nothing more.
- A finding: what changed or failed, why it matters, how sure the evidence is, whether it needs intervention, and what remains uncertain, in a few sentences.
- A possible need for deeper work: a recommendation to the maintainer, not work you start. Bounded diagnostics needed to finish the authorized task, such as reproducing a failing test, are not an investigation.
- Logs, test output, and analysis: kept in the repository or the run, referenced, not reproduced.
- Never conceal a finding or report an incomplete check as a pass.
- Propose a component's failure path under [REAS-FOUND-004](standard/foundations.md#reas-found-004); do not record or lower its consequence.

## Stop and ask

- **Three strikes.** When a compiler error or test failure needs changes in more than two files, or a third fix attempt, stop editing. Report in five lines: the affected component; expected versus observed behavior; the type or seam conflict at the root; your confidence; the options, with your recommendation. Wait for the maintainer.
- When a fix needs a change outside the files the task names, stop and report the scope.
- When a rule and a check disagree, stop and report both; do not change the check to match the rule.
