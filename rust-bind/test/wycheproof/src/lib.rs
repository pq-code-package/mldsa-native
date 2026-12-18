// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! The Wycheproof binaries of the Rust bindings, one per parameter set.
//!
//! They speak the command-line protocol of the Wycheproof driver
//! `test/wycheproof/wycheproof_mldsa.c` of the mldsa-native repository, so
//! its test client `wycheproof_client.py`, symlinked next to this crate,
//! drives them: each test case is one call, with arguments `NAME=HEX`, and
//! the binary prints its results as lines `NAME=HEX`.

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

/// Defines `main` of the Wycheproof binary for `$level`, a parameter-set
/// module of `mldsa_native`. The protocol is that of the Wycheproof driver
/// `test/wycheproof/wycheproof_mldsa.c` of the mldsa-native repository,
/// except that `externalMu=0` is missing where the message is signed without
/// a context string, which the bindings do not provide:
///
/// ```text
/// wycheproof_mldsa{lvl} --info
/// wycheproof_mldsa{lvl} sigGenSeedDeterministic seed=HEX message=HEX context=HEX externalMu=0/1 [rnd=HEX]
/// wycheproof_mldsa{lvl} sigGenDeterministic message=HEX context=HEX sk=HEX [rnd=HEX]
/// wycheproof_mldsa{lvl} sigGenInternalDeterministic message=HEX sk=HEX externalMu=1 [rnd=HEX]
/// wycheproof_mldsa{lvl} sigVer message=HEX context=HEX signature=HEX pk=HEX
/// wycheproof_mldsa{lvl} pkFromSk sk=HEX
/// ```
///
/// An argument that does not decode, such as a key of the wrong length or a
/// context string that is too long, gives `decode_error=1`.
#[macro_export]
macro_rules! wycheproof_main {
    ($level:ident) => {
        use std::process::ExitCode;

        #[allow(unused_imports)]
        use $crate::mldsa_native::$level::{self as dsa, PublicKey, SecretKey, Signature};
        #[allow(unused_imports)]
        use $crate::mldsa_native::Error;
        #[allow(unused_imports)]
        use $crate::{decode_array, decode_hex, print_hex};

        const USAGE: &str = concat!(
            "Usage:\n",
            "  wycheproof_",
            stringify!($level),
            " --info\n",
            "  wycheproof_",
            stringify!($level),
            " sigGenSeedDeterministic seed=HEX message=HEX context=HEX externalMu=0/1 [rnd=HEX]\n",
            "  wycheproof_",
            stringify!($level),
            " sigGenDeterministic message=HEX context=HEX sk=HEX [rnd=HEX]\n",
            "  wycheproof_",
            stringify!($level),
            " sigGenInternalDeterministic message=HEX sk=HEX externalMu=1 [rnd=HEX]\n",
            "  wycheproof_",
            stringify!($level),
            " sigVer message=HEX context=HEX signature=HEX pk=HEX\n",
            "  wycheproof_",
            stringify!($level),
            " pkFromSk sk=HEX"
        );

        fn main() -> ExitCode {
            let args: Vec<String> = std::env::args().skip(1).collect();
            let args: Vec<&str> = args.iter().map(String::as_str).collect();
            let result: Result<(), String> = match args.as_slice() {
                ["--info"] => {
                    info();
                    Ok(())
                }
                #[cfg(all(feature = "keygen", feature = "sign"))]
                ["sigGenSeedDeterministic", seed, message, context, external_mu, rnd @ ..]
                    if rnd.len() <= 1 =>
                {
                    let key = || expand_seed(seed);
                    match *external_mu {
                        "externalMu=0" => sig_gen(message, context, key, rnd),
                        "externalMu=1" => sig_gen_mu(message, key, rnd),
                        _ => Err(USAGE.into()),
                    }
                }
                #[cfg(feature = "sign")]
                ["sigGenDeterministic", message, context, sk, rnd @ ..] if rnd.len() <= 1 => {
                    sig_gen(message, context, || import_secret_key(sk), rnd)
                }
                #[cfg(feature = "sign")]
                ["sigGenInternalDeterministic", mu, sk, "externalMu=1", rnd @ ..]
                    if rnd.len() <= 1 =>
                {
                    sig_gen_mu(mu, || import_secret_key(sk), rnd)
                }
                #[cfg(feature = "verify")]
                ["sigVer", message, context, signature, pk] => {
                    sig_ver(message, context, signature, pk)
                }
                #[cfg(feature = "keygen")]
                ["pkFromSk", sk] => pk_from_sk(sk),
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

        /// Prints the modes of this build, for the client to select the test
        /// files.
        fn info() {
            #[cfg(feature = "keygen")]
            {
                println!("keyGen");
                println!("pkFromSk");
            }
            #[cfg(feature = "sign")]
            println!("sigGen");
            #[cfg(feature = "verify")]
            println!("sigVer");
        }

        #[allow(dead_code)]
        fn decode_error() -> Result<(), String> {
            println!("decode_error=1");
            Ok(())
        }

        #[allow(dead_code)]
        fn import_secret_key(sk: &str) -> Option<SecretKey> {
            let mut secret_key = SecretKey::uninit();
            secret_key.import(&decode_hex("sk", sk)?).ok()?;
            Some(secret_key)
        }

        #[cfg(all(feature = "keygen", feature = "sign"))]
        fn expand_seed(seed: &str) -> Option<SecretKey> {
            let mut secret_key = SecretKey::uninit();
            dsa::keypair_derand(
                &decode_array("seed", seed)?,
                &mut PublicKey::uninit(),
                &mut secret_key,
            )
            .expect("key generation");
            Some(secret_key)
        }

        /// The optional randomness of the signature, all zeros if it is
        /// missing.
        #[cfg(feature = "sign")]
        fn randomness(rnd: &[&str]) -> Option<[u8; dsa::RND_BYTES]> {
            match rnd {
                [rnd] => decode_array("rnd", rnd),
                _ => Some([0; dsa::RND_BYTES]),
            }
        }

        #[cfg(feature = "sign")]
        fn sig_gen(
            message: &str,
            context: &str,
            key: impl Fn() -> Option<SecretKey>,
            rnd: &[&str],
        ) -> Result<(), String> {
            let (Some(message), Some(context), Some(secret_key), Some(rnd)) = (
                decode_hex("message", message),
                decode_hex("context", context),
                key(),
                randomness(rnd),
            ) else {
                return decode_error();
            };
            let mut signature = Signature::uninit();
            match dsa::sign_derand(&secret_key, &message, &context, &rnd, &mut signature) {
                Ok(()) => print_hex("signature", signature.as_bytes()),
                Err(Error::InvalidContext) => return decode_error(),
                Err(error) => return Err(error.to_string()),
            }
            Ok(())
        }

        #[cfg(feature = "sign")]
        fn sig_gen_mu(
            mu: &str,
            key: impl Fn() -> Option<SecretKey>,
            rnd: &[&str],
        ) -> Result<(), String> {
            let (Some(mu), Some(secret_key), Some(rnd)) =
                (decode_array("message", mu), key(), randomness(rnd))
            else {
                return decode_error();
            };
            let mut signature = Signature::uninit();
            dsa::sign_mu_derand(&secret_key, &mu, &rnd, &mut signature)
                .map_err(|error| error.to_string())?;
            print_hex("signature", signature.as_bytes());
            Ok(())
        }

        #[cfg(feature = "verify")]
        fn sig_ver(message: &str, context: &str, signature: &str, pk: &str) -> Result<(), String> {
            let mut public_key = PublicKey::uninit();
            let imported =
                decode_hex("pk", pk).is_some_and(|bytes| public_key.import(&bytes).is_ok());
            let (true, Some(message), Some(context), Some(signature)) = (
                imported,
                decode_hex("message", message),
                decode_hex("context", context),
                decode_hex("signature", signature)
                    .and_then(|bytes| Signature::try_from(bytes.as_slice()).ok()),
            ) else {
                return decode_error();
            };
            match dsa::verify(&public_key, &message, &context, &signature) {
                Ok(()) => println!("valid=1"),
                // A rejected signature is a test result; any other error fails.
                Err(Error::InvalidSignature) => println!("valid=0"),
                Err(Error::InvalidContext) => return decode_error(),
                Err(error) => return Err(error.to_string()),
            }
            Ok(())
        }

        #[cfg(feature = "keygen")]
        fn pk_from_sk(sk: &str) -> Result<(), String> {
            let Some(secret_key) = import_secret_key(sk) else {
                return decode_error();
            };
            let mut public_key = PublicKey::uninit();
            dsa::public_key_from_secret_key(&secret_key, &mut public_key)
                .map_err(|error| error.to_string())?;
            let mut pk = [0; dsa::PUBLIC_KEY_BYTES];
            public_key
                .export(&mut pk)
                .map_err(|error| error.to_string())?;
            print_hex("pk", &pk);
            Ok(())
        }
    };
}
