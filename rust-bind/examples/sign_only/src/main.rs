// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! The signer side alone: import a stored secret key, then sign a message.
//! The crate builds no key generation or verification code.

use mldsa_native::{mldsa87, Error};
use zeroize::Zeroizing;

// The test vectors of the mldsa-native C tests, for a secret key: this
// build cannot generate keys.
#[allow(dead_code)]
mod test_vectors {
    include!("../../../mldsa-native/tests/data/test_vectors.rs");
}

fn main() -> Result<(), Error> {
    // The signer's stored secret key, here the test vector's. Signing does
    // not check it, so it must come from storage that is trusted. With the
    // feature `keygen`, `public_key_from_secret_key` checks it.
    let mut secret_key = mldsa87::SecretKey::uninit();
    secret_key.import(&test_vectors::mldsa87::SK)?;

    let message = b"message";
    let context = b"mldsa-native example";
    let mut rnd = Zeroizing::new([0; mldsa87::RND_BYTES]);
    getrandom::fill(&mut *rnd).expect("no random numbers");

    let mut signature = mldsa87::Signature::uninit();

    mldsa87::sign_derand(&secret_key, message, context, &rnd, &mut signature)?;

    // Send the message and the encoded signature to the verifier.
    println!(
        "ML-DSA-87 signing: {}-byte signature",
        signature.as_bytes().len()
    );
    Ok(())
}
