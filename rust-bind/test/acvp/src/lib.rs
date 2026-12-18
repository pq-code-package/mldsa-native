// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! The ACVP binaries of the Rust bindings, one per parameter set.
//!
//! They speak the command-line protocol of the ACVP driver
//! `test/acvp/acvp_mldsa.c` of the mldsa-native repository, so its test
//! client `acvp_client.py`, symlinked next to this crate, drives them: each
//! test case is one call, with arguments `NAME=HEX`, and the binary prints
//! its results as lines `NAME=HEX`.

pub use mldsa_native;

fn nibble(digit: u8) -> Option<u8> {
    match digit {
        b'0'..=b'9' => Some(digit - b'0'),
        b'a'..=b'f' => Some(digit - b'a' + 10),
        b'A'..=b'F' => Some(digit - b'A' + 10),
        _ => None,
    }
}

/// Decodes the argument `NAME=HEX`, with hex digits in either case. Returns
/// `None` if the argument has another name or the value is not hex.
pub fn decode_hex(name: &str, arg: &str) -> Option<Vec<u8>> {
    let hex = arg.strip_prefix(name)?.strip_prefix('=')?.as_bytes();
    if hex.len() % 2 != 0 {
        return None;
    }
    (0..hex.len() / 2)
        .map(|i| Some((nibble(hex[2 * i])? << 4) | nibble(hex[2 * i + 1])?))
        .collect()
}

/// Decodes the argument `NAME=HEX` into exactly `N` bytes.
pub fn decode_array<const N: usize>(name: &str, arg: &str) -> Option<[u8; N]> {
    decode_hex(name, arg)?.try_into().ok()
}

/// Prints the line `NAME=HEX`, with upper-case hex digits.
pub fn print_hex(name: &str, bytes: &[u8]) {
    let hex: String = bytes.iter().map(|byte| format!("{byte:02X}")).collect();
    println!("{name}={hex}");
}

/// Defines `main` of the ACVP binary for `$level`, a parameter-set module of
/// `mldsa_native`. The protocol is that of the ACVP driver
/// `test/acvp/acvp_mldsa.c` of the mldsa-native repository, without the
/// modes for HashML-DSA and without `externalMu=0`, which the bindings do not
/// provide:
///
/// ```text
/// acvp_mldsa{lvl} --info
/// acvp_mldsa{lvl} keyGen seed=HEX
/// acvp_mldsa{lvl} sigGen message=HEX sk=HEX|seed=HEX context=HEX rnd=HEX
/// acvp_mldsa{lvl} sigGenDeterministic message=HEX sk=HEX|seed=HEX context=HEX
/// acvp_mldsa{lvl} sigGenInternal message=HEX sk=HEX|seed=HEX externalMu=1 rnd=HEX
/// acvp_mldsa{lvl} sigGenInternalDeterministic message=HEX sk=HEX|seed=HEX externalMu=1
/// acvp_mldsa{lvl} sigVer message=HEX context=HEX signature=HEX pk=HEX
/// acvp_mldsa{lvl} sigVerInternal message=HEX signature=HEX pk=HEX externalMu=1
/// ```
#[macro_export]
macro_rules! acvp_main {
    ($level:ident) => {
        use std::process::ExitCode;

        #[allow(unused_imports)]
        use $crate::mldsa_native::$level::{self as dsa, PublicKey, SecretKey, Signature};
        #[allow(unused_imports)]
        use $crate::mldsa_native::Error;
        #[allow(unused_imports)]
        use $crate::{decode_array, decode_hex, print_hex};

        const USAGE: &str = concat!(
            "acvp_",
            stringify!($level),
            " [keyGen|sigGen|sigGenDeterministic|sigGenInternal|",
            "sigGenInternalDeterministic|sigVer|sigVerInternal] {test specific arguments}"
        );

        fn main() -> ExitCode {
            let args: Vec<String> = std::env::args().skip(1).collect();
            let args: Vec<&str> = args.iter().map(String::as_str).collect();
            let result: Result<(), String> = match args.as_slice() {
                ["--info"] => {
                    info();
                    Ok(())
                }
                #[cfg(feature = "keygen")]
                ["keyGen", seed] => key_gen(seed),
                #[cfg(feature = "sign")]
                ["sigGen", message, sk, context, rnd] => sig_gen(message, sk, context, Some(rnd)),
                #[cfg(feature = "sign")]
                ["sigGenDeterministic", message, sk, context] => {
                    sig_gen(message, sk, context, None)
                }
                #[cfg(feature = "sign")]
                ["sigGenInternal", mu, sk, "externalMu=1", rnd] => sig_gen_mu(mu, sk, Some(rnd)),
                #[cfg(feature = "sign")]
                ["sigGenInternalDeterministic", mu, sk, "externalMu=1"] => sig_gen_mu(mu, sk, None),
                #[cfg(feature = "verify")]
                ["sigVer", message, context, signature, pk] => {
                    sig_ver(message, context, signature, pk)
                }
                #[cfg(feature = "verify")]
                ["sigVerInternal", mu, signature, pk, "externalMu=1"] => {
                    sig_ver_mu(mu, signature, pk)
                }
                _ => Err(USAGE.into()),
            };
            match result {
                Ok(()) => ExitCode::SUCCESS,
                Err(message) => {
                    eprintln!("{message}");
                    ExitCode::FAILURE
                }
            }
        }

        /// Prints the ACVP modes of this build, for the client to select the
        /// test cases.
        fn info() {
            #[cfg(feature = "keygen")]
            println!("keyGen");
            #[cfg(feature = "sign")]
            println!("sigGen");
            #[cfg(feature = "verify")]
            println!("sigVer");
        }

        #[cfg(feature = "keygen")]
        fn key_gen(seed: &str) -> Result<(), String> {
            let seed = decode_array("seed", seed).ok_or(USAGE)?;
            let mut public_key = PublicKey::uninit();
            let mut secret_key = SecretKey::uninit();
            dsa::keypair_derand(&seed, &mut public_key, &mut secret_key)
                .map_err(|error| error.to_string())?;
            let mut pk = [0; dsa::PUBLIC_KEY_BYTES];
            public_key
                .export(&mut pk)
                .map_err(|error| error.to_string())?;
            print_hex("pk", &pk);
            let mut sk = [0; dsa::SECRET_KEY_BYTES];
            secret_key
                .export(&mut sk)
                .map_err(|error| error.to_string())?;
            print_hex("sk", &sk);
            Ok(())
        }

        /// The secret key, given as such (key format "expanded") or as the
        /// seed of key generation (key format "seed").
        #[cfg(feature = "sign")]
        fn secret_key(arg: &str) -> Result<SecretKey, String> {
            let mut secret_key = SecretKey::uninit();
            if arg.starts_with("seed=") {
                expand_seed(arg, &mut secret_key)?;
            } else {
                decode_hex("sk", arg)
                    .and_then(|bytes| secret_key.import(&bytes).ok())
                    .ok_or(USAGE)?;
            }
            Ok(secret_key)
        }

        #[cfg(all(feature = "sign", feature = "keygen"))]
        fn expand_seed(seed: &str, secret_key: &mut SecretKey) -> Result<(), String> {
            let seed = decode_array("seed", seed).ok_or(USAGE)?;
            dsa::keypair_derand(&seed, &mut PublicKey::uninit(), secret_key)
                .map_err(|error| error.to_string())
        }

        #[cfg(all(feature = "sign", not(feature = "keygen")))]
        fn expand_seed(_: &str, _: &mut SecretKey) -> Result<(), String> {
            Err("seed key format requires the keyGen API".into())
        }

        /// The randomness of the signature, all zeros for deterministic
        /// signing.
        #[cfg(feature = "sign")]
        fn randomness(rnd: Option<&str>) -> Result<[u8; dsa::RND_BYTES], String> {
            match rnd {
                Some(rnd) => Ok(decode_array("rnd", rnd).ok_or(USAGE)?),
                None => Ok([0; dsa::RND_BYTES]),
            }
        }

        #[cfg(feature = "sign")]
        fn sig_gen(
            message: &str,
            sk: &str,
            context: &str,
            rnd: Option<&str>,
        ) -> Result<(), String> {
            let message = decode_hex("message", message).ok_or(USAGE)?;
            let context = decode_hex("context", context).ok_or(USAGE)?;
            let secret_key = secret_key(sk)?;
            let rnd = randomness(rnd)?;
            let mut signature = Signature::uninit();
            dsa::sign_derand(&secret_key, &message, &context, &rnd, &mut signature)
                .map_err(|error| error.to_string())?;
            print_hex("signature", signature.as_bytes());
            Ok(())
        }

        #[cfg(feature = "sign")]
        fn sig_gen_mu(mu: &str, sk: &str, rnd: Option<&str>) -> Result<(), String> {
            let mu = decode_array("message", mu).ok_or(USAGE)?;
            let secret_key = secret_key(sk)?;
            let rnd = randomness(rnd)?;
            let mut signature = Signature::uninit();
            dsa::sign_mu_derand(&secret_key, &mu, &rnd, &mut signature)
                .map_err(|error| error.to_string())?;
            print_hex("signature", signature.as_bytes());
            Ok(())
        }

        #[cfg(feature = "verify")]
        fn verifier_inputs(signature: &str, pk: &str) -> Result<(Signature, PublicKey), String> {
            let signature = decode_hex("signature", signature)
                .and_then(|bytes| Signature::try_from(bytes.as_slice()).ok())
                .ok_or(USAGE)?;
            let mut public_key = PublicKey::uninit();
            decode_hex("pk", pk)
                .and_then(|bytes| public_key.import(&bytes).ok())
                .ok_or(USAGE)?;
            Ok((signature, public_key))
        }

        #[cfg(feature = "verify")]
        fn report(result: Result<(), Error>) -> Result<(), String> {
            match result {
                Ok(()) => println!("valid=1"),
                // A rejected signature is a test result; any other error fails.
                Err(Error::InvalidSignature) => println!("valid=0"),
                Err(error) => return Err(error.to_string()),
            }
            Ok(())
        }

        #[cfg(feature = "verify")]
        fn sig_ver(message: &str, context: &str, signature: &str, pk: &str) -> Result<(), String> {
            let message = decode_hex("message", message).ok_or(USAGE)?;
            let context = decode_hex("context", context).ok_or(USAGE)?;
            let (signature, public_key) = verifier_inputs(signature, pk)?;
            report(dsa::verify(&public_key, &message, &context, &signature))
        }

        #[cfg(feature = "verify")]
        fn sig_ver_mu(mu: &str, signature: &str, pk: &str) -> Result<(), String> {
            let mu = decode_array("message", mu).ok_or(USAGE)?;
            let (signature, public_key) = verifier_inputs(signature, pk)?;
            report(dsa::verify_mu(&public_key, &mu, &signature))
        }
    };
}
