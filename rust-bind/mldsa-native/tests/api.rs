// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

// The same tests for every parameter set, each enabled with the operations
// it needs. CI also runs them with one operation at a time, through
// `rust-bind/scripts/tests func --features ...`.

#[allow(dead_code)]
mod test_vectors {
    include!("data/test_vectors.rs");
}

#[allow(dead_code)]
#[path = "support/notrandombytes.rs"]
mod notrandombytes;

/// The rounds of the randomized tests, as `NTESTS` in
/// `test/src/test_mldsa.c` of the mldsa-native repository.
#[allow(dead_code)]
const NTESTS: usize = 100;

// The port of notrandombytes gives the stream from which the test vectors
// were generated.
#[test]
fn notrandombytes_matches_the_c_tests() {
    let mut rnd = [0; 32];
    notrandombytes::NotRandomBytes::new().fill(&mut rnd);
    assert_eq!(rnd, test_vectors::RND);
}

macro_rules! test_level {
    ($feature:literal, $level:ident) => {
        #[cfg(feature = $feature)]
        mod $level {
            #[allow(unused_imports)]
            use super::test_vectors::{self, $level as expected, CTX, MSG};
            #[allow(unused_imports)]
            use mldsa_native::{$level, Error};

            // Keys from and to their FIPS 204 encodings.
            #[allow(dead_code)]
            fn import_pk(bytes: &[u8]) -> $level::PublicKey {
                let mut public_key = $level::PublicKey::uninit();
                public_key.import(bytes).unwrap();
                public_key
            }

            #[allow(dead_code)]
            fn import_sk(bytes: &[u8]) -> $level::SecretKey {
                let mut secret_key = $level::SecretKey::uninit();
                secret_key.import(bytes).unwrap();
                secret_key
            }

            #[allow(dead_code)]
            fn export_pk(public_key: &$level::PublicKey) -> [u8; $level::PUBLIC_KEY_BYTES] {
                let mut bytes = [0; $level::PUBLIC_KEY_BYTES];
                public_key.export(&mut bytes).unwrap();
                bytes
            }

            #[allow(dead_code)]
            fn export_sk(secret_key: &$level::SecretKey) -> [u8; $level::SECRET_KEY_BYTES] {
                let mut bytes = [0; $level::SECRET_KEY_BYTES];
                secret_key.export(&mut bytes).unwrap();
                bytes
            }

            // The randomized tests of `test/src/test_mldsa.c` of the
            // mldsa-native repository, except those of HashML-DSA, in the
            // same order and with the random bytes drawn from notrandombytes
            // as the randomized C API draws them.
            #[cfg(all(feature = "keygen", feature = "sign", feature = "verify"))]
            mod randomized {
                use super::super::notrandombytes::NotRandomBytes;
                use super::{export_pk, export_sk, import_pk, import_sk, $level, Error};

                const MLEN: usize = 59;
                const CTXLEN: usize = 1;

                fn random<const N: usize>(rng: &mut NotRandomBytes) -> [u8; N] {
                    let mut bytes = [0; N];
                    rng.fill(&mut bytes);
                    bytes
                }

                // A position below `len`, from a native `size_t`.
                fn random_index(rng: &mut NotRandomBytes, len: usize) -> usize {
                    usize::from_ne_bytes(random(rng)) % len
                }

                // `mld_sign_keypair`.
                fn keypair(rng: &mut NotRandomBytes) -> ($level::PublicKey, $level::SecretKey) {
                    let mut public_key = $level::PublicKey::uninit();
                    let mut secret_key = $level::SecretKey::uninit();
                    $level::keypair_derand(&random(rng), &mut public_key, &mut secret_key).unwrap();
                    (public_key, secret_key)
                }

                // `mld_sign_signature`.
                fn sign(
                    rng: &mut NotRandomBytes,
                    secret_key: &$level::SecretKey,
                    message: &[u8],
                    context: &[u8],
                ) -> $level::Signature {
                    let mut signature = $level::Signature::uninit();
                    $level::sign_derand(secret_key, message, context, &random(rng), &mut signature)
                        .unwrap();
                    signature
                }

                fn test_sign(rng: &mut NotRandomBytes) {
                    let (public_key, secret_key) = keypair(rng);
                    let context: [u8; CTXLEN] = random(rng);
                    let message: [u8; MLEN] = random(rng);
                    let signature = sign(rng, &secret_key, &message, &context);
                    $level::verify(&public_key, &message, &context, &signature).unwrap();
                }

                // Exercise each key's bytes at both even and odd addresses.
                // Keep the caller's signature, message and context at odd addresses.
                fn test_sign_unaligned(rng: &mut NotRandomBytes) {
                    #[repr(C, align(16))]
                    struct Unaligned<T> {
                        _pad: u8,
                        value: T,
                    }
                    fn unaligned<T>(value: T) -> Unaligned<T> {
                        Unaligned { _pad: 0, value }
                    }

                    // With an odd array stride, each key's byte field has
                    // opposite parities in the two elements at any field offset.
                    assert_eq!(size_of::<$level::PublicKey>() % 2, 1);
                    assert_eq!(size_of::<$level::SecretKey>() % 2, 1);
                    let mut public_keys = [const { $level::PublicKey::uninit() }; 2];
                    let mut secret_keys = [const { $level::SecretKey::uninit() }; 2];
                    let mut signature = unaligned($level::Signature::uninit());
                    let mut context = unaligned([0; CTXLEN]);
                    let mut message = unaligned([0; MLEN]);
                    for address in [
                        signature.value.as_bytes().as_ptr(),
                        context.value.as_ptr(),
                        message.value.as_ptr(),
                    ] {
                        assert_eq!(address as usize % 2, 1);
                    }

                    rng.fill(&mut context.value);
                    rng.fill(&mut message.value);
                    for (pk, sk) in public_keys.iter_mut().zip(&mut secret_keys) {
                        $level::keypair_derand(&random(rng), pk, sk).unwrap();
                        $level::sign_derand(
                            sk,
                            &message.value,
                            &context.value,
                            &random(rng),
                            &mut signature.value,
                        )
                        .unwrap();
                        $level::verify(pk, &message.value, &context.value, &signature.value)
                            .unwrap();
                    }
                }

                fn test_sign_extmu(rng: &mut NotRandomBytes) {
                    let (public_key, secret_key) = keypair(rng);
                    let mu = random(rng);
                    let mut signature = $level::Signature::uninit();
                    $level::sign_mu_derand(&secret_key, &mu, &random(rng), &mut signature).unwrap();
                    $level::verify_mu(&public_key, &mu, &signature).unwrap();
                }

                fn test_sign_empty_message(rng: &mut NotRandomBytes) {
                    let (public_key, secret_key) = keypair(rng);
                    let context: [u8; CTXLEN] = random(rng);
                    let signature = sign(rng, &secret_key, &[], &context);
                    $level::verify(&public_key, &[], &context, &signature).unwrap();
                }

                fn test_pk_from_sk(rng: &mut NotRandomBytes) {
                    let (public_key, secret_key) = keypair(rng);
                    let mut derived = $level::PublicKey::uninit();
                    $level::public_key_from_secret_key(&secret_key, &mut derived).unwrap();
                    assert_eq!(export_pk(&derived), export_pk(&public_key));

                    // A byte of t0, at the end of the secret key, and of tr,
                    // after rho and K.
                    for position in [$level::SECRET_KEY_BYTES - 10, 2 * 32 + 10] {
                        let mut secret_key = export_sk(&secret_key);
                        secret_key[position] ^= 1;
                        assert_eq!(
                            $level::public_key_from_secret_key(
                                &import_sk(&secret_key),
                                &mut derived
                            ),
                            Err(Error::InvalidSecretKey)
                        );
                    }
                }

                // One flipped bit in the public key, the signature or the
                // context string.
                fn test_wrong_input(rng: &mut NotRandomBytes) {
                    for input in ["pk", "sig", "ctx"] {
                        let (public_key, secret_key) = keypair(rng);
                        let mut context: [u8; CTXLEN] = random(rng);
                        let message: [u8; MLEN] = random(rng);
                        let signature = sign(rng, &secret_key, &message, &context);

                        let mut public_key = export_pk(&public_key);
                        let mut signature = *signature.as_bytes();
                        let bytes = match input {
                            "pk" => &mut public_key[..],
                            "sig" => &mut signature[..],
                            _ => &mut context[..],
                        };
                        bytes[random_index(rng, bytes.len())] ^= 1;
                        assert_eq!(
                            $level::verify(
                                &import_pk(&public_key),
                                &message,
                                &context,
                                &$level::Signature::from_bytes(signature)
                            ),
                            Err(Error::InvalidSignature),
                            "{input}"
                        );
                    }
                }

                #[test]
                fn randomized() {
                    let mut rng = NotRandomBytes::new();
                    for _ in 0..super::super::NTESTS {
                        test_sign(&mut rng);
                        test_sign_unaligned(&mut rng);
                        test_sign_extmu(&mut rng);
                        test_sign_empty_message(&mut rng);
                        test_pk_from_sk(&mut rng);
                        test_wrong_input(&mut rng);
                    }
                }
            }

            // Each operation on its own gives the test vectors of the
            // mldsa-native C tests, so these tests hold for any set of
            // enabled operations. They are named after their counterparts
            // in `test/src/test_mldsa.c` of the mldsa-native repository.

            #[cfg(feature = "keygen")]
            #[test]
            fn test_sign_expected_keypair() {
                let mut public_key = $level::PublicKey::uninit();
                let mut secret_key = $level::SecretKey::uninit();
                $level::keypair_derand(&test_vectors::RND, &mut public_key, &mut secret_key)
                    .unwrap();
                assert_eq!(export_pk(&public_key), expected::PK);
                assert_eq!(export_sk(&secret_key), expected::SK);
            }

            #[cfg(feature = "sign")]
            #[test]
            fn test_sign_expected_sign() {
                let secret_key = import_sk(&expected::SK);
                let mut signature = $level::Signature::uninit();
                $level::sign_derand(&secret_key, MSG, CTX, &test_vectors::RND, &mut signature)
                    .unwrap();
                assert_eq!(signature.as_bytes(), &expected::SIG);

                $level::sign_mu_derand(
                    &secret_key,
                    &test_vectors::MU,
                    &test_vectors::RND,
                    &mut signature,
                )
                .unwrap();
                assert_eq!(signature.as_bytes(), &expected::SIG_EXTMU);
            }

            #[cfg(feature = "verify")]
            #[test]
            fn test_sign_expected_verify() {
                let public_key = import_pk(&expected::PK);
                let signature = $level::Signature::from_bytes(expected::SIG);
                $level::verify(&public_key, MSG, CTX, &signature).unwrap();
                let signature = $level::Signature::from_bytes(expected::SIG_EXTMU);
                $level::verify_mu(&public_key, &test_vectors::MU, &signature).unwrap();
            }

            #[test]
            fn imports_check_the_length() {
                assert_eq!(export_pk(&import_pk(&expected::PK)), expected::PK);
                assert_eq!(export_sk(&import_sk(&expected::SK)), expected::SK);
                assert_eq!(
                    $level::Signature::try_from(&expected::SIG[..])
                        .unwrap()
                        .as_bytes(),
                    &expected::SIG
                );

                // Wrong lengths: one byte short, one byte long, and empty. A
                // failed import leaves the key unchanged.
                let long_pk = [0; $level::PUBLIC_KEY_BYTES + 1];
                let long_sk = [0; $level::SECRET_KEY_BYTES + 1];
                let long_sig = [0; $level::SIGNATURE_BYTES + 1];
                for (pk, sk, sig) in [
                    (&expected::PK[1..], &expected::SK[1..], &expected::SIG[1..]),
                    (&long_pk[..], &long_sk[..], &long_sig[..]),
                    (&[][..], &[][..], &[][..]),
                ] {
                    let mut public_key = import_pk(&expected::PK);
                    assert_eq!(public_key.import(pk), Err(Error::InvalidLength));
                    assert!(public_key == import_pk(&expected::PK));
                    let mut secret_key = import_sk(&expected::SK);
                    assert_eq!(secret_key.import(sk), Err(Error::InvalidLength));
                    assert_eq!(export_sk(&secret_key), expected::SK);
                    assert!(matches!(
                        $level::Signature::try_from(sig),
                        Err(Error::InvalidLength)
                    ));

                    // A failed import leaves the key uninitialized.
                    let mut public_key = $level::PublicKey::uninit();
                    assert_eq!(public_key.import(pk), Err(Error::InvalidLength));
                    assert!(public_key == $level::PublicKey::uninit());
                }
            }

            #[test]
            fn exporting_uninitialized_keys_preserves_the_destination() {
                let mut pk = [0x42; $level::PUBLIC_KEY_BYTES];
                let mut sk = [0x42; $level::SECRET_KEY_BYTES];
                assert_eq!(
                    $level::PublicKey::uninit().export(&mut pk),
                    Err(Error::InvalidPublicKey)
                );
                assert_eq!(
                    $level::SecretKey::uninit().export(&mut sk),
                    Err(Error::InvalidSecretKey)
                );
                assert_eq!(pk, [0x42; $level::PUBLIC_KEY_BYTES]);
                assert_eq!(sk, [0x42; $level::SECRET_KEY_BYTES]);
            }

            // `{:?}` shows no bytes of a secret key.
            #[test]
            fn debug_shows_no_secrets() {
                let secret_key = import_sk(&expected::SK);
                assert_eq!(format!("{secret_key:?}"), "SecretKey([REDACTED])");
            }

            // Dropping a secret key zeroizes its bytes.
            #[test]
            fn secrets_are_zeroized_when_dropped() {
                use core::mem::{size_of, MaybeUninit};

                // The encoded key bytes and the initialization flag.
                const N: usize = $level::SECRET_KEY_BYTES + 1;
                assert_eq!(size_of::<$level::SecretKey>(), N);
                let mut slot = MaybeUninit::new(import_sk(&expected::SK));
                // SAFETY: `slot` holds a key, which is dropped once here; its
                // storage stays valid, and its N bytes, written by the
                // zeroization, are initialized.
                let bytes = unsafe {
                    core::ptr::drop_in_place(slot.as_mut_ptr());
                    core::ptr::read(slot.as_ptr().cast::<[u8; N]>())
                };
                assert_eq!(bytes, [0; N]);
            }

            // The context string may have up to 255 bytes.
            #[cfg(all(feature = "sign", feature = "verify"))]
            #[test]
            fn context_length() {
                let secret_key = import_sk(&expected::SK);
                let public_key = import_pk(&expected::PK);
                let context = [0x5a; 256];
                let rnd = &test_vectors::RND;
                let mut signature = $level::Signature::uninit();
                for len in [0, 1, 255] {
                    $level::sign_derand(&secret_key, MSG, &context[..len], rnd, &mut signature)
                        .unwrap();
                    $level::verify(&public_key, MSG, &context[..len], &signature).unwrap();
                    for other in (0..=255).filter(|other| *other != len) {
                        assert_eq!(
                            $level::verify(&public_key, MSG, &context[..other], &signature),
                            Err(Error::InvalidSignature)
                        );
                    }
                }

                // A longer one fails, and zeroizes a signature that held
                // another value.
                assert_eq!(
                    $level::verify(&public_key, MSG, &context, &signature),
                    Err(Error::InvalidContext)
                );
                assert_eq!(
                    $level::sign_derand(&secret_key, MSG, &context, rnd, &mut signature),
                    Err(Error::InvalidContext)
                );
                assert_eq!(signature.as_bytes(), &[0; $level::SIGNATURE_BYTES]);
            }

            // Inputs that share memory.
            #[cfg(all(feature = "sign", feature = "verify"))]
            #[test]
            fn inputs_may_overlap() {
                let secret_key = import_sk(&expected::SK);
                let public_key = import_pk(&expected::PK);
                let rnd = &test_vectors::RND;
                let mut signature = $level::Signature::uninit();
                $level::sign_derand(&secret_key, rnd, rnd, rnd, &mut signature).unwrap();
                $level::verify(&public_key, rnd, rnd, &signature).unwrap();

                let bytes = signature.as_bytes();
                assert_eq!(
                    $level::verify(&public_key, bytes, &bytes[..32], &signature),
                    Err(Error::InvalidSignature)
                );
                let mu = bytes[..$level::MU_BYTES].try_into().unwrap();
                assert_eq!(
                    $level::verify_mu(&public_key, mu, &signature),
                    Err(Error::InvalidSignature)
                );

                // The unused bytes of the hint are zero, so a signature on a
                // zero byte can contain its message.
                $level::sign_derand(&secret_key, &[0], &[0], rnd, &mut signature).unwrap();
                let zero = signature.as_bytes().iter().rposition(|&byte| byte == 0);
                let zero = &signature.as_bytes()[zero.unwrap()..][..1];
                $level::verify(&public_key, zero, zero, &signature).unwrap();
            }

            #[cfg(feature = "verify")]
            #[test]
            fn uninit_and_zeroed_signatures_are_rejected() {
                let public_key = import_pk(&expected::PK);
                for signature in [
                    $level::Signature::uninit(),
                    // As signing leaves it on error.
                    $level::Signature::from_bytes([0; $level::SIGNATURE_BYTES]),
                ] {
                    assert_eq!(
                        $level::verify(&public_key, MSG, CTX, &signature),
                        Err(Error::InvalidSignature)
                    );
                }
            }

            #[cfg(feature = "verify")]
            #[test]
            fn uninitialized_public_key_is_rejected() {
                let public_key = $level::PublicKey::uninit();
                let signature = $level::Signature::from_bytes(expected::SIG);
                assert_eq!(
                    $level::verify(&public_key, MSG, CTX, &signature),
                    Err(Error::InvalidPublicKey)
                );
                assert_eq!(
                    $level::verify_mu(&public_key, &test_vectors::MU, &signature),
                    Err(Error::InvalidPublicKey)
                );
            }

            #[cfg(feature = "sign")]
            #[test]
            fn uninitialized_secret_key_is_rejected() {
                let secret_key = $level::SecretKey::uninit();
                let rnd = &test_vectors::RND;
                let mut signature = $level::Signature::from_bytes(expected::SIG);
                assert_eq!(
                    $level::sign_derand(&secret_key, MSG, CTX, rnd, &mut signature),
                    Err(Error::InvalidSecretKey)
                );
                assert_eq!(signature.as_bytes(), &[0; $level::SIGNATURE_BYTES]);

                let mut signature = $level::Signature::from_bytes(expected::SIG);
                assert_eq!(
                    $level::sign_mu_derand(&secret_key, &test_vectors::MU, rnd, &mut signature),
                    Err(Error::InvalidSecretKey)
                );
                assert_eq!(signature.as_bytes(), &[0; $level::SIGNATURE_BYTES]);
            }

            #[cfg(feature = "keygen")]
            #[test]
            fn public_key_from_secret_key() {
                let mut public_key = $level::PublicKey::uninit();
                $level::public_key_from_secret_key(&import_sk(&expected::SK), &mut public_key)
                    .unwrap();
                assert!(public_key == import_pk(&expected::PK));

                // A secret key with a corrupted tr and an uninitialized secret
                // key both leave the output public key uninitialized.
                let mut invalid = expected::SK;
                invalid[64] ^= 1;
                for secret_key in [import_sk(&invalid), $level::SecretKey::uninit()] {
                    let mut public_key = import_pk(&expected::PK);
                    assert_eq!(
                        $level::public_key_from_secret_key(&secret_key, &mut public_key),
                        Err(Error::InvalidSecretKey)
                    );
                    let mut bytes = expected::PK;
                    assert_eq!(public_key.export(&mut bytes), Err(Error::InvalidPublicKey));
                    assert_eq!(bytes, expected::PK);
                    #[cfg(feature = "verify")]
                    assert_eq!(
                        $level::verify(
                            &public_key,
                            MSG,
                            CTX,
                            &$level::Signature::from_bytes(expected::SIG)
                        ),
                        Err(Error::InvalidPublicKey)
                    );
                }
            }
        }
    };
}

test_level!("mldsa44", mldsa44);
test_level!("mldsa65", mldsa65);
test_level!("mldsa87", mldsa87);
