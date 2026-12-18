// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! ML-DSA-87 alone, with every operation. The crate builds no code for
//! the other parameter sets.

use mldsa_native::{mldsa87, Error};
use zeroize::Zeroizing;

const CONTEXT: &[u8] = b"mldsa-native example";

fn main() -> Result<(), Error> {
    // The signer generates a key pair and publishes the encoded public key.
    let mut seed = Zeroizing::new([0; mldsa87::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");

    let mut public_key = mldsa87::PublicKey::uninit();

    let mut secret_key = mldsa87::SecretKey::uninit();

    mldsa87::keypair_derand(&seed, &mut public_key, &mut secret_key)?;
    let mut encoded_public_key = [0; mldsa87::PUBLIC_KEY_BYTES];
    public_key.export(&mut encoded_public_key)?;

    // The signer signs a message and sends it with the encoded signature.
    let message = b"message";
    let mut rnd = Zeroizing::new([0; mldsa87::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa87::Signature::uninit();

    mldsa87::sign_derand(&secret_key, message, CONTEXT, &rnd, &mut signature)?;
    let encoded_signature = *signature.as_bytes();

    // The verifier imports the public key and the signature, and verifies it.
    let mut public_key = mldsa87::PublicKey::uninit();
    public_key.import(&encoded_public_key)?;
    let signature = mldsa87::Signature::try_from(&encoded_signature[..])?;
    mldsa87::verify(&public_key, message, CONTEXT, &signature)?;

    // Another message fails.
    assert_eq!(
        mldsa87::verify(&public_key, b"another message", CONTEXT, &signature),
        Err(Error::InvalidSignature)
    );

    println!("ML-DSA-87: the signature is valid");
    Ok(())
}
