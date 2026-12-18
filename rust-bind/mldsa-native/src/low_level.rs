// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! Safe low-level bindings: one function per operation, taking references
//! and returning the raw mldsa-native result code.
//!
//! The CBMC contracts of the C functions in `mldsa/src/sign.h` of the
//! mldsa-native repository require each array argument to be valid for the
//! size of its parameter and to be disjoint from the other arrays. A
//! reference to an array of that size, or a slice and its length, gives the
//! first. Rust's borrow rules keep a `&mut` apart from every other reference,
//! but two `&` may overlap. Overlapping inputs are safe to the best of our
//! knowledge, but the CBMC proofs do not cover them, so where C reads several
//! arrays, all but one are passed as local copies, to stay within the
//! contract.
//!
//! The contracts also bound each length to `MLD_MAX_BUFFER_SIZE`, which is
//! `SIZE_MAX >> 12`: about 1 MiB on 32-bit and 15 bytes on 16-bit targets. The
//! latter is impractical, so the proofs effectively do not cover 16-bit
//! targets. The crate does not enforce this bound.

// TODO: Relax the length bound of the CBMC contracts.
// TODO: Pass read-only inputs without copies once the CBMC contracts allow
// them to overlap.

/// The longest context string of ML-DSA, whose length must fit in one byte.
#[cfg(any(feature = "sign", feature = "verify"))]
const MAX_CONTEXT_BYTES: usize = 255;

macro_rules! define_low_level {
    ($module:ident) => {
        pub(crate) mod $module {
            use core::ffi::c_int;
            use core::ptr;
            #[allow(unused_imports)]
            use mldsa_native_sys::$module::{
                MU_BYTES, PUBLIC_KEY_BYTES, RND_BYTES, SECRET_KEY_BYTES, SEED_BYTES,
                SIGNATURE_BYTES,
            };
            #[cfg(feature = "sign")]
            use zeroize::Zeroize;
            #[cfg(any(feature = "sign", feature = "verify"))]
            use {super::MAX_CONTEXT_BYTES, mldsa_native_sys::MLD_ERR_INVALID_ARG};

            /// `mld_sign_keypair_internal`.
            #[cfg(feature = "keygen")]
            pub(crate) fn keypair(
                pk: &mut [u8; PUBLIC_KEY_BYTES],
                sk: &mut [u8; SECRET_KEY_BYTES],
                seed: &[u8; SEED_BYTES],
            ) -> c_int {
                // SAFETY: each argument is an array of the size C expects. `pk`
                // and `sk` are mutable borrows, so no two arrays overlap.
                unsafe {
                    mldsa_native_sys::$module::keypair_internal(
                        ptr::from_mut(pk),
                        ptr::from_mut(sk),
                        ptr::from_ref(seed),
                    )
                }
            }

            /// `mld_sign_pk_from_sk`.
            #[cfg(feature = "keygen")]
            pub(crate) fn pk_from_sk(
                pk: &mut [u8; PUBLIC_KEY_BYTES],
                sk: &[u8; SECRET_KEY_BYTES],
            ) -> c_int {
                // SAFETY: each argument is an array of the size C expects. `pk`
                // is a mutable borrow, so the arrays do not overlap.
                unsafe {
                    mldsa_native_sys::$module::pk_from_sk(ptr::from_mut(pk), ptr::from_ref(sk))
                }
            }

            /// `mld_sign_signature_internal` on a message and its context
            /// string, as `mld_sign_signature` calls it.
            #[cfg(feature = "sign")]
            pub(crate) fn sign(
                sig: &mut [u8; SIGNATURE_BYTES],
                msg: &[u8],
                ctx: &[u8],
                rnd: &[u8; RND_BYTES],
                sk: &[u8; SECRET_KEY_BYTES],
            ) -> c_int {
                let Ok(ctxlen) = u8::try_from(ctx.len()) else {
                    return MLD_ERR_INVALID_ARG;
                };
                // The prefix of FIPS 204, Algorithm 2, line 10.
                let mut prefix = [0; 2 + MAX_CONTEXT_BYTES];
                prefix[1] = ctxlen;
                prefix[2..2 + ctx.len()].copy_from_slice(ctx);
                let mut rnd = *rnd;
                let mut sk = *sk;
                // SAFETY: each array argument has the size C expects, and each
                // slice is passed with its length, at most `prefix.len()` for
                // the prefix. `sig` is a mutable borrow. `prefix`, `rnd` and
                // `sk` are separate locals, so all are disjoint from `msg`.
                let result = unsafe {
                    mldsa_native_sys::$module::signature_internal(
                        ptr::from_mut(sig),
                        msg.as_ptr(),
                        msg.len(),
                        prefix.as_ptr(),
                        2 + ctx.len(),
                        ptr::from_ref(&rnd),
                        ptr::from_ref(&sk),
                        0,
                    )
                };
                prefix.zeroize();
                rnd.zeroize();
                sk.zeroize();
                result
            }

            /// `mld_sign_signature_internal` on a message representative, as
            /// `mld_sign_signature_extmu` calls it.
            #[cfg(feature = "sign")]
            pub(crate) fn sign_mu(
                sig: &mut [u8; SIGNATURE_BYTES],
                mu: &[u8; MU_BYTES],
                rnd: &[u8; RND_BYTES],
                sk: &[u8; SECRET_KEY_BYTES],
            ) -> c_int {
                let mut mu = *mu;
                let mut rnd = *rnd;
                // SAFETY: each array argument has the size C expects, and `mu`
                // has MU_BYTES bytes, as C requires for a message
                // representative. `sig` is a mutable borrow, and `mu` and
                // `rnd` are separate locals disjoint from `sk`. C ignores
                // the null prefix.
                let result = unsafe {
                    mldsa_native_sys::$module::signature_internal(
                        ptr::from_mut(sig),
                        mu.as_ptr(),
                        mu.len(),
                        ptr::null(),
                        0,
                        ptr::from_ref(&rnd),
                        ptr::from_ref(sk),
                        1,
                    )
                };
                mu.zeroize();
                rnd.zeroize();
                result
            }

            /// `mld_sign_verify`.
            #[cfg(feature = "verify")]
            pub(crate) fn verify(
                sig: &[u8; SIGNATURE_BYTES],
                msg: &[u8],
                ctx: &[u8],
                pk: &[u8; PUBLIC_KEY_BYTES],
            ) -> c_int {
                if ctx.len() > MAX_CONTEXT_BYTES {
                    return MLD_ERR_INVALID_ARG;
                }
                let mut context = [0; MAX_CONTEXT_BYTES];
                context[..ctx.len()].copy_from_slice(ctx);
                let sig = *sig;
                let pk = *pk;
                // SAFETY: each array argument has the size C expects, and each
                // slice is passed with its length, at most `context.len()` for
                // the context. `sig`, `context` and `pk` are separate locals
                // disjoint from `msg`.
                unsafe {
                    mldsa_native_sys::$module::verify(
                        ptr::from_ref(&sig),
                        msg.as_ptr(),
                        msg.len(),
                        context.as_ptr(),
                        ctx.len(),
                        ptr::from_ref(&pk),
                    )
                }
            }

            /// `mld_sign_verify_extmu`.
            #[cfg(feature = "verify")]
            pub(crate) fn verify_mu(
                sig: &[u8; SIGNATURE_BYTES],
                mu: &[u8; MU_BYTES],
                pk: &[u8; PUBLIC_KEY_BYTES],
            ) -> c_int {
                let mu = *mu;
                let pk = *pk;
                // SAFETY: each array has the size C expects. `mu` and `pk` are
                // separate locals disjoint from `sig`.
                unsafe {
                    mldsa_native_sys::$module::verify_extmu(
                        ptr::from_ref(sig),
                        ptr::from_ref(&mu),
                        ptr::from_ref(&pk),
                    )
                }
            }
        }
    };
}

#[cfg(feature = "mldsa44")]
define_low_level!(mldsa44);
#[cfg(feature = "mldsa65")]
define_low_level!(mldsa65);
#[cfg(feature = "mldsa87")]
define_low_level!(mldsa87);
