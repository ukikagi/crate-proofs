# From a Rust crate to a proofs.rs report

Use this checklist for a new Aeneas + Lean target. For a revision, start with
the existing report ID and source commit, then repeat the checks affected by
your changes. The [worked example](../utf8-width/0.1.9/README.md) shows one
standalone crate. Its tool versions, theorem names and report ID belong to that
release.

## 1. Pick a claim before setting up the tools

Check proofs.rs for existing coverage. Choose an exact crates.io release and
read its source, docs and license. Check the archive checksum against registry
metadata. A repository's default branch may contain later fixes.

Start with one public function. Fill in the [crate plan](templates/crate-plan.md)
using the [playbook](playbook.md). Answer these questions in plain language.

- Which target, features and inputs does the claim cover?
- What must the function return? Include boundary values and failure behavior.
- Which independent standard or mathematical definition determines the answer?
- Which caller obligations, unsafe operations and external models matter?

Try a few boundary cases in Rust first. If docs and behavior disagree, save a
minimal reproducer as a [potential finding](findings.md). Keep it separate
from the properties actually proved.

## 2. Establish the source and proof workspace

Follow the [managed new-crate procedure](templates/aeneas-managed/README.md)
from the repository root for source capture, pins and setup. Keep a separate
Cargo workspace and lockfile per version. Record the archive digest, any local
manifest changes and how to compare the compiled source to the release.

Use the target's own activation and [cache instructions](aeneas-management.md).
Check the Rust nightly, Charon, Aeneas, Lean and Lake revisions before reusing
a cache. Record the cargo-proofs version and any patches separately.

## 3. Prove one API end to end

1. Select its body for Charon extraction. Generate Lean with Aeneas into a
   fresh directory. Inspect the definition, calls and opaque dependencies.
   Keep edits in the extraction configuration or handwritten modules.
2. Define the specification independently of implementation constants.
   State a named theorem about the generated function. For a total predicate,
   cover both true and false inputs and require a successful return in each.
3. Run the target's native tests, regenerate and compare the model, build the
   proof and audit the named theorem's transitive axioms. Investigate any
   unexpected axioms or `sorryAx`. A successful Lake build alone checks only
   the supplied model. See the [Lean checklist](../.agents/skills/aeneas-lean-verification/SKILL.md).
4. Add the API mapping below, then repeat for further claims. Have a reviewer
   compare each theorem with its intended contract and the actual Rust source.
   For a configured managed target run `bash scripts/verify.sh` from the
   version directory. Use `--offline` when its caches are ready.

## 4. Prepare the public report

In the package's `proofs.toml`, write `[report]` for a reader who knows Rust.
Give the result first, then explain the trusted assumptions and limitations.
For each `[[tool.proofs]]` check the public API path, Lean module, fully
qualified theorem and precondition against the theorem statement. Inspect a
[concrete mapping](../utf8-width/0.1.9/proofs.toml) and the
[writing guide](../.agents/skills/proofs-report-writing/SKILL.md).

Review the Git diff. Include the source, manifests, lockfiles, proof inputs
and instructions needed by a fresh checkout. Keep caches and raw logs in
[local evidence storage](publication.md). Commit the intended inputs and
check `git status --short` and `git rev-parse HEAD`.

## 5. Record and preview locally

For a managed profile with a separate `publication/` package, first compare
the release inputs and theorem mappings from the crate version directory.
Standalone packages such as utf8-width skip this input check.
Use the package's own checker when available. The [shared checker](check-aeneas-publication.py)
from [MasWag/crate-proofs](https://github.com/MasWag/crate-proofs/tree/8031b88071c5acdff2bf19bd58501012030a6292/verification)
assumes a single-target default profile, an explicitly named Rust library
and a flat Lean package.

```sh
if test -f publication/check.py; then
    python3 publication/check.py
else
    python3 ../../verification/check-aeneas-publication.py .
fi
```

After a successful check, enter `publication/`. Confirm that the official
`cargo proofs` CLI supports the required features and discovers the intended
APIs. Compare the recorded SARIF with the package's feature selection and
theorem mappings. The input check alone cannot establish CLI compatibility.

The commands below follow cargo-proofs 0.4.1. Check the installed CLI's
`--help` for version differences. Start in the package directory containing
Cargo.toml and proofs.toml. This example assumes a Lake project under proofs/.

```sh
(cd proofs && cargo proofs run --manifest-path ../Cargo.toml -- lake build)
cargo proofs preview --no-browser
```

For other layouts, run from the actual Lake directory and adjust the relative
manifest path. If the managed profile uses a dedicated recorder, follow its
instructions and check which package and command it recorded.

The recorder builds a separate checkout. If only the recorded build fails,
check for missing tracked inputs and ignored Lake dependencies. Restore pinned
packages there or allow dependency downloads. Cargo offline mode does not
control Lake. Re-record after changing the proof inputs.

Preview requires Node.js 24+. Open the printed URL, check the claim count,
API links, preconditions and rendered explanation, then stop with Ctrl-C.
Compare the recorded run and commit with the intended inputs. Inspect embedded
logs for secrets or private paths before sharing. Use `--run <id>` to select
a specific recording when several exist.

## 6. Publish or revise

Push, login and publication each require authorization. Make the recorded SHA
accessible on GitHub. Authenticate with `cargo proofs login` if needed.
Check the account, server and saved publication target. The CLI remembers
the target locally, so a bare publish can update a previous report.

| Intent | Review without uploading | Upload after review |
| --- | --- | --- |
| New report with no saved target | `cargo proofs publish --dry-run` | `cargo proofs publish` |
| Revise a known report, including from a new machine | `cargo proofs publish --report <id> --dry-run` | `cargo proofs publish --report <id>` |

Replace `<id>` with the existing report number. Check the dry run for claim
removals or conflicting web edits and reconcile them before uploading.
See the official [publish](https://proofs.rs/book/publish-a-report) and
[update](https://proofs.rs/book/update-a-report) guides.

## 7. Leave a reproducible record

Open the public page and verify its revision, claims and source links.
Save the report URL, revision, recorded SHA, run ID and verification commands
with the target's results. Link the report in the PR. Keep the recorded commit
reachable, for example with a merge commit if publishing before merge.
Merging alone does not update proofs.rs.
