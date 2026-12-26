// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! The verifier side alone: import a public key, then verify a signature.
//! The crate builds no key generation or signing code.

use mldsa_native::{mldsa87, Error};

// The test vectors of the mldsa-native C tests, for a public key and a
// signature: this build can neither generate keys nor sign.
#[allow(dead_code)]
mod test_vectors {
    include!("../../../mldsa-native/tests/data/test_vectors.rs");
}

fn main() -> Result<(), Error> {
    use test_vectors::{mldsa87 as expected, CTX, MSG};

    // The signer's encoded public key. Verification trusts it, so it must
    // come from a trusted source, such as a certificate.
    let encoded_public_key: &[u8] = &expected::PK;
    let mut public_key = mldsa87::PublicKey::uninit();
    public_key.import(encoded_public_key)?;

    // The encoded signature from the signer, for the message MSG. The
    // context string CTX is fixed by the application.
    let encoded_signature: &[u8] = &expected::SIG;
    let signature = mldsa87::Signature::try_from(encoded_signature)?;

    mldsa87::verify(&public_key, MSG, CTX, &signature)?;

    println!("ML-DSA-87 verification: the signature is valid");
    Ok(())
}
