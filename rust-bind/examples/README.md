[//]: # (SPDX-License-Identifier: CC-BY-4.0)

# Examples

Small programs that show how an application uses the `mldsa-native` crate.

| Example | Features |
| --- | --- |
| [`single_level`](single_level) | ML-DSA-87 alone |
| [`multi_level`](multi_level) | All three parameter sets, as with the default features |
| [`sign_only`](sign_only) | Signing alone, for a signer |
| [`verify_only`](verify_only) | Verification alone, for a verifier |
| [`signature_trait`](signature_trait) | ML-DSA-65 behind the traits of the [`signature`](https://crates.io/crates/signature) crate, an API that returns its results |

Run one from `rust-bind/`:

```sh
cargo run -p example-multi-level
```

`signature_trait` is its own workspace, so that the `signature` crate and its
dependencies stay out of `Cargo.lock` of the bindings, and needs its
manifest instead:

```sh
cargo run --manifest-path examples/signature_trait/Cargo.toml
```

`scripts/tests examples -l <name>` runs any of them by directory name.

The examples that need random bytes take them from the operating system
through the `getrandom` crate. `sign_only` and `verify_only` cannot generate
keys, so they import a secret key, or a public key and a signature, from the
test vectors of the mldsa-native C tests. A real program receives these from
its peer or reads them from storage.
