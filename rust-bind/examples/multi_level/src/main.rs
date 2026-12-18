// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! All three parameter sets in one program, with every operation. Each has
//! its own module with the same API.

use mldsa_native::{mldsa44, mldsa65, mldsa87, Error};
use zeroize::Zeroizing;

const MESSAGE: &[u8] = b"message";
const CONTEXT: &[u8] = b"mldsa-native example";

fn round_trip_44() -> Result<(), Error> {
    // The signer generates a key pair and publishes the encoded public key.
    let mut seed = Zeroizing::new([0; mldsa44::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");

    let mut public_key = mldsa44::PublicKey::uninit();

    let mut secret_key = mldsa44::SecretKey::uninit();

    mldsa44::keypair_derand(&seed, &mut public_key, &mut secret_key)?;
    let mut encoded_public_key = [0; mldsa44::PUBLIC_KEY_BYTES];
    public_key.export(&mut encoded_public_key)?;

    // The signer signs the message and sends it with the encoded signature.
    let mut rnd = Zeroizing::new([0; mldsa44::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa44::Signature::uninit();

    mldsa44::sign_derand(&secret_key, MESSAGE, CONTEXT, &rnd, &mut signature)?;
    let encoded_signature = *signature.as_bytes();

    // The verifier imports the public key and the signature, and verifies it.
    let mut public_key = mldsa44::PublicKey::uninit();
    public_key.import(&encoded_public_key)?;
    let signature = mldsa44::Signature::try_from(&encoded_signature[..])?;
    mldsa44::verify(&public_key, MESSAGE, CONTEXT, &signature)
}

/// The calls of `round_trip_44`, with `mldsa65`.
fn round_trip_65() -> Result<(), Error> {
    let mut seed = Zeroizing::new([0; mldsa65::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");

    let mut public_key = mldsa65::PublicKey::uninit();

    let mut secret_key = mldsa65::SecretKey::uninit();

    mldsa65::keypair_derand(&seed, &mut public_key, &mut secret_key)?;
    let mut encoded_public_key = [0; mldsa65::PUBLIC_KEY_BYTES];
    public_key.export(&mut encoded_public_key)?;

    let mut rnd = Zeroizing::new([0; mldsa65::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa65::Signature::uninit();

    mldsa65::sign_derand(&secret_key, MESSAGE, CONTEXT, &rnd, &mut signature)?;
    let encoded_signature = *signature.as_bytes();

    let mut public_key = mldsa65::PublicKey::uninit();
    public_key.import(&encoded_public_key)?;
    let signature = mldsa65::Signature::try_from(&encoded_signature[..])?;
    mldsa65::verify(&public_key, MESSAGE, CONTEXT, &signature)
}

/// The calls of `round_trip_44`, with `mldsa87`.
fn round_trip_87() -> Result<(), Error> {
    let mut seed = Zeroizing::new([0; mldsa87::SEED_BYTES]);
    getrandom::fill(&mut *seed).expect("no random numbers");

    let mut public_key = mldsa87::PublicKey::uninit();

    let mut secret_key = mldsa87::SecretKey::uninit();

    mldsa87::keypair_derand(&seed, &mut public_key, &mut secret_key)?;
    let mut encoded_public_key = [0; mldsa87::PUBLIC_KEY_BYTES];
    public_key.export(&mut encoded_public_key)?;

    let mut rnd = Zeroizing::new([0; mldsa87::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa87::Signature::uninit();

    mldsa87::sign_derand(&secret_key, MESSAGE, CONTEXT, &rnd, &mut signature)?;
    let encoded_signature = *signature.as_bytes();

    let mut public_key = mldsa87::PublicKey::uninit();
    public_key.import(&encoded_public_key)?;
    let signature = mldsa87::Signature::try_from(&encoded_signature[..])?;
    mldsa87::verify(&public_key, MESSAGE, CONTEXT, &signature)
}

fn main() -> Result<(), Error> {
    round_trip_44()?;
    round_trip_65()?;
    round_trip_87()?;
    println!("ML-DSA-44, -65 and -87: the signatures are valid");
    Ok(())
}
