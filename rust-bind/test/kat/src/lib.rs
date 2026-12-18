// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

//! The KAT binaries of the Rust bindings, one per parameter set.
//!
//! Each prints the same bytes as `test/src/gen_KAT.c` of the mldsa-native
//! repository for its parameter set. The SHA-256 of that output is
//! `kat-sha256` in `META.yml` there, which `META.py` there checks. Both are
//! symlinked in `rust-bind/`; from there:
//!
//! ```text
//! target/debug/gen_kat_mldsa44 | python3 META.py --scheme 512
//! ```
//!
//! `gen_KAT.c` draws its coins from SHAKE256, through mldsa-native's
//! internal FIPS-202 code. The bindings do not expose that code, so this
//! crate has its own SHAKE256, which the check of the output also checks.

pub use mldsa_native;

use std::io::Write;

/// The longest message, as `MAXMLEN` in `gen_KAT.c`. `kat-sha256` depends on
/// it.
pub const MAXMLEN: usize = 2048;

/// The round constants of Keccak-f[1600].
const ROUND_CONSTANTS: [u64; 24] = [
    0x0000_0000_0000_0001,
    0x0000_0000_0000_8082,
    0x8000_0000_0000_808a,
    0x8000_0000_8000_8000,
    0x0000_0000_0000_808b,
    0x0000_0000_8000_0001,
    0x8000_0000_8000_8081,
    0x8000_0000_0000_8009,
    0x0000_0000_0000_008a,
    0x0000_0000_0000_0088,
    0x0000_0000_8000_8009,
    0x0000_0000_8000_000a,
    0x0000_0000_8000_808b,
    0x8000_0000_0000_008b,
    0x8000_0000_0000_8089,
    0x8000_0000_0000_8003,
    0x8000_0000_0000_8002,
    0x8000_0000_0000_0080,
    0x0000_0000_0000_800a,
    0x8000_0000_8000_000a,
    0x8000_0000_8000_8081,
    0x8000_0000_0000_8080,
    0x0000_0000_8000_0001,
    0x8000_0000_8000_8008,
];

/// The rotation offsets of the rho step, in the order of the pi step.
const RHO: [u32; 24] = [
    1, 3, 6, 10, 15, 21, 28, 36, 45, 55, 2, 14, 27, 41, 56, 8, 25, 43, 62, 18, 39, 61, 20, 44,
];

/// The lanes visited by the pi step, starting from lane 1.
const PI: [usize; 24] = [
    10, 7, 11, 17, 18, 3, 5, 16, 8, 21, 24, 4, 15, 23, 19, 13, 12, 2, 20, 14, 22, 9, 6, 1,
];

/// Keccak-f[1600] of FIPS 202, on 25 lanes in the order x + 5y.
fn keccak_f1600(state: &mut [u64; 25]) {
    for round_constant in ROUND_CONSTANTS {
        // theta
        let mut column = [0u64; 5];
        for x in 0..5 {
            column[x] = state[x] ^ state[x + 5] ^ state[x + 10] ^ state[x + 15] ^ state[x + 20];
        }
        for x in 0..5 {
            let d = column[(x + 4) % 5] ^ column[(x + 1) % 5].rotate_left(1);
            for y in 0..5 {
                state[x + 5 * y] ^= d;
            }
        }
        // rho and pi
        let mut lane = state[1];
        for (&target, &rotation) in PI.iter().zip(&RHO) {
            let next = state[target];
            state[target] = lane.rotate_left(rotation);
            lane = next;
        }
        // chi
        for y in 0..5 {
            let row: [u64; 5] = state[5 * y..5 * y + 5].try_into().unwrap();
            for x in 0..5 {
                state[x + 5 * y] = row[x] ^ (!row[(x + 1) % 5] & row[(x + 2) % 5]);
            }
        }
        // iota
        state[0] ^= round_constant;
    }
}

/// SHAKE256 of FIPS 202: fills `output` from `input`.
pub fn shake256(output: &mut [u8], input: &[u8]) {
    const RATE: usize = 136;
    fn xor_byte(state: &mut [u64; 25], position: usize, byte: u8) {
        state[position / 8] ^= u64::from(byte) << (8 * (position % 8));
    }

    let mut state = [0u64; 25];
    let mut blocks = input.chunks_exact(RATE);
    for block in &mut blocks {
        for (position, &byte) in block.iter().enumerate() {
            xor_byte(&mut state, position, byte);
        }
        keccak_f1600(&mut state);
    }
    let last = blocks.remainder();
    for (position, &byte) in last.iter().enumerate() {
        xor_byte(&mut state, position, byte);
    }
    // The SHAKE domain separation bits 1111 and the padding 10*1.
    xor_byte(&mut state, last.len(), 0x1f);
    xor_byte(&mut state, RATE - 1, 0x80);

    for block in output.chunks_mut(RATE) {
        keccak_f1600(&mut state);
        for (position, byte) in block.iter_mut().enumerate() {
            *byte = (state[position / 8] >> (8 * (position % 8))) as u8;
        }
    }
}

/// Prints `bytes` as a line of lower-case hex digits, as `print_hex` in
/// `gen_KAT.c`.
pub fn print_hex(out: &mut impl Write, bytes: &[u8]) {
    for byte in bytes {
        write!(out, "{byte:02x}").unwrap();
    }
    writeln!(out).unwrap();
}

/// Defines `main` of the KAT binary for `$level`, a parameter-set module of
/// `mldsa_native`. Without all three operations, it prints `SKIPPED`, as
/// `gen_KAT.c` does, which `META.py` reports as skipped.
#[macro_export]
macro_rules! kat_main {
    ($level:ident) => {
        #[cfg(all(feature = "keygen", feature = "sign", feature = "verify"))]
        fn main() {
            use $crate::mldsa_native::$level as dsa;
            use $crate::{print_hex, shake256, MAXMLEN};

            const COINS_BYTES: usize = dsa::SEED_BYTES + dsa::RND_BYTES + MAXMLEN;

            let seed: [u8; 64] = core::array::from_fn(|i| 32 + i as u8);
            let mut coins = [0u8; COINS_BYTES];
            shake256(&mut coins, &seed);

            let mut out = std::io::BufWriter::new(std::io::stdout().lock());
            let mut message_len = 0;
            while message_len < MAXMLEN {
                let mut next_coins = [0u8; COINS_BYTES];
                shake256(&mut next_coins, &coins);
                coins = next_coins;
                let (seed, rest) = coins.split_at(dsa::SEED_BYTES);
                let (rnd, message) = rest.split_at(dsa::RND_BYTES);
                let message = &message[..message_len];

                let mut public_key = dsa::PublicKey::uninit();
                let mut secret_key = dsa::SecretKey::uninit();
                dsa::keypair_derand(seed.try_into().unwrap(), &mut public_key, &mut secret_key)
                    .unwrap();
                let mut pk = [0; dsa::PUBLIC_KEY_BYTES];
                public_key.export(&mut pk).unwrap();
                print_hex(&mut out, &pk);
                let mut sk = [0; dsa::SECRET_KEY_BYTES];
                secret_key.export(&mut sk).unwrap();
                print_hex(&mut out, &sk);

                let mut signature = dsa::Signature::uninit();
                dsa::sign_derand(
                    &secret_key,
                    message,
                    &[],
                    rnd.try_into().unwrap(),
                    &mut signature,
                )
                .unwrap();
                print_hex(&mut out, signature.as_bytes());

                dsa::verify(&public_key, message, &[], &signature).unwrap();

                message_len = if message_len == 0 {
                    1
                } else {
                    message_len << 2
                };
            }
        }

        #[cfg(not(all(feature = "keygen", feature = "sign", feature = "verify")))]
        fn main() {
            println!("SKIPPED (KAT requires full API)");
        }
    };
}
