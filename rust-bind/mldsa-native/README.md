[//]: # (SPDX-License-Identifier: CC-BY-4.0)

# mldsa-native

[![License: Apache](https://img.shields.io/badge/license-Apache--2.0-green.svg)](https://www.apache.org/licenses/LICENSE-2.0)
[![License: ISC](https://img.shields.io/badge/License-ISC-blue.svg)](https://opensource.org/licenses/ISC)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

This crate provides safe Rust bindings to [mldsa-native](https://github.com/pq-code-package/mldsa-native), a C90 implementation of
ML-DSA ([FIPS 204](https://csrc.nist.gov/pubs/fips/204/final)). It is `no_std` and does not allocate.

The crate builds mldsa-native's portable C backend from source. The native backends are not supported yet.

mldsa-native is supported by the [Post-Quantum Cryptography Alliance](https://pqca.org/) as part of the [Linux Foundation](https://linuxfoundation.org/).

**WARNING:** The API of this crate is not yet stable: breaking changes may be made in new minor versions, such as 0.1 to 0.2.
This concerns the Rust bindings only. The underlying C library, mldsa-native, is production-ready.

## Quickstart

You need Rust 1.85 or later and a C compiler. Add the following to your `Cargo.toml`:

```toml
[dependencies]
mldsa-native = "0.1"
getrandom = "0.4" # Random bytes from the operating system
zeroize = "1"     # Clears the random bytes after use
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

See [examples](https://github.com/pq-code-package/mldsa-native/tree/main/rust-bind/examples) for more.

## Usage

Each parameter set has its own module with the same types and functions:

| Module | Security category | Public key | Secret key | Signature |
| --- | --- | --- | --- | --- |
| `mldsa44` | 2 | 1312 bytes | 2560 bytes | 2420 bytes |
| `mldsa65` | 3 | 1952 bytes | 4032 bytes | 3309 bytes |
| `mldsa87` | 5 | 2592 bytes | 4896 bytes | 4627 bytes |

Functions write their results into values provided by the caller, which you create with `uninit()`.
On error, key generation, signing and `public_key_from_secret_key` zeroize all their outputs.

### Where do I get the random bytes from?

The API is deterministic: you pass the random bytes to `keypair_derand` and `sign_derand`.
They must be fresh for every call, kept secret, and come from a cryptographically secure source, such as the
operating system or a hardware random number generator.

### Can I sign without random bytes?

Yes. Pass zeros as `rnd` to `sign_derand` for the deterministic variant of ML-DSA. FIPS 204 advises against it where
side-channel or fault attacks are a concern. Key generation always needs random bytes.

### What is the context string?

A value of up to 255 bytes, which may be empty, that separates different uses of the same key. Verification succeeds only with
the context string that was used for signing.

### How do I send or store keys?

Use `export` and `import`, which write and read the FIPS 204 encoding:

```rust
use mldsa_native::{mldsa65, Error};

fn public_key_to_bytes(key: &mldsa65::PublicKey) -> Result<[u8; mldsa65::PUBLIC_KEY_BYTES], Error> {
    let mut bytes = [0; mldsa65::PUBLIC_KEY_BYTES];
    key.export(&mut bytes)?;
    Ok(bytes)
}

fn public_key_from_bytes(bytes: &[u8]) -> Result<mldsa65::PublicKey, Error> {
    let mut key = mldsa65::PublicKey::uninit();
    key.import(bytes)?; // checks the length only
    Ok(key)
}
```

Secret keys work the same way, but `import` checks only their length, and signing does _not_ check them. If a secret key may be
corrupted or comes from someone else, check it with `public_key_from_secret_key`, which also computes its public key.
Exported secret keys are not cleared for you; consider wrapping them in `Zeroizing`.

For signatures, use `as_bytes`, and `from_bytes` (from an array) or `try_from` (from a slice).

### Can I sign large messages in pieces?

Yes, if you hash the message yourself: compute the message representative mu as described in the documentation of `sign_mu_derand`,
and pass it to `sign_mu_derand` or `verify_mu`. The signatures are the same as those of `sign_derand` and `verify`.
You need a SHAKE256 implementation, which this crate does not provide.

### Does the crate support HashML-DSA?

Not yet.

### Can I build only the parts I need?

Yes. By default, all parameter sets and operations are built. To select them, disable the default features and
enable at least one parameter set and one operation. For example, for ML-DSA-65 verification only:

```toml
[dependencies]
mldsa-native = { version = "0.1", default-features = false, features = ["mldsa65", "verify"] }
```

| Feature | Provides |
| --- | --- |
| `mldsa44`, `mldsa65`, `mldsa87` | The module of the parameter set |
| `keygen` | `keypair_derand`, `public_key_from_secret_key` |
| `sign` | `sign_derand`, `sign_mu_derand` |
| `verify` | `verify`, `verify_mu` |

### Can I use functions that return their results?

Not directly, as returning secrets can leave copies of them on the stack. If you prefer such an API, see
[examples/signature_trait](https://github.com/pq-code-package/mldsa-native/tree/main/rust-bind/examples/signature_trait)
for how to build one on top of this crate, using the traits of the `signature` crate.

### Does the crate run a pairwise consistency test (PCT)?

No. If you need the PCT of FIPS 140-3 after key generation, you need to run it yourself.

### Can I reduce RAM usage for embedded systems?

Yes. By default, the C code keeps large buffers on the stack for speed. To use much less stack, at the cost of speed, set
`--cfg mldsa_native_reduce_ram`, for example in `.cargo/config.toml`:

```toml
[build]
rustflags = ["--cfg", "mldsa_native_reduce_ram"]
```

See the `MLD_TOTAL_ALLOC_*` constants in [mldsa_native.h](https://github.com/pq-code-package/mldsa-native/blob/main/mldsa/mldsa_native.h)
for the size of these buffers per parameter set and operation.

The Rust wrapper currently also uses additional stack space for temporary copies of immutable inputs.
For ML-DSA-87, `verify` copies the 4,627-byte signature, the 2,592-byte public key and up to 255 bytes of context,
for a maximum of 7,474 bytes copied per call. `sign_derand` copies the 4,896-byte secret key, the 32 random bytes and
up to 257 bytes of encoded context, for a maximum of 5,185 bytes; these copies are zeroized after use.

### Can I configure the C build?

Yes. Set `CC` and `CFLAGS` to select the C compiler and its flags. In addition, there are three `--cfg` options, which
most applications do not need:

| Option | Effect |
| --- | --- |
| `--cfg mldsa_native_no_asm` | Build the C code without inline assembly |
| `--cfg mldsa_native_reduce_ram` | Use less stack; slower |
| `--cfg mldsa_native_serial_fips202` | Run one Keccak computation at a time instead of four; may be slower |

Set them through `RUSTFLAGS` or `.cargo/config.toml`, for example:

```bash
RUSTFLAGS="--cfg mldsa_native_no_asm" cargo build --release
```

See [mldsa-native-sys](https://github.com/pq-code-package/mldsa-native/blob/main/rust-bind/mldsa-native-sys/README.md) for more information, including cross-compilation.

## Formal Verification

mldsa-native's C code, which this crate builds, is proved memory-safe and type-safe using CBMC. The Rust code in this
crate is not yet covered by proofs. mldsa-native's AArch64 and x86_64 assembly is proved functionally correct, memory-safe,
and of secret-independent timing, with the rejection samplers as special cases, using HOL-Light; this crate does not yet use the
assembly, so it does not yet benefit from those proofs.
See [mldsa-native](https://github.com/pq-code-package/mldsa-native#formal-verification) for details.

## Security

mldsa-native's C code is hardened against timing side channels, and tested for secret-dependent branches, memory accesses and
variable-latency instructions using `valgrind`. Those tests run on mldsa-native's own builds, not on the builds of this crate.
See [mldsa-native](https://github.com/pq-code-package/mldsa-native#security) for details, including the assumptions on the target and the attacks that are out of scope.

**Zeroization.** Secret keys are zeroized when dropped, but this does not eliminate leakage of secret data on
the stack. In particular, the compiler may leave copies behind when you move them; pass references where you can.

## Have a Question?

If you think you have found a security bug, please report the vulnerability through
Github's [private vulnerability reporting](https://github.com/pq-code-package/mldsa-native/security). Please do **not**
create a public GitHub issue.

If you have any other question / non-security related issue / feature request, please open a
[GitHub issue](https://github.com/pq-code-package/mldsa-native/issues).
