[//]: # (SPDX-License-Identifier: CC-BY-4.0)

# Rust bindings

Rust bindings for mldsa-native, as two crates:

- `mldsa-native-sys` builds mldsa-native from the C sources of the
  mldsa-native repository and declares its C API.
- [`mldsa-native`](mldsa-native/README.md) provides a safe wrapper around
  `mldsa-native-sys`.

## Example

```toml
[dependencies]
mldsa-native = "0.1"
getrandom = "0.4"
zeroize = "1"
```

```rust
use mldsa_native::mldsa65;
use zeroize::Zeroizing;

fn main() -> Result<(), mldsa_native::Error> {
    // Signer: generate a key pair.
    let mut seed = Zeroizing::new([0; mldsa65::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");

    let mut public_key = mldsa65::PublicKey::uninit();
    let mut secret_key = mldsa65::SecretKey::uninit();
    mldsa65::keypair_derand(&seed, &mut public_key, &mut secret_key)?;

    // Signer: sign a message.
    let message = b"message";
    let context = b"my application";
    let mut rnd = Zeroizing::new([0; mldsa65::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa65::Signature::uninit();
    mldsa65::sign_derand(&secret_key, message, context, &rnd, &mut signature)?;

    // Verifier: verify the signature.
    mldsa65::verify(&public_key, message, context, &signature)?;
    Ok(())
}
```

See [`examples/`](examples/README.md) for example applications, and the
[`mldsa-native` README](mldsa-native/README.md) for the full API and the
configuration.

## Features

- ML-DSA-44, ML-DSA-65 and ML-DSA-87, one module each, with typed public
  keys, secret keys and signatures.
- Hedged and deterministic signing, context strings, and external mu.
- `no_std`, no heap allocation, and no `unsafe` in the public API.
- Keys that were never filled are rejected, and secret keys from outside can
  be checked.
- Secret keys are zeroized when dropped. The operations write into values
  that the caller owns, so the crate moves no secret;
  [`examples/signature_trait`](examples/signature_trait) builds an API that
  returns values on top of them.
- Cargo features select the parameter sets and operations to build, for
  example ML-DSA-65 verification alone.

## Limitations

- Key generation and signing take their random bytes from the caller; the
  crates contain no random number generator.
- Key generation runs no pairwise consistency test (PCT).
- No HashML-DSA yet.
- Portable C only: mldsa-native's native backends (assembly for x86-64,
  AArch64 and others) are not built yet.
- The C configuration is fixed: no custom allocator, FIPS-202 or backend, and
  no signing hooks.
- The CBMC proofs do not cover buffers longer than `SIZE_MAX >> 12` bytes
  (about 1 MiB on 32-bit, 15 bytes on 16-bit targets); the binding does not
  enforce this bound. The 16-bit bound is impractical, so the proofs
  effectively do not cover 16-bit targets.
- Zeroization is best effort: the compiler may leave copies of secrets on
  the stack.

## Development

From `rust-bind/`:

```text
cargo fmt --all -- --check
nix develop ..#rust --command scripts/tests all
nix develop ..#cross-aarch64-embedded --command cargo run --release -p baremetal-mldsa --target aarch64-unknown-none-softfloat
nix develop ..#rust --command cargo clippy --locked --workspace --all-targets --all-features -- -D warnings
nix develop ..#rust --command cargo package --locked -p mldsa-native-sys -p mldsa-native
```

`scripts/tests all` runs the tests with the default features, including the
KAT check against `META.yml` and the ACVP and Wycheproof test vectors. It
needs Cargo and Python: the `rust` nix shell has both, or use rustup and
Python outside nix. Avoid rustup's Rust in the `default` nix shell on macOS,
where the test binaries abort on the first panic instead of reporting it.
`--features` and `--cfg` select another
configuration; [`scripts/`](scripts/README.md) describes them. CI runs
these commands in
[`.github/workflows/rust-bind.yml`](../.github/workflows/rust-bind.yml) of
the mldsa-native repository, with the minimum supported Rust version
(`rust-version` in `Cargo.toml`) and a recent stable Rust, pinned in the
workflow:

- `scripts/tests all` with the default features on x86-64 and AArch64
  Linux and on macOS;
- `scripts/tests func` and `kat` with the default features on Windows
  (MSVC);
- the bare-metal test below.

With the minimum supported version on x86-64 Linux, it also tests each
parameter set alone, two parameter sets, each operation alone, and each
`--cfg` option. CI also builds the documentation as docs.rs
does, with a nightly Rust pinned in the workflow.

[`test/baremetal/`](test/baremetal) checks the test vectors of the
mldsa-native C tests on the bare-metal QEMU `virt` machine, built for
`aarch64-unknown-none-softfloat` with FP and SIMD turned off, so that any FP
or SIMD instruction traps. It uses the startup code, semihosting and linker
script of the C bare-metal tests, in `test/baremetal/platform/aarch64-virt/`
of the mldsa-native repository, through the symlink
`test/baremetal/platform`, and `.cargo/config.toml` runs it in QEMU. It needs
the `aarch64-unknown-none-softfloat` target of rustup, and QEMU and the
bare-metal GCC of the `cross-aarch64-embedded` nix shell.

`scripts/autogen` of the mldsa-native repository generates
`mldsa-native/tests/data/test_vectors.rs` from the test vectors of the C
tests, `test/test_vectors/expected_test_vectors_multilevel.h` there.

## Publishing

Both crates have the version in `Cargo.toml`'s `workspace.package`. A
release bumps it, together with the exact `version` of the
`mldsa-native-sys` dependency in `mldsa-native/Cargo.toml`, and runs
`cargo update --workspace` to update `Cargo.lock`. A release that changes
the semver-compatible part of the version, such as 0.1 to 0.2, also changes
the `links` key in `mldsa-native-sys/Cargo.toml`, and with it the symbol
names; `build.rs` fails if `links` does not match the version. From a clean
checkout of the release commit:

```text
nix develop ..#rust --command cargo publish --locked -p mldsa-native-sys -p mldsa-native
```

Packaging or publishing both crates in one command needs Cargo 1.90 or
later, newer than the minimum supported Rust version 1.85; the `rust` nix
shell provides one.

This publishes `mldsa-native-sys` first, then `mldsa-native`. `cargo package`
copies the files behind the `mldsa` symlink, so the published sys crate
contains the C sources of that commit, and `.cargo_vcs_info.json` in each
crate records the commit. CI runs `cargo package` for both crates, which
builds them from the files crates.io would get.
