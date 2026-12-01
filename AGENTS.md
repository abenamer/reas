# REAS agent instructions

Start at [Foundations](standard/foundations.md), then [the standard index](standard/index.md).
Load the rules that apply to the task; each rule's Scope says where it applies.
Keep domain behavior, states, ports, and adapters easy to locate.
For private projects, use the architecture questions in [REAS-ARCH-003](standard/ports-and-adapters.md#reas-arch-003).
Record the project service life, not the duration of one execution.

Execute in bounded steps.
Before code, lock the two to four rule files that apply and do not open another during implementation unless a compiler error names a construct they do not cover.
Decide once, before code, between a flat layout and trait-based ports and adapters, between a runtime enum and a typestate, and between generic adapter parameters and trait objects; do not switch mid-task.
Phase 1: implement the types, transitions, and adapters with at most one or two happy-path or seam tests per component, and stop when the public types and seams compile and pass; no error-chain, negative-path, diagnostic-payload, or doctest work yet.
Phase 2: add the failure-mode, invariant, and diagnostic tests the locked rules name, testing invariants and typed variants rather than snapshots of strings or layouts.
Run `cargo check` and the changed crate's tests during Phase 1; run `scripts/check.sh all` once as the final gate.
When a fix needs changes in more than two files, or a third attempt, stop and report five lines: component, expected versus observed, the type or seam conflict, confidence, options with a recommendation.

Report as an instrument gauge, as [REAS-FOUND-005](standard/foundations.md#reas-found-005) specifies: a routine pass needs its outcome and evidence reference; a finding needs what failed, why it matters, how sure the evidence is, whether it needs intervention, and what remains uncertain. A possible need for deeper work is a recommendation, not work you start. Never conceal a finding.
Propose a component's failure path under [REAS-FOUND-004](standard/foundations.md#reas-found-004); do not record or lower its consequence.
Report each check as passed, failed, errored, timed out, skipped, or not run, with its evidence.
Use the [self-audit](standard/self-audit.md) to distinguish current evidence from historical results.
Do not claim full STE compliance from a plain-language edit.

Do not weaken, skip, or delete a failing test before you classify it under [REAS-TEST-005](standard/validation.md#reas-test-005).
Do not decide product scope, security exposure, or the architecture of a private project.
Do not change the architecture decision or a public type's shape mid-task to satisfy a test; stop and report instead.
