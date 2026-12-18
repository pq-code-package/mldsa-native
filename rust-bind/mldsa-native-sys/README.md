[//]: # (SPDX-License-Identifier: CC-BY-4.0)

# mldsa-native-sys

Raw Rust bindings to the deterministic C API of
[mldsa-native](https://github.com/pq-code-package/mldsa-native). The crate
contains the C sources and builds them.

Most applications should use the safe
[`mldsa-native`](https://crates.io/crates/mldsa-native) crate, whose README
lists the features and how to choose them.

## Configuration

| Setting | Effect |
| --- | --- |
| Features `mldsa44`, `mldsa65`, `mldsa87` | Parameter sets to build (default: all three) |
| Features `keygen`, `sign`, `verify` | Operations to build (default: all three) |
| `--cfg mldsa_native_no_asm` | No inline assembly in the C code |
| `--cfg mldsa_native_reduce_ram` | Sets `MLD_CONFIG_REDUCE_RAM` |
| `--cfg mldsa_native_serial_fips202` | Sets `MLD_CONFIG_SERIAL_FIPS202_ONLY` |

The build fails without at least one parameter set and one operation. The
`--cfg` options come from `RUSTFLAGS` or `.cargo/config.toml`, so only the
final build sets them. Any other `--cfg mldsa_native_*` option fails the
build. The C compiler and its flags follow `CC`, `CFLAGS` and the other
environment variables of the `cc` crate.

## Build details

The crate builds mldsa-native's portable C, without its native backends, and
matches the C flags to the Rust target:

| Target | C flags |
| --- | --- |
| AArch64 without `neon` | `-mgeneral-regs-only` |
| AArch64 with `+strict-align`, e.g. `aarch64-unknown-none` | `-mstrict-align` |
| 32-bit Arm bare-metal and NuttX | `-mfloat-abi=soft` (`eabi`) or `-mfloat-abi=hard` (`eabihf`) |
| 32-bit Arm bare-metal and NuttX on Armv4T, v5TE, v6, v6-M, v7-A and v8-M Baseline | `-mno-unaligned-access` |
| Some built-in RISC-V targets, e.g. `riscv64gc-unknown-none-elf` | `-mabi`, and `-march` for single-float targets |
| Linux, Android and FreeBSD, where GCC and clang implement it | `-fstack-clash-protection` |
| x86 bare-metal and UEFI, e.g. `x86_64-unknown-none` | Not supported; the build fails |

For a custom RISC-V target, you may need to set the C flags to match its
Rust target specification. For example, a target `riscv64gc-my-board` with
`llvm-abiname` set to `lp64` can use
`CFLAGS_riscv64gc_my_board="-march=rv64gc -mabi=lp64"`.

The symbols carry the semver-compatible part of the crate version, for
example `mldsa_native_rs_0_1_mldsa65_keypair_internal`, so two incompatible
releases can be linked into one program.

## License

Apache-2.0 OR ISC OR MIT.
