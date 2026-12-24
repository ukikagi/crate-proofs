# Recording selected Aeneas proofs

This optional cargo-proofs 0.5.0 workflow is for managed targets with a
separate `publication/` package. It comes from the
[MasWag backport](https://github.com/MasWag/crate-proofs/tree/8031b88071c5acdff2bf19bd58501012030a6292/verification).
Use the target's own checker when present. The shared checker expects a
single-target default profile, an explicitly named library and a flat Lean package.

Use a clean checkout of the pushed commit. Set `CRATE_PROOFS` to its absolute
path. Build the recorder in a separate shell, starting at the root of a
disposable [proofs-rs checkout](https://github.com/keiichiw/proofs-rs/tree/9272bb9c36c57f9f0dea6ccb95c435092a84bbcb)
at commit `9272bb9c36c57f9f0dea6ccb95c435092a84bbcb`.

```sh
git apply "$CRATE_PROOFS/verification/aeneas-recorder-0.5.0.patch"
cargo +1.91.1 build --locked --manifest-path cli/Cargo.toml
export PATH="$PWD/cli/target/debug:$PATH"
```

The Cloud build uses Rust 1.91.1. The upstream recording used Rust 1.94.1.
Check each crate’s pinned toolchain before recording.

The patch selects the exact package version for Cargo dependency trees.
It lets the recorder discover generic methods in expanded Rust
and pass the requested Cargo feature selection to expansion. For a
single-member Aeneas workspace it passes local feature names directly to
`cargo metadata`. For example, `phf_shared` uses `--features ptrhash`.
Confirm that the recorded features include `default`, `std` and `ptrhash`.
Cargo treats `phf_shared/ptrhash` as a dependency feature in that workspace.

On Unix, `AENEAS_PUBLICATION_PACKAGE_CACHE` can point to a trusted Lake packages
directory containing the locked dependencies, including their build products.
The recorder checks the Git URLs, revisions and tracked files before linking
dependencies into a clean build. These checks do not authenticate ignored
build products. Leave the variable unset to build without this cache.

From the version directory, check the source tree and theorem mapping first.
Use the feature flags specified by the package when recording.

```sh
if test -f publication/check.py; then
    python3.12 publication/check.py
else
    python3.12 ../../verification/check-aeneas-publication.py .
fi
cd publication/proofs
cargo +1.91.1 proofs run --manifest-path ../Cargo.toml -- lake build
```

For packages with disabled default features, add `--no-default-features`
before `--`. For an explicitly enabled feature use `--features NAME`
for both recording and publication. Check the resulting SARIF against the report configuration.
Only mapped release theorems contribute claims. Building supplementary
Lean modules does not establish equivalence to the original Rust.
