# utf8-width 0.1.9 · From Rust to proofs.rs

[Report #103](https://proofs.rs/report/103) · [Published source and proofs](https://github.com/ukikagi/crate-proofs/tree/d675e1c96c8b33351c490c59e63d5a93c151c4f7/utf8-width/0.1.9) · [PR #1](https://github.com/ukikagi/crate-proofs/pull/1)

This crate answers a one-byte question. For example, `0xF0` can start a four-byte
UTF-8 sequence, so `get_width(0xF0)` returns 4 even if the next byte is ASCII.
The functions never inspect that next byte.

## Read one claim

1. Find `is_width_2` in [src/lib.rs](src/lib.rs), then its extracted definition in
   [Utf8Width.lean](proofs/Utf8Width.lean). Charon reads Rust and emits LLBC.
   Aeneas translates LLBC to Lean. Regenerate this file when the source changes.
2. Read [WidthSpec.lean](proofs/WidthSpec.lean). The local namespace `RFC3629`
   defines ranges directly from [§4](https://www.rfc-editor.org/rfc/rfc3629#section-4).
   `lead2 b.val` means the natural number represented by byte `b` lies in
   `0xC2..=0xDF`. The theorem covers both outcomes.

   ```lean
   (lead2 b.val ∧ is_width_2 b = .ok true) ∨
   (¬ lead2 b.val ∧ is_width_2 b = .ok false)
   ```

   Both branches require success. The proof unfolds the implementation and
   specification, splits on the comparison, simplifies and uses `scalar_tac`
   to discharge the integer bounds.
3. Follow `utf8_width.is_width_2_spec` in [proofs.toml](proofs.toml).
   Each `[[tool.proofs]]` maps one Rust API to a module, theorem and precondition.
   The top-level `[report]` explains the claims, assumptions and limits to readers.

The five predicates and `get_width` cover every byte. Invalid starters
(`80–C1` and `F5–FF` in hex) satisfy `is_width_0` and give width zero.
The seventh theorem covers unsafe `get_width_assume_valid` only for
`00–7F` or `C2–F4`. Never call it on the invalid cases in a differential test.

## Check the saved model

Start in this directory with Bash, Cargo (tested with Rust 1.91.1), elan and
Lean 4.35.0. Lake may fetch dependencies on first use. Keep the pinned
[lake-manifest.json](proofs/lake-manifest.json). This standalone workspace
uses the following commands directly. It has no managed verify.sh.

```bash
cargo test --locked
(
  cd proofs
  lake build
  {
    echo 'import WidthSpec'
    for api in is_width_{0..4} get_width get_width_assume_valid; do
      echo "#print axioms utf8_width.${api}_spec"
    done
  } | lake env lean --stdin
)
```

Cargo runs native tests. Lake checks the proofs against the saved model.
Inspect all seven transitive axiom lists for `sorryAx` or unexpected assumptions.
Neither step establishes that the model matches the Rust source.

## Re-extract and compare

The [crates.io archive](https://static.crates.io/crates/utf8-width/utf8-width-0.1.9.crate)
had SHA-256 `159a7cadce548703edd50d24069bc294c5415ecab0a480e0cd1ca06d112dc94a`.
Its src/lib.rs matched byte for byte. The local manifest supports an independent
Cargo workspace. Keep the upstream [license](LICENSE).

For Linux x86_64 with default features, put Charon
`08d7c9d50144bd84848212c24701253585e90d1f` and Aeneas
`be86ab0f1989d04944292b345b24c435be3ad10a` on PATH with rustup nightly-2026-09-17.
Run from the same directory. Compare before replacing any generated file.

```bash
(
  set -e
  out=$(mktemp -d)
  args=()
  for api in is_width_{0..4} get_width get_width_assume_valid; do
    args+=(--start-from "crate::$api")
  done
  RUSTUP_TOOLCHAIN=nightly-2026-09-17 charon cargo --preset=aeneas "${args[@]}" \
    --dest-file "$out/utf8_width.llbc" -- --lib --locked
  aeneas -backend lean -dest "$out" "$out/utf8_width.llbc"
  diff -u proofs/Utf8Width.lean "$out/Utf8Width.lean"
)
```

Expect an empty diff and only `propext`, `Classical.choice` and `Quot.sound`
for each theorem. Review even source-path changes before accepting a new model.
These checks still trust the translation, Aeneas models and Lean kernel.

## Record and preview

Report #103 used cargo-proofs 0.4.1. Commit the intended inputs and check
`git status --short` before recording. The recorder builds a separate checkout.
Ignored Lake packages are absent there, so allow dependency downloads or
provide the exact pinned dependencies in that checkout. The original run
reused a pre-populated cache. Cargo offline mode alone does not control Lake.

```sh
(cd proofs && cargo proofs run --manifest-path ../Cargo.toml -- lake build)
cargo proofs preview --no-browser
```

Preview needs Node.js 24+. Open the printed URL and check the seven API links,
the unsafe precondition and the limits. Stop the preview with Ctrl-C.
The recorded build checks the committed Lean files. Repeat extraction separately
whenever the Rust inputs or translation tools change.

## Publish or update

Only proceed with authorization. Make the recorded commit accessible on GitHub
and authenticate with `cargo proofs login` if needed. Review the selected run,
commit, embedded logs and claim changes before uploading. Use `--run <id>`
to disambiguate multiple recordings.

| Intent | Check without uploading | Upload after review |
| --- | --- | --- |
| First report for a new target with no saved publication | `cargo proofs publish --dry-run` | `cargo proofs publish` |
| New revision of this report, including from another machine | `cargo proofs publish --report 103 --dry-run` | `cargo proofs publish --report 103` |

The CLI remembers the publication target locally. Check the report ID before
updating and reconcile conflicting web edits. After upload, check the public
revision, claim count and source links. PR #1 used a merge commit to keep
the recorded SHA reachable from main. Merging does not publish a revision.

See the official guides for [publication](https://proofs.rs/book/publish-a-report)
and [updates](https://proofs.rs/book/update-a-report). For another crate,
start with the [managed workflow](../../verification/templates/aeneas-managed/README.md)
and choose its own contracts, pins and report target.
