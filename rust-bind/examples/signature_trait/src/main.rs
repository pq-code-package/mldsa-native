// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! ML-DSA-65 behind the traits of the [`signature`] crate, built on the safe
//! API of `mldsa-native`, so that code written against those traits can use
//! mldsa-native. It shows how to build a more convenient API on the crate's
//! one, which writes into outputs the caller owns.
//!
//! The adapter derives signing keys from 32-byte seeds, and draws the
//! randomness of each signature from the caller's RNG. The traits have no
//! context string, so it uses the empty one.
//!
//! `SigningKey::from_seed` builds the key pair in place and then returns it.
//! Returning moves it, and the compiler may leave a copy of the secret key on
//! the stack that is not zeroized.

use mldsa_native::mldsa65;
use signature::rand_core::{TryCryptoRng, UnwrapErr};
use signature::{Error, Keypair, RandomizedSigner, SignatureEncoding, Verifier};
use zeroize::Zeroizing;

// The test vectors of the mldsa-native C tests, to check the key pair
// derived from a seed. Only `RND` and `mldsa65::PK` are used here.
#[allow(dead_code)]
mod test_vectors {
    include!("../../../mldsa-native/tests/data/test_vectors.rs");
}

/// An ML-DSA-65 signature.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct Signature(mldsa65::Signature);

impl TryFrom<&[u8]> for Signature {
    type Error = Error;

    /// Imports an encoded signature, failing if it has the wrong length.
    fn try_from(bytes: &[u8]) -> Result<Self, Error> {
        mldsa65::Signature::try_from(bytes)
            .map(Self)
            .map_err(|_| Error::new())
    }
}

impl From<Signature> for [u8; mldsa65::SIGNATURE_BYTES] {
    fn from(signature: Signature) -> Self {
        *signature.0.as_bytes()
    }
}

impl SignatureEncoding for Signature {
    type Repr = [u8; mldsa65::SIGNATURE_BYTES];
}

/// An ML-DSA-65 public key.
#[derive(Clone, Debug, Eq, PartialEq)]
pub struct VerifyingKey(mldsa65::PublicKey);

impl VerifyingKey {
    /// Imports an encoded public key, failing if it has the wrong length.
    pub fn from_bytes(bytes: &[u8]) -> Result<Self, Error> {
        let mut public_key = mldsa65::PublicKey::uninit();
        public_key.import(bytes).map_err(|_| Error::new())?;
        Ok(Self(public_key))
    }

    /// The encoded public key.
    pub fn to_bytes(&self) -> [u8; mldsa65::PUBLIC_KEY_BYTES] {
        let mut bytes = [0; mldsa65::PUBLIC_KEY_BYTES];
        // `from_bytes` and `SigningKey::from_seed` initialize the private
        // inner key before returning, so export always succeeds here.
        self.0
            .export(&mut bytes)
            .expect("initialized verifying key");
        bytes
    }
}

impl Verifier<Signature> for VerifyingKey {
    fn verify(&self, message: &[u8], signature: &Signature) -> Result<(), Error> {
        mldsa65::verify(&self.0, message, &[], &signature.0).map_err(|_| Error::new())
    }
}

/// An ML-DSA-65 secret key, with its public key.
pub struct SigningKey {
    secret_key: mldsa65::SecretKey,
    verifying_key: VerifyingKey,
}

impl SigningKey {
    /// Derives the key pair from a 32-byte seed, the seed xi of FIPS 204.
    pub fn from_seed(seed: &[u8; mldsa65::SEED_BYTES]) -> Self {
        let mut key = Self {
            secret_key: mldsa65::SecretKey::uninit(),
            verifying_key: VerifyingKey(mldsa65::PublicKey::uninit()),
        };
        mldsa65::keypair_derand(seed, &mut key.verifying_key.0, &mut key.secret_key)
            .expect("keypair_derand fails only if an allocation fails");
        key
    }
}

impl Keypair for SigningKey {
    type VerifyingKey = VerifyingKey;

    fn verifying_key(&self) -> VerifyingKey {
        self.verifying_key.clone()
    }
}

impl RandomizedSigner<Signature> for SigningKey {
    fn try_sign_with_rng<R: TryCryptoRng + ?Sized>(
        &self,
        rng: &mut R,
        message: &[u8],
    ) -> Result<Signature, Error> {
        let mut rnd = Zeroizing::new([0; mldsa65::RND_BYTES]);
        rng.try_fill_bytes(&mut *rnd).map_err(|_| Error::new())?;

        let mut signature = mldsa65::Signature::uninit();
        mldsa65::sign_derand(&self.secret_key, message, &[], &rnd, &mut signature)
            .map_err(|_| Error::new())?;
        Ok(Signature(signature))
    }
}

fn main() {
    // Signer: generate a key pair with the operating system's RNG and
    // publish the encoded public key.
    let mut seed = Zeroizing::new([0; mldsa65::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");
    let signing_key = SigningKey::from_seed(&seed);
    let encoded_verifying_key = signing_key.verifying_key().to_bytes();

    // Signer: sign a message.
    let message = b"message";
    let mut rng = UnwrapErr(getrandom::SysRng);
    let encoded_signature = signing_key.sign_with_rng(&mut rng, message).to_bytes();

    // Verifier: import the public key and the signature, and verify it.
    let verifying_key = VerifyingKey::from_bytes(&encoded_verifying_key).expect("a public key");
    let signature = Signature::try_from(&encoded_signature[..]).expect("an encoded signature");
    verifying_key
        .verify(message, &signature)
        .expect("a valid signature");
    assert!(verifying_key
        .verify(b"another message", &signature)
        .is_err());

    // A seed determines the key pair: the seed of the test vectors gives
    // their public key.
    let signing_key = SigningKey::from_seed(&test_vectors::RND);
    assert_eq!(
        signing_key.verifying_key().to_bytes(),
        test_vectors::mldsa65::PK
    );

    println!("ML-DSA-65 through the signature traits: OK");
}
