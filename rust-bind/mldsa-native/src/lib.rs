// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

#![no_std]
#![deny(unsafe_code)]
// docs.rs builds with `--cfg docsrs` and shows the features each item needs.
#![cfg_attr(docsrs, feature(doc_cfg))]
// The README is the crate documentation for every set of features. Its
// example needs ML-DSA-65 and all operations, so `cargo test` runs it
// (rustdoc sets `doctest` while it collects the examples) only if they are
// enabled.
#![cfg_attr(
    any(
        not(doctest),
        all(
            feature = "mldsa65",
            feature = "keygen",
            feature = "sign",
            feature = "verify"
        )
    ),
    doc = include_str!("../README.md")
)]

use core::ffi::c_int;
use core::fmt;

// All calls into C are in `low_level`, the only module that uses `unsafe`.
#[allow(unsafe_code)]
mod low_level;

/// Why a function of this crate failed: a slice of the wrong length, a key or
/// signature that is not valid, or an error code of the C library.
#[derive(Clone, Copy, Debug, Eq, Hash, PartialEq)]
#[non_exhaustive]
pub enum Error {
    /// A slice passed to `import` or `try_from` has the wrong length.
    InvalidLength,
    /// The context string is longer than 255 bytes.
    InvalidContext,
    /// The signature is not valid for the message and the public key.
    InvalidSignature,
    /// The public key is uninitialized.
    InvalidPublicKey,
    /// The secret key is uninitialized or failed the checks in
    /// `public_key_from_secret_key`.
    InvalidSecretKey,
    /// Signing gave up after too many attempts. The default bound of
    /// mldsa-native makes this less likely than 2^-256.
    SigningAttemptsExhausted,
    /// A native allocation failed. mldsa-native keeps its buffers on the
    /// stack unless it is configured with a custom allocator, which this
    /// crate does not do, so this error does not occur at present.
    OutOfMemory,
    /// mldsa-native returned another error code.
    NativeFailure(i32),
}

impl fmt::Display for Error {
    fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidLength => formatter.write_str("invalid length"),
            Self::InvalidContext => formatter.write_str("context string longer than 255 bytes"),
            Self::InvalidSignature => formatter.write_str("invalid signature"),
            Self::InvalidPublicKey => formatter.write_str("invalid public key"),
            Self::InvalidSecretKey => formatter.write_str("invalid secret key"),
            Self::SigningAttemptsExhausted => formatter.write_str("too many signing attempts"),
            Self::OutOfMemory => formatter.write_str("native allocation failed"),
            Self::NativeFailure(code) => {
                write!(formatter, "mldsa-native returned unexpected error {code}")
            }
        }
    }
}

impl core::error::Error for Error {}

// `i32::from` does nothing where `c_int` is `i32`, as on most targets, and
// widens the `i16` of AVR and MSP430.
#[allow(clippy::useless_conversion)]
fn map_error(code: c_int) -> Error {
    match code {
        // The only invalid argument that this crate can pass.
        mldsa_native_sys::MLD_ERR_INVALID_ARG => Error::InvalidContext,
        mldsa_native_sys::MLD_ERR_INVALID_SIGNATURE => Error::InvalidSignature,
        mldsa_native_sys::MLD_ERR_INVALID_KEY => Error::InvalidSecretKey,
        mldsa_native_sys::MLD_ERR_SIGN_ATTEMPTS_EXHAUSTED => Error::SigningAttemptsExhausted,
        mldsa_native_sys::MLD_ERR_OUT_OF_MEMORY => Error::OutOfMemory,
        other => Error::NativeFailure(i32::from(other)),
    }
}

/// `Ok(())` for the mldsa-native success code, the matching error otherwise.
fn check(code: c_int) -> Result<(), Error> {
    if code == 0 {
        Ok(())
    } else {
        Err(map_error(code))
    }
}

macro_rules! define_level {
    ($module:ident, $feature:literal, $doc:literal) => {
        // The `cfg` on the module, rather than on the macro call, makes
        // docs.rs show the feature and rustc name it when it is missing.
        #[cfg(feature = $feature)]
        #[doc = $doc]
        pub mod $module {
            use core::fmt;

            use super::Error;
            use super::{check, low_level::$module as low_level};
            use zeroize::{Zeroize, ZeroizeOnDrop};

            /// Size in bytes of the FIPS 204 encoding of a public key.
            pub const PUBLIC_KEY_BYTES: usize = mldsa_native_sys::$module::PUBLIC_KEY_BYTES;
            /// Size in bytes of the FIPS 204 encoding of a secret key.
            pub const SECRET_KEY_BYTES: usize = mldsa_native_sys::$module::SECRET_KEY_BYTES;
            /// Size in bytes of a signature.
            pub const SIGNATURE_BYTES: usize = mldsa_native_sys::$module::SIGNATURE_BYTES;
            /// Number of random bytes that `keypair_derand` takes.
            pub const SEED_BYTES: usize = mldsa_native_sys::$module::SEED_BYTES;
            /// Number of random bytes that `sign_derand` and `sign_mu_derand`
            /// take.
            pub const RND_BYTES: usize = mldsa_native_sys::$module::RND_BYTES;
            /// Size in bytes of the message representative mu that
            /// `sign_mu_derand` and `verify_mu` take.
            pub const MU_BYTES: usize = mldsa_native_sys::$module::MU_BYTES;

            /// An ML-DSA public key. `import` and `export` convert it from and
            /// to its FIPS 204 encoding; how it is stored is not part of the
            /// API.
            #[derive(Clone, Eq, Hash, PartialEq)]
            pub struct PublicKey {
                bytes: [u8; PUBLIC_KEY_BYTES],
                // Every encoding of the right length is a public key, and for
                // some, such as all zeros, anyone can forge signatures. Track
                // initialization separately from the key bytes.
                filled: bool,
            }

            impl PublicKey {
                /// An uninitialized public key for `keypair_derand`,
                /// `public_key_from_secret_key` or `import` to fill. `export`,
                /// `verify` and `verify_mu` reject it with [`Error::InvalidPublicKey`].
                pub const fn uninit() -> Self {
                    Self {
                        bytes: [0xff; PUBLIC_KEY_BYTES],
                        filled: false,
                    }
                }

                /// Imports a public key from its FIPS 204 encoding. Every
                /// encoding of the right length is a public key, so there is
                /// nothing else to check.
                ///
                /// # Errors
                ///
                /// [`Error::InvalidLength`] if `bytes` is not
                /// `PUBLIC_KEY_BYTES` long. `self` is then unchanged.
                pub fn import(&mut self, bytes: &[u8]) -> Result<(), Error> {
                    if bytes.len() != PUBLIC_KEY_BYTES {
                        return Err(Error::InvalidLength);
                    }
                    self.bytes.copy_from_slice(bytes);
                    self.filled = true;
                    Ok(())
                }

                /// Exports the FIPS 204 encoding of the public key into
                /// `bytes`.
                ///
                /// # Errors
                ///
                /// [`Error::InvalidPublicKey`] if the key is uninitialized.
                /// In that case, `bytes` is unchanged.
                pub fn export(&self, bytes: &mut [u8; PUBLIC_KEY_BYTES]) -> Result<(), Error> {
                    if !self.filled {
                        return Err(Error::InvalidPublicKey);
                    }
                    *bytes = self.bytes;
                    Ok(())
                }

                /// Clears the key bytes and marks the key as uninitialized.
                #[cfg(feature = "keygen")]
                fn clear(&mut self) {
                    self.bytes.zeroize();
                    self.filled = false;
                }
            }

            impl fmt::Debug for PublicKey {
                fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
                    formatter.write_str("PublicKey(..)")
                }
            }

            /// An ML-DSA secret key, zeroized when dropped. `import` and
            /// `export` convert it from and to its FIPS 204 encoding; how it
            /// is stored is not part of the API.
            pub struct SecretKey {
                bytes: [u8; SECRET_KEY_BYTES],
                // Signing cannot detect an uninitialized key from its bytes.
                filled: bool,
            }

            impl SecretKey {
                /// An uninitialized secret key for `keypair_derand` or `import` to fill.
                /// `export`, `sign_derand`, `sign_mu_derand` and
                /// `public_key_from_secret_key` reject it with
                /// [`Error::InvalidSecretKey`].
                pub const fn uninit() -> Self {
                    Self {
                        bytes: [0xff; SECRET_KEY_BYTES],
                        filled: false,
                    }
                }

                /// Imports a secret key from its FIPS 204 encoding, without
                /// checking it. Signing does not check it either;
                /// `public_key_from_secret_key` does.
                ///
                /// The caller's `bytes` are a copy that this type's drop-time
                /// zeroization does not cover.
                ///
                /// # Errors
                ///
                /// [`Error::InvalidLength`] if `bytes` is not
                /// `SECRET_KEY_BYTES` long. `self` is then unchanged.
                pub fn import(&mut self, bytes: &[u8]) -> Result<(), Error> {
                    if bytes.len() != SECRET_KEY_BYTES {
                        return Err(Error::InvalidLength);
                    }
                    self.bytes.copy_from_slice(bytes);
                    self.filled = true;
                    Ok(())
                }

                /// Exports the FIPS 204 encoding of the secret key into
                /// `bytes`, which this type's drop-time zeroization does not
                /// cover.
                ///
                /// # Errors
                ///
                /// [`Error::InvalidSecretKey`] if the key is uninitialized.
                /// In that case, `bytes` is unchanged.
                pub fn export(&self, bytes: &mut [u8; SECRET_KEY_BYTES]) -> Result<(), Error> {
                    if !self.filled {
                        return Err(Error::InvalidSecretKey);
                    }
                    *bytes = self.bytes;
                    Ok(())
                }

                /// Zeroizes the key bytes and marks the key as uninitialized.
                fn clear(&mut self) {
                    self.bytes.zeroize();
                    self.filled.zeroize();
                }
            }

            impl Drop for SecretKey {
                fn drop(&mut self) {
                    self.clear();
                }
            }

            impl ZeroizeOnDrop for SecretKey {}

            impl fmt::Debug for SecretKey {
                fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
                    formatter.write_str("SecretKey([REDACTED])")
                }
            }

            /// An encoded ML-DSA signature.
            #[derive(Clone, Eq, Hash, PartialEq)]
            pub struct Signature([u8; SIGNATURE_BYTES]);

            impl Signature {
                /// An output buffer for `sign_derand` or `sign_mu_derand`. Its
                /// initial encoding is invalid for every message.
                pub const fn uninit() -> Self {
                    // The hint encoding is malformed.
                    Self([0xff; SIGNATURE_BYTES])
                }

                /// Imports an encoded signature, without checking it. `verify`
                /// rejects malformed signatures.
                pub const fn from_bytes(bytes: [u8; SIGNATURE_BYTES]) -> Self {
                    Self(bytes)
                }

                /// Borrows the encoded signature bytes.
                pub const fn as_bytes(&self) -> &[u8; SIGNATURE_BYTES] {
                    &self.0
                }
            }

            /// Imports an encoded signature from a slice.
            impl TryFrom<&[u8]> for Signature {
                type Error = Error;

                fn try_from(bytes: &[u8]) -> Result<Self, Error> {
                    let bytes = <[u8; SIGNATURE_BYTES]>::try_from(bytes)
                        .map_err(|_| Error::InvalidLength)?;
                    Ok(Self(bytes))
                }
            }

            impl fmt::Debug for Signature {
                fn fmt(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
                    formatter.write_str("Signature(..)")
                }
            }

            /// Generates a key pair in `public_key` and `secret_key` from
            /// `seed` (ML-DSA.KeyGen_internal of FIPS 204). On error, both keys are
            /// uninitialized.
            ///
            /// # Security
            ///
            /// Generate 32 fresh, uniformly random bytes with a cryptographically
            /// secure RNG for each call. Keep `seed` secret: it determines the
            /// secret key.
            ///
            /// Callers requiring the FIPS 140-3 pairwise consistency test
            /// must perform it separately.
            ///
            /// # Errors
            ///
            /// [`Error::OutOfMemory`] if a native allocation fails, which does
            /// not occur at present.
            #[cfg(feature = "keygen")]
            pub fn keypair_derand(
                seed: &[u8; SEED_BYTES],
                public_key: &mut PublicKey,
                secret_key: &mut SecretKey,
            ) -> Result<(), Error> {
                let result = check(low_level::keypair(
                    &mut public_key.bytes,
                    &mut secret_key.bytes,
                    seed,
                ));
                if result.is_ok() {
                    public_key.filled = true;
                    secret_key.filled = true;
                } else {
                    // C leaves each output unchanged or zeroized; zeroize both,
                    // so that no output keeps an old value.
                    public_key.clear();
                    secret_key.clear();
                }
                result
            }

            /// Checks `secret_key` and computes its public key in
            /// `public_key`. Use it on secret keys from outside, as signing
            /// does not check them. On error, `public_key` is uninitialized.
            ///
            /// The checks are that the secret vectors s1 and s2 are in range,
            /// and that t0 and the hash of the public key match the rest of
            /// the secret key.
            ///
            /// # Security
            ///
            /// The time it takes reveals whether the secret key is valid.
            ///
            /// # Errors
            ///
            /// [`Error::InvalidSecretKey`] if `secret_key` fails the checks,
            /// and [`Error::OutOfMemory`] if a native allocation fails, which
            /// does not occur at present.
            #[cfg(feature = "keygen")]
            pub fn public_key_from_secret_key(
                secret_key: &SecretKey,
                public_key: &mut PublicKey,
            ) -> Result<(), Error> {
                let result = if secret_key.filled {
                    check(low_level::pk_from_sk(
                        &mut public_key.bytes,
                        &secret_key.bytes,
                    ))
                } else {
                    Err(Error::InvalidSecretKey)
                };
                if result.is_ok() {
                    public_key.filled = true;
                } else {
                    public_key.clear();
                }
                result
            }

            /// Signs `message` with the context string `context`, writing
            /// `signature` (ML-DSA.Sign of FIPS 204). The output is zeroized
            /// on error.
            ///
            /// The context string separates the uses of a key. It may be
            /// empty, and `verify` must get the same one.
            ///
            /// # Security
            ///
            /// Generate 32 fresh, uniformly random bytes with a cryptographically
            /// secure RNG for each call, and keep `rnd` secret. An all-zero
            /// `rnd` gives the deterministic variant of ML-DSA, which FIPS 204
            /// advises against where side-channel or fault attacks are a
            /// concern.
            ///
            /// This does not check `secret_key`; see
            /// `public_key_from_secret_key`.
            ///
            /// # Errors
            ///
            /// [`Error::InvalidContext`] if `context` is longer than 255 bytes,
            /// [`Error::InvalidSecretKey`] if `secret_key` is uninitialized,
            /// [`Error::SigningAttemptsExhausted`], which is less likely than
            /// 2^-256, and [`Error::OutOfMemory`] if a native allocation fails,
            /// which does not occur at present.
            #[cfg(feature = "sign")]
            pub fn sign_derand(
                secret_key: &SecretKey,
                message: &[u8],
                context: &[u8],
                rnd: &[u8; RND_BYTES],
                signature: &mut Signature,
            ) -> Result<(), Error> {
                let result = if secret_key.filled {
                    check(low_level::sign(
                        &mut signature.0,
                        message,
                        context,
                        rnd,
                        &secret_key.bytes,
                    ))
                } else {
                    Err(Error::InvalidSecretKey)
                };
                if result.is_err() {
                    signature.0.zeroize();
                }
                result
            }

            /// Signs the message representative `mu`, writing `signature`
            /// (external mu). The output is zeroized on error.
            ///
            /// For a message M and a context string ctx, mu is
            /// SHAKE256(tr || 0 || |ctx| || ctx || M, 64), where tr is
            /// SHAKE256(pk, 64) and pk the encoded public key. With it, the
            /// message can be hashed in pieces or elsewhere. The signature is
            /// one for M and ctx, so both `verify` and `verify_mu` accept it.
            ///
            /// # Security
            ///
            /// As for `sign_derand`. The caller must compute `mu` as above,
            /// with the public key of `secret_key`.
            ///
            /// # Errors
            ///
            /// [`Error::InvalidSecretKey`] if `secret_key` is uninitialized,
            /// [`Error::SigningAttemptsExhausted`], which is less likely than
            /// 2^-256, and [`Error::OutOfMemory`] if a native allocation fails,
            /// which does not occur at present.
            #[cfg(feature = "sign")]
            pub fn sign_mu_derand(
                secret_key: &SecretKey,
                mu: &[u8; MU_BYTES],
                rnd: &[u8; RND_BYTES],
                signature: &mut Signature,
            ) -> Result<(), Error> {
                let result = if secret_key.filled {
                    check(low_level::sign_mu(
                        &mut signature.0,
                        mu,
                        rnd,
                        &secret_key.bytes,
                    ))
                } else {
                    Err(Error::InvalidSecretKey)
                };
                if result.is_err() {
                    signature.0.zeroize();
                }
                result
            }

            /// Verifies `signature` on `message` with the context string
            /// `context` (ML-DSA.Verify of FIPS 204).
            ///
            /// # Errors
            ///
            /// [`Error::InvalidSignature`] if the signature is not valid,
            /// [`Error::InvalidContext`] if `context` is longer than 255 bytes,
            /// [`Error::InvalidPublicKey`] if `public_key` is uninitialized, and
            /// [`Error::OutOfMemory`] if a native allocation fails, which does
            /// not occur at present. The signature is valid only if the result
            /// is `Ok`.
            #[cfg(feature = "verify")]
            pub fn verify(
                public_key: &PublicKey,
                message: &[u8],
                context: &[u8],
                signature: &Signature,
            ) -> Result<(), Error> {
                if !public_key.filled {
                    return Err(Error::InvalidPublicKey);
                }
                check(low_level::verify(
                    &signature.0,
                    message,
                    context,
                    &public_key.bytes,
                ))
            }

            /// Verifies `signature` on the message representative `mu`
            /// (external mu), which `sign_mu_derand` describes.
            ///
            /// # Security
            ///
            /// The caller must compute `mu` from the message, the context
            /// string and `public_key`.
            ///
            /// # Errors
            ///
            /// [`Error::InvalidSignature`] if the signature is not valid,
            /// [`Error::InvalidPublicKey`] if `public_key` is uninitialized, and
            /// [`Error::OutOfMemory`] if a native allocation fails, which does
            /// not occur at present. The signature is valid only if the result
            /// is `Ok`.
            #[cfg(feature = "verify")]
            pub fn verify_mu(
                public_key: &PublicKey,
                mu: &[u8; MU_BYTES],
                signature: &Signature,
            ) -> Result<(), Error> {
                if !public_key.filled {
                    return Err(Error::InvalidPublicKey);
                }
                check(low_level::verify_mu(&signature.0, mu, &public_key.bytes))
            }
        }
    };
}

define_level!(mldsa44, "mldsa44", "ML-DSA-44, NIST security category 2.");
define_level!(mldsa65, "mldsa65", "ML-DSA-65, NIST security category 3.");
define_level!(mldsa87, "mldsa87", "ML-DSA-87, NIST security category 5.");
