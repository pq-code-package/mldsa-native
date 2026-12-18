// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! Checks each parameter set against the test vectors of the mldsa-native C
//! tests on the bare-metal QEMU `virt` machine. The startup code of the C
//! bare-metal platform, `test/baremetal/platform/aarch64-virt/` of the
//! mldsa-native repository, calls `main`; a failed check panics, and the
//! panic handler exits QEMU with status 1 through semihosting.
//!
//! On aarch64-unknown-none-softfloat, `main` first turns off the FP and
//! SIMD registers, so that any FP or SIMD instruction in the Rust or C code
//! traps and fails the test.
//!
//! On other targets, this is a stub, so that workspace-wide builds and
//! lints work on the host.

#![cfg_attr(all(target_arch = "aarch64", target_os = "none"), no_std, no_main)]

#[cfg(all(target_arch = "aarch64", target_os = "none"))]
mod baremetal {
    use core::ffi::{c_char, c_int};
    use core::fmt::{self, Write};

    #[allow(dead_code)]
    mod test_vectors {
        include!("../../../mldsa-native/tests/data/test_vectors.rs");
    }

    // From semihosting.c of the C bare-metal platform.
    extern "C" {
        fn _write(fd: c_int, buf: *const c_char, len: c_int) -> c_int;
        fn exit(status: c_int) -> !;
    }

    /// The semihosting console.
    struct Console;

    impl Write for Console {
        fn write_str(&mut self, text: &str) -> fmt::Result {
            for chunk in text.as_bytes().chunks(4096) {
                // SAFETY: `chunk` is valid for `chunk.len()` bytes, which
                // fit in a `c_int`.
                unsafe { _write(2, chunk.as_ptr().cast(), chunk.len() as c_int) };
            }
            Ok(())
        }
    }

    #[panic_handler]
    fn panic(info: &core::panic::PanicInfo<'_>) -> ! {
        let _ = writeln!(Console, "FAIL: {info}");
        // SAFETY: `exit` stops QEMU.
        unsafe { exit(1) }
    }

    /// Makes every FP and SIMD instruction trap, from EL1 and EL0.
    #[cfg(not(target_feature = "neon"))]
    fn disable_fp() {
        // SAFETY: clearing CPACR_EL1, and with it FPEN, changes nothing but
        // whether FP and SIMD instructions trap.
        unsafe { core::arch::asm!("msr cpacr_el1, xzr", "isb", options(nostack)) };
    }

    #[cfg(target_feature = "neon")]
    fn disable_fp() {}

    macro_rules! check_level {
        ($level:ident) => {{
            use mldsa_native::$level;
            use test_vectors::$level as expected;

            // Place the randomness, message representative and signature at
            // odd addresses.
            #[repr(C, align(16))]
            struct Values {
                _pad: u8,
                rnd: [u8; $level::RND_BYTES],
                mu: [u8; $level::MU_BYTES],
                signature: $level::Signature,
            }
            let mut values = Values {
                _pad: 0,
                rnd: test_vectors::RND,
                mu: test_vectors::MU,
                signature: $level::Signature::uninit(),
            };
            for address in [
                values.rnd.as_ptr(),
                values.mu.as_ptr(),
                values.signature.as_bytes().as_ptr(),
            ] {
                assert_eq!(address as usize % 2, 1);
            }
            // An odd array stride puts the two byte fields at opposite
            // parities regardless of the offset of the field in the key.
            assert_eq!(size_of::<$level::PublicKey>() % 2, 1);
            assert_eq!(size_of::<$level::SecretKey>() % 2, 1);
            let mut public_keys = [const { $level::PublicKey::uninit() }; 2];
            let mut secret_keys = [const { $level::SecretKey::uninit() }; 2];
            let (msg, ctx) = (test_vectors::MSG, test_vectors::CTX);
            for (public_key, secret_key) in public_keys.iter_mut().zip(&mut secret_keys) {
                $level::keypair_derand(&values.rnd, public_key, secret_key).unwrap();
                let mut pk = [0; $level::PUBLIC_KEY_BYTES];
                public_key.export(&mut pk).unwrap();
                assert_eq!(pk, expected::PK);
                let mut sk = [0; $level::SECRET_KEY_BYTES];
                secret_key.export(&mut sk).unwrap();
                assert_eq!(sk, expected::SK);

                *public_key = $level::PublicKey::uninit();
                $level::public_key_from_secret_key(secret_key, public_key).unwrap();
                public_key.export(&mut pk).unwrap();
                assert_eq!(pk, expected::PK);

                $level::sign_derand(secret_key, msg, ctx, &values.rnd, &mut values.signature)
                    .unwrap();
                assert_eq!(values.signature.as_bytes(), &expected::SIG);
                $level::verify(public_key, msg, ctx, &values.signature).unwrap();

                $level::sign_mu_derand(secret_key, &values.mu, &values.rnd, &mut values.signature)
                    .unwrap();
                assert_eq!(values.signature.as_bytes(), &expected::SIG_EXTMU);
                $level::verify_mu(public_key, &values.mu, &values.signature).unwrap();
            }

            // A modified signature is rejected.
            let mut modified = expected::SIG;
            modified[0] ^= 1;
            let modified = $level::Signature::from_bytes(modified);
            assert_eq!(
                $level::verify(&public_keys[0], msg, ctx, &modified),
                Err(mldsa_native::Error::InvalidSignature)
            );

            let _ = writeln!(Console, "{}: OK", stringify!($level));
        }};
    }

    #[no_mangle]
    extern "C" fn main(_argc: c_int, _argv: *const *const c_char) -> c_int {
        disable_fp();
        check_level!(mldsa44);
        check_level!(mldsa65);
        check_level!(mldsa87);
        let _ = writeln!(Console, "All good!");
        0
    }
}

#[cfg(not(all(target_arch = "aarch64", target_os = "none")))]
fn main() {
    eprintln!("baremetal-mldsa runs only on aarch64-unknown-none-softfloat, in QEMU");
    std::process::exit(1);
}
