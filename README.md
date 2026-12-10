# REAS — Rust Engineering & Architecture Standard

REAS is an opinionated engineering standard for Rust code. It favors explicit domain types, state machines, and **human-navigable ports and adapters**. It also defines rules for technical documentation.

**Current version:** 1.9.2-draft. This is a draft, not a Rust framework, a runtime dependency, or an officially certified standard.

## What REAS is for

REAS is an engineering instrument gauge, not an investigation framework.

It sets a consistently high baseline for Rust engineering, runs routine correctness checks as bounded, automated steps, and makes meaningful departures from the baseline visible to the human who maintains the software. It keeps the diagnostic evidence behind each finding, so that when a person has to troubleshoot, they start with the affected component, the expected and observed behavior, and the error chain, not from scratch.

AI-assisted development makes sound engineering practices cheap enough to apply from the first commit. It also produces more code, tests, and findings than a person can read. REAS exists to keep the engineering rigor high while keeping the information a human must absorb small: a routine pass needs its outcome and its evidence reference; a finding needs what changed, why it matters, how sure the evidence is, and whether it needs intervention. The decision to investigate further stays with the maintainer.

High rigor underneath. Low information burden above. [Foundations](standard/foundations.md) states the principles in full.

## Read the standard

Start with [Foundations](standard/foundations.md), then the [REAS knowledge index](standard/index.md). Open only the rules that apply to your project.

For AI coding agents, use [CLAUDE.md](CLAUDE.md) or [AGENTS.md](AGENTS.md).

- [Foundations](standard/foundations.md)
- [Core Rust](standard/core-rust.md)
- [Ports and adapters](standard/ports-and-adapters.md)
- [State machines](standard/state-machines.md)
- [Persistence and transactions](standard/persistence.md)
- [Validation and evidence](standard/validation.md)
- [Security at seams](standard/security.md)
- [Native code](standard/native-code.md)
- [Documentation](standard/documentation.md)
- [Technical terminology](standard/terminology.md)
- [Self-audit and limitations](standard/self-audit.md)
- [STE review procedure](standard/ste-review.md)

## Key decisions

Choose abstractions for clarity first, then check their runtime cost. Do not make compilation speed the goal. Compile locally if the hosted build cannot run Cargo.

Use ports and adapters for public or human-maintained applications.
Keep the concrete adapter easy to locate.
For private projects, use [REAS-ARCH-003](standard/ports-and-adapters.md#reas-arch-003) to select the architecture and record exceptions.

Use ASD-STE100, Issue 9, as the **target** writing standard. Keep project knowledge in an [OKF v0.2](https://github.com/GoogleCloudPlatform/open-knowledge-format/blob/main/SPEC.md) bundle. **The language review does not establish full STE compliance.**
See the [review scope and open findings](standard/ste-review.md).

## Check the repository

`scripts/check.sh` is the one list of this repository's checks; CI runs the same script.
Install the documentation dependency, then run it:

```bash
python -m pip install -r requirements-docs.txt
scripts/check.sh all        # documentation checker, its tests, the stable Cargo checks, and the advisory scan
scripts/check.sh nightly    # expected-error-code doctests and the fuzz target; needs cargo-fuzz
```

The advisory scan needs `cargo install cargo-audit --locked`.
It reads the example lockfiles as data, because a project that copies this repository inherits them.

The checker validates the REAS frontmatter profile, index reachability, rule declarations, local destinations, and Markdown fragments.
See its [supported syntax and limits](standard/checker.md).
It does not establish full OKF or ASD-STE100 compliance.

The [examples](examples/README.md) are separate Cargo packages.
GitHub Actions runs Cargo checks, tests, Clippy, formatting checks, nightly diagnostic-code doctests, and a daily advisory scan of every committed lockfile.
The [self-audit](standard/self-audit.md) identifies the code revision verified by each cited run.

## Status and contribution

See the [changelog](CHANGELOG.md) and [contribution guide](CONTRIBUTING.md). REAS is independent of the Rust project, the ASD-STE100 publishers, and the OKF maintainers.

## License

Original documentation uses [CC BY 4.0](LICENSE-DOCS). Example code uses [MIT](LICENSE-CODE). External standards retain their own terms.
