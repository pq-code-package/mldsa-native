[//]: # (SPDX-License-Identifier: CC-BY-4.0)
[//]: # (This file is auto-generated from BIBLIOGRAPHY.yml)
[//]: # (Do not modify it directly)

# Bibliography

This file lists the citations made throughout the mldsa-native 
source code and documentation.

### `AAPCS32`

* Procedure Call Standard for the Arm Architecture (AAPCS32)
* Author(s):
  - Arm Limited
* URL: https://github.com/ARM-software/abi-aa/blob/main/aapcs32/aapcs32.rst
* Referenced from:
  - [test/abicheck/README.md](test/abicheck/README.md)
  - [test/abicheck/armv81m/abicheck_armv81m.c](test/abicheck/armv81m/abicheck_armv81m.c)

### `AAPCS64`

* Procedure Call Standard for the Arm 64-bit Architecture (AAPCS64)
* Author(s):
  - Arm Limited
* URL: https://github.com/ARM-software/abi-aa/blob/main/aapcs64/aapcs64.rst
* Referenced from:
  - [test/abicheck/README.md](test/abicheck/README.md)
  - [test/abicheck/aarch64/abicheck_aarch64.c](test/abicheck/aarch64/abicheck_aarch64.c)

### `ACVP`

* Automated Cryptographic Validation Protocol (ACVP) Server
* Author(s):
  - National Institute of Standards and Technology
* URL: https://github.com/usnistgov/ACVP-Server
* Referenced from:
  - [README.md](README.md)

### `AVX2_NTT`

* Faster AVX2 optimized NTT multiplication for Ring-LWE lattice cryptography.
* Author(s):
  - Gregor Seiler
* URL: https://eprint.iacr.org/2018/039
* Referenced from:
  - [dev/x86_64/src/mldsa_small_intt_avx2_asm.S](dev/x86_64/src/mldsa_small_intt_avx2_asm.S)
  - [dev/x86_64/src/mldsa_small_ntt_avx2_asm.S](dev/x86_64/src/mldsa_small_ntt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_small_intt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_small_intt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_small_ntt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_small_ntt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_small_intt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_small_intt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_small_ntt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_small_ntt_avx2_asm.S)

### `ArmARMv8M`

* Armv8-M Architecture Reference Manual (DDI 0553)
* Author(s):
  - Arm Limited
* URL: https://developer.arm.com/documentation/ddi0553/latest/
* Referenced from:
  - [test/abicheck/README.md](test/abicheck/README.md)
  - [test/abicheck/armv81m/abicheck_armv81m.c](test/abicheck/armv81m/abicheck_armv81m.c)

### `AutoCorrode`

* AutoCorrode software verification framework for Isabelle/HOL
* Author(s):
  - Hanno Becker
  - Nathan Chong
  - Robert Dockins
  - Jim Grundy
  - Jason Z. S. Hu
  - Ike Mulder
  - Dominic P. Mulligan
  - Paul Mure
  - Lawrence C. Paulson
  - Konrad Slind
* URL: https://github.com/awslabs/autocorrode
* Referenced from:
  - [proofs/isabelle/neon_ntt/README.md](proofs/isabelle/neon_ntt/README.md)

### `DilithiumMemory`

* Dilithium for Memory Constrained Devices
* Author(s):
  - Joppe W. Bos
  - Joost Renes
  - Amber Sprenkels
* URL: https://eprint.iacr.org/2022/323
* Referenced from:
  - [mldsa/src/sign.c](mldsa/src/sign.c)

### `FIPS140_3_IG`

* Implementation Guidance for FIPS 140-3 and the Cryptographic Module Validation Program
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/projects/cryptographic-module-validation-program/fips-140-3-ig-announcements
* Referenced from:
  - [examples/basic_deterministic/mldsa_native/mldsa_native_config.h](examples/basic_deterministic/mldsa_native/mldsa_native_config.h)
  - [examples/basic_lowram/mldsa_native/mldsa_native_config.h](examples/basic_lowram/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h)
  - [examples/context_parameter/mldsa_native/mldsa_native_config.h](examples/context_parameter/mldsa_native/mldsa_native_config.h)
  - [examples/custom_backend/mldsa_native/mldsa_native_config.h](examples/custom_backend/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build/mldsa_native/mldsa_native_config.h](examples/monolithic_build/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build/mldsa_native/mldsa_native_config.h](examples/multilevel_build/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build_native/mldsa_native/mldsa_native_config.h](examples/multilevel_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/restartable_sign/mldsa_native/mldsa_native_config.h](examples/restartable_sign/mldsa_native/mldsa_native_config.h)
  - [integration/liboqs/config_aarch64.h](integration/liboqs/config_aarch64.h)
  - [integration/liboqs/config_c.h](integration/liboqs/config_c.h)
  - [integration/liboqs/config_x86_64.h](integration/liboqs/config_x86_64.h)
  - [mldsa/mldsa_native_config.h](mldsa/mldsa_native_config.h)
  - [mldsa/src/sign.c](mldsa/src/sign.c)
  - [proofs/cbmc/mldsa_native_config_cbmc.h](proofs/cbmc/mldsa_native_config_cbmc.h)
  - [test/configs/break_pct_config.h](test/configs/break_pct_config.h)
  - [test/configs/custom_heap_alloc_config.h](test/configs/custom_heap_alloc_config.h)
  - [test/configs/custom_memcpy_config.h](test/configs/custom_memcpy_config.h)
  - [test/configs/custom_memset_config.h](test/configs/custom_memset_config.h)
  - [test/configs/custom_native_capability_config_0.h](test/configs/custom_native_capability_config_0.h)
  - [test/configs/custom_native_capability_config_1.h](test/configs/custom_native_capability_config_1.h)
  - [test/configs/custom_native_capability_config_CPUID.h](test/configs/custom_native_capability_config_CPUID.h)
  - [test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h](test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h)
  - [test/configs/custom_randombytes_config.h](test/configs/custom_randombytes_config.h)
  - [test/configs/custom_stdlib_config.h](test/configs/custom_stdlib_config.h)
  - [test/configs/custom_zeroize_config.h](test/configs/custom_zeroize_config.h)
  - [test/configs/low_signing_bound_config.h](test/configs/low_signing_bound_config.h)
  - [test/configs/no_asm_config.h](test/configs/no_asm_config.h)
  - [test/configs/test_alloc_config.h](test/configs/test_alloc_config.h)
  - [test/configs/test_fips202_fail_config.h](test/configs/test_fips202_fail_config.h)
  - [test/configs/test_sign_hook_config.h](test/configs/test_sign_hook_config.h)

### `FIPS202`

* FIPS202 SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/pubs/fips/202/final
* Referenced from:
  - [FIPS202.md](FIPS202.md)
  - [README.md](README.md)

### `FIPS204`

* FIPS 204 Module-Lattice-Based Digital Signature Standard
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/pubs/fips/204/final
* Referenced from:
  - [README.md](README.md)
  - [examples/basic_deterministic/mldsa_native/mldsa_native_config.h](examples/basic_deterministic/mldsa_native/mldsa_native_config.h)
  - [examples/basic_lowram/mldsa_native/mldsa_native_config.h](examples/basic_lowram/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h)
  - [examples/context_parameter/mldsa_native/mldsa_native_config.h](examples/context_parameter/mldsa_native/mldsa_native_config.h)
  - [examples/custom_backend/mldsa_native/mldsa_native_config.h](examples/custom_backend/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build/mldsa_native/mldsa_native_config.h](examples/monolithic_build/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build/mldsa_native/mldsa_native_config.h](examples/multilevel_build/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build_native/mldsa_native/mldsa_native_config.h](examples/multilevel_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/restartable_sign/mldsa_native/mldsa_native_config.h](examples/restartable_sign/mldsa_native/mldsa_native_config.h)
  - [mldsa/mldsa_native.h](mldsa/mldsa_native.h)
  - [mldsa/mldsa_native_config.h](mldsa/mldsa_native_config.h)
  - [mldsa/src/ct.h](mldsa/src/ct.h)
  - [mldsa/src/fips202/fips202.c](mldsa/src/fips202/fips202.c)
  - [mldsa/src/fips202/fips202x4.c](mldsa/src/fips202/fips202x4.c)
  - [mldsa/src/packing.h](mldsa/src/packing.h)
  - [mldsa/src/poly.c](mldsa/src/poly.c)
  - [mldsa/src/poly.h](mldsa/src/poly.h)
  - [mldsa/src/poly_kl.c](mldsa/src/poly_kl.c)
  - [mldsa/src/poly_kl.h](mldsa/src/poly_kl.h)
  - [mldsa/src/polyvec.h](mldsa/src/polyvec.h)
  - [mldsa/src/polyvec_lazy.c](mldsa/src/polyvec_lazy.c)
  - [mldsa/src/polyvec_lazy.h](mldsa/src/polyvec_lazy.h)
  - [mldsa/src/reduce.h](mldsa/src/reduce.h)
  - [mldsa/src/rounding.h](mldsa/src/rounding.h)
  - [mldsa/src/sign.c](mldsa/src/sign.c)
  - [mldsa/src/sign.h](mldsa/src/sign.h)
  - [proofs/cbmc/mldsa_native_config_cbmc.h](proofs/cbmc/mldsa_native_config_cbmc.h)
  - [test/configs/break_pct_config.h](test/configs/break_pct_config.h)
  - [test/configs/custom_heap_alloc_config.h](test/configs/custom_heap_alloc_config.h)
  - [test/configs/custom_memcpy_config.h](test/configs/custom_memcpy_config.h)
  - [test/configs/custom_memset_config.h](test/configs/custom_memset_config.h)
  - [test/configs/custom_native_capability_config_0.h](test/configs/custom_native_capability_config_0.h)
  - [test/configs/custom_native_capability_config_1.h](test/configs/custom_native_capability_config_1.h)
  - [test/configs/custom_native_capability_config_CPUID.h](test/configs/custom_native_capability_config_CPUID.h)
  - [test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h](test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h)
  - [test/configs/custom_randombytes_config.h](test/configs/custom_randombytes_config.h)
  - [test/configs/custom_stdlib_config.h](test/configs/custom_stdlib_config.h)
  - [test/configs/custom_zeroize_config.h](test/configs/custom_zeroize_config.h)
  - [test/configs/low_signing_bound_config.h](test/configs/low_signing_bound_config.h)
  - [test/configs/no_asm_config.h](test/configs/no_asm_config.h)
  - [test/configs/test_alloc_config.h](test/configs/test_alloc_config.h)
  - [test/configs/test_fips202_fail_config.h](test/configs/test_fips202_fail_config.h)
  - [test/configs/test_sign_hook_config.h](test/configs/test_sign_hook_config.h)
  - [test/src/test_sign_hook.c](test/src/test_sign_hook.c)

### `FIPS204_UPDATES`

* FIPS 204 Potential Updates (Errata)
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/files/pubs/fips/204/final/docs/fips-204-potential-updates.xlsx
* Referenced from:
  - [examples/basic_deterministic/mldsa_native/mldsa_native_config.h](examples/basic_deterministic/mldsa_native/mldsa_native_config.h)
  - [examples/basic_lowram/mldsa_native/mldsa_native_config.h](examples/basic_lowram/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202/mldsa_native/mldsa_native_config.h)
  - [examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h](examples/bring_your_own_fips202_static/mldsa_native/mldsa_native_config.h)
  - [examples/context_parameter/mldsa_native/mldsa_native_config.h](examples/context_parameter/mldsa_native/mldsa_native_config.h)
  - [examples/custom_backend/mldsa_native/mldsa_native_config.h](examples/custom_backend/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build/mldsa_native/mldsa_native_config.h](examples/monolithic_build/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_multilevel_native/mldsa_native/mldsa_native_config.h)
  - [examples/monolithic_build_native/mldsa_native/mldsa_native_config.h](examples/monolithic_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build/mldsa_native/mldsa_native_config.h](examples/multilevel_build/mldsa_native/mldsa_native_config.h)
  - [examples/multilevel_build_native/mldsa_native/mldsa_native_config.h](examples/multilevel_build_native/mldsa_native/mldsa_native_config.h)
  - [examples/restartable_sign/mldsa_native/mldsa_native_config.h](examples/restartable_sign/mldsa_native/mldsa_native_config.h)
  - [mldsa/mldsa_native_config.h](mldsa/mldsa_native_config.h)
  - [mldsa/src/sign.c](mldsa/src/sign.c)
  - [proofs/cbmc/mldsa_native_config_cbmc.h](proofs/cbmc/mldsa_native_config_cbmc.h)
  - [test/configs/break_pct_config.h](test/configs/break_pct_config.h)
  - [test/configs/custom_heap_alloc_config.h](test/configs/custom_heap_alloc_config.h)
  - [test/configs/custom_memcpy_config.h](test/configs/custom_memcpy_config.h)
  - [test/configs/custom_memset_config.h](test/configs/custom_memset_config.h)
  - [test/configs/custom_native_capability_config_0.h](test/configs/custom_native_capability_config_0.h)
  - [test/configs/custom_native_capability_config_1.h](test/configs/custom_native_capability_config_1.h)
  - [test/configs/custom_native_capability_config_CPUID.h](test/configs/custom_native_capability_config_CPUID.h)
  - [test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h](test/configs/custom_native_capability_config_ID_AA64PFR1_EL1.h)
  - [test/configs/custom_randombytes_config.h](test/configs/custom_randombytes_config.h)
  - [test/configs/custom_stdlib_config.h](test/configs/custom_stdlib_config.h)
  - [test/configs/custom_zeroize_config.h](test/configs/custom_zeroize_config.h)
  - [test/configs/low_signing_bound_config.h](test/configs/low_signing_bound_config.h)
  - [test/configs/no_asm_config.h](test/configs/no_asm_config.h)
  - [test/configs/test_alloc_config.h](test/configs/test_alloc_config.h)
  - [test/configs/test_fips202_fail_config.h](test/configs/test_fips202_fail_config.h)
  - [test/configs/test_sign_hook_config.h](test/configs/test_sign_hook_config.h)
  - [test/src/test_sign_hook.c](test/src/test_sign_hook.c)

### `HYBRID`

* Hybrid scalar/vector implementations of Keccak and SPHINCS+ on AArch64
* Author(s):
  - Hanno Becker
  - Matthias J. Kannwischer
* URL: https://eprint.iacr.org/2022/1243
* Referenced from:
  - [dev/fips202/aarch64/auto.h](dev/fips202/aarch64/auto.h)
  - [dev/fips202/aarch64/src/keccak_f1600_x1_v84a_aarch64_asm.S](dev/fips202/aarch64/src/keccak_f1600_x1_v84a_aarch64_asm.S)
  - [dev/fips202/aarch64/src/keccak_f1600_x2_v84a_aarch64_asm.S](dev/fips202/aarch64/src/keccak_f1600_x2_v84a_aarch64_asm.S)
  - [mldsa/src/fips202/native/aarch64/auto.h](mldsa/src/fips202/native/aarch64/auto.h)
  - [mldsa/src/fips202/native/aarch64/src/keccak_f1600_x1_v84a_aarch64_asm.S](mldsa/src/fips202/native/aarch64/src/keccak_f1600_x1_v84a_aarch64_asm.S)
  - [mldsa/src/fips202/native/aarch64/src/keccak_f1600_x2_v84a_aarch64_asm.S](mldsa/src/fips202/native/aarch64/src/keccak_f1600_x2_v84a_aarch64_asm.S)
  - [proofs/hol_light/README.md](proofs/hol_light/README.md)
  - [proofs/hol_light/aarch64/mldsa/keccak_f1600_x1_v84a_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/keccak_f1600_x1_v84a_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/keccak_f1600_x2_v84a_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/keccak_f1600_x2_v84a_aarch64_asm.S)

### `KLS17`

* A Concrete Treatment of Fiat-Shamir Signatures in the Quantum Random-Oracle Model
* Author(s):
  - Eike Kiltz
  - Vadim Lyubashevsky
  - Christian Schaffner
* URL: https://eprint.iacr.org/2017/916
* Referenced from:
  - [mldsa/src/sign.c](mldsa/src/sign.c)

### `KYBER_AVX2`

* CRYSTALS-Kyber optimized AVX2 implementation
* Author(s):
  - Joppe Bos
  - Léo Ducas
  - Eike Kiltz
  - Tancrède Lepoint
  - Vadim Lyubashevsky
  - John Schanck
  - Peter Schwabe
  - Gregor Seiler
  - Damien Stehlé
* URL: https://github.com/pq-crystals/kyber/tree/main/avx2
* Referenced from:
  - [dev/x86_64/src/mldsa_small_intt_avx2_asm.S](dev/x86_64/src/mldsa_small_intt_avx2_asm.S)
  - [dev/x86_64/src/mldsa_small_ntt_avx2_asm.S](dev/x86_64/src/mldsa_small_ntt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_small_intt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_small_intt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_small_ntt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_small_ntt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_small_intt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_small_intt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_small_ntt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_small_ntt_avx2_asm.S)

### `KyberSlash`

* KyberSlash: Exploiting secret-dependent division timings in Kyber implementations
* Author(s):
  - Daniel J. Bernstein
  - Karthikeyan Bhargavan
  - Shivam Bhasin
  - Anupam Chattopadhyay
  - Tee Kiah Chia
  - Matthias J. Kannwischer
  - Franziskus Kiefer
  - Thales Paiva
  - Prasanna Ravi
  - Goutam Tamvada
* URL: https://kyberslash.cr.yp.to/papers.html
* Referenced from:
  - [nix/valgrind/README.md](nix/valgrind/README.md)

### `NIST_FAQ`

* Post-Quantum Cryptography FAQs
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/Projects/post-quantum-cryptography/faqs#Rdc7
* Referenced from:
  - [README.md](README.md)

### `NIST_FIPS204_SEC6`

* FIPS 204 Section 6 Guidance
* Author(s):
  - National Institute of Standards and Technology
* URL: https://csrc.nist.gov/csrc/media/Projects/post-quantum-cryptography/documents/faq/fips204-sec6-03192025.pdf
* Referenced from:
  - [README.md](README.md)

### `NeonNTT`

* Neon NTT: Faster Dilithium, Kyber, and Saber on Cortex-A72 and Apple M1
* Author(s):
  - Hanno Becker
  - Vincent Hwang
  - Matthias J. Kannwischer
  - Bo-Yin Yang
  - Shang-Yi Yang
* URL: https://eprint.iacr.org/2021/986
* Referenced from:
  - [README.md](README.md)
  - [dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S)
  - [dev/aarch64_opt/README.md](dev/aarch64_opt/README.md)
  - [dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S)
  - [proofs/isabelle/neon_ntt/README.md](proofs/isabelle/neon_ntt/README.md)

### `NeonNTT_Autoformalised`

* Neon NTT - (Auto)formalised
* Author(s):
  - Hanno Becker
* URL: https://eprint.iacr.org/2026/1223
* Referenced from:
  - [dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S)
  - [dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S)
  - [dev/riscv32/src/mldsa_intt_rv32im_asm.S](dev/riscv32/src/mldsa_intt_rv32im_asm.S)
  - [dev/riscv32/src/mldsa_intt_rv32im_slowmul_asm.S](dev/riscv32/src/mldsa_intt_rv32im_slowmul_asm.S)
  - [dev/riscv32/src/mldsa_ntt_rv32im_asm.S](dev/riscv32/src/mldsa_ntt_rv32im_asm.S)
  - [dev/riscv32/src/mldsa_ntt_rv32im_asm.i](dev/riscv32/src/mldsa_ntt_rv32im_asm.i)
  - [dev/riscv32/src/mldsa_ntt_rv32im_slowmul_asm.S](dev/riscv32/src/mldsa_ntt_rv32im_slowmul_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S)
  - [mldsa/src/native/rv32im/src/mldsa_intt_rv32im_asm.S](mldsa/src/native/rv32im/src/mldsa_intt_rv32im_asm.S)
  - [mldsa/src/native/rv32im/src/mldsa_intt_rv32im_slowmul_asm.S](mldsa/src/native/rv32im/src/mldsa_intt_rv32im_slowmul_asm.S)
  - [mldsa/src/native/rv32im/src/mldsa_ntt_rv32im_asm.S](mldsa/src/native/rv32im/src/mldsa_ntt_rv32im_asm.S)
  - [mldsa/src/native/rv32im/src/mldsa_ntt_rv32im_slowmul_asm.S](mldsa/src/native/rv32im/src/mldsa_ntt_rv32im_slowmul_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S)
  - [proofs/hol_light/riscv32/mldsa/mldsa_intt_rv32im_asm.S](proofs/hol_light/riscv32/mldsa/mldsa_intt_rv32im_asm.S)
  - [proofs/hol_light/riscv32/mldsa/mldsa_intt_rv32im_slowmul_asm.S](proofs/hol_light/riscv32/mldsa/mldsa_intt_rv32im_slowmul_asm.S)
  - [proofs/hol_light/riscv32/mldsa/mldsa_ntt_rv32im_asm.S](proofs/hol_light/riscv32/mldsa/mldsa_ntt_rv32im_asm.S)
  - [proofs/hol_light/riscv32/mldsa/mldsa_ntt_rv32im_slowmul_asm.S](proofs/hol_light/riscv32/mldsa/mldsa_ntt_rv32im_slowmul_asm.S)
  - [proofs/isabelle/neon_ntt/README.md](proofs/isabelle/neon_ntt/README.md)

### `REF`

* CRYSTALS-Dilithium reference implementation
* Author(s):
  - Shi Bai
  - Léo Ducas
  - Eike Kiltz
  - Tancrède Lepoint
  - Vadim Lyubashevsky
  - Peter Schwabe
  - Gregor Seiler
  - Damien Stehlé
* URL: https://github.com/pq-crystals/dilithium/tree/master/ref
* Referenced from:
  - [README.md](README.md)
  - [mldsa/src/poly.c](mldsa/src/poly.c)
  - [mldsa/src/poly_kl.c](mldsa/src/poly_kl.c)

### `REF_AVX2`

* CRYSTALS-Dilithium optimized AVX2 implementation
* Author(s):
  - Shi Bai
  - Léo Ducas
  - Eike Kiltz
  - Tancrède Lepoint
  - Vadim Lyubashevsky
  - Peter Schwabe
  - Gregor Seiler
  - Damien Stehlé
* URL: https://github.com/pq-crystals/dilithium/tree/master/avx2
* Referenced from:
  - [dev/x86_64/src/mldsa_intt_avx2_asm.S](dev/x86_64/src/mldsa_intt_avx2_asm.S)
  - [dev/x86_64/src/mldsa_ntt_avx2_asm.S](dev/x86_64/src/mldsa_ntt_avx2_asm.S)
  - [dev/x86_64/src/mldsa_nttunpack_avx2_asm.S](dev/x86_64/src/mldsa_nttunpack_avx2_asm.S)
  - [dev/x86_64/src/mldsa_pointwise_acc_l4_avx2_asm.S](dev/x86_64/src/mldsa_pointwise_acc_l4_avx2_asm.S)
  - [dev/x86_64/src/mldsa_pointwise_acc_l5_avx2_asm.S](dev/x86_64/src/mldsa_pointwise_acc_l5_avx2_asm.S)
  - [dev/x86_64/src/mldsa_pointwise_acc_l7_avx2_asm.S](dev/x86_64/src/mldsa_pointwise_acc_l7_avx2_asm.S)
  - [dev/x86_64/src/mldsa_pointwise_avx2_asm.S](dev/x86_64/src/mldsa_pointwise_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_caddq_avx2_asm.S](dev/x86_64/src/mldsa_poly_caddq_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_chknorm_avx2_asm.S](dev/x86_64/src/mldsa_poly_chknorm_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_decompose_32_avx2_asm.S](dev/x86_64/src/mldsa_poly_decompose_32_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_decompose_88_avx2_asm.S](dev/x86_64/src/mldsa_poly_decompose_88_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_use_hint_32_avx2_asm.S](dev/x86_64/src/mldsa_poly_use_hint_32_avx2_asm.S)
  - [dev/x86_64/src/mldsa_poly_use_hint_88_avx2_asm.S](dev/x86_64/src/mldsa_poly_use_hint_88_avx2_asm.S)
  - [dev/x86_64/src/mldsa_polyz_unpack_17_avx2_asm.S](dev/x86_64/src/mldsa_polyz_unpack_17_avx2_asm.S)
  - [dev/x86_64/src/mldsa_polyz_unpack_19_avx2_asm.S](dev/x86_64/src/mldsa_polyz_unpack_19_avx2_asm.S)
  - [dev/x86_64/src/mldsa_rej_uniform_avx2_asm.S](dev/x86_64/src/mldsa_rej_uniform_avx2_asm.S)
  - [dev/x86_64/src/mldsa_rej_uniform_eta2_avx2_asm.S](dev/x86_64/src/mldsa_rej_uniform_eta2_avx2_asm.S)
  - [dev/x86_64/src/mldsa_rej_uniform_eta4_avx2_asm.S](dev/x86_64/src/mldsa_rej_uniform_eta4_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_intt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_intt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_ntt_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_ntt_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_nttunpack_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_nttunpack_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l4_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l4_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l5_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l5_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l7_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_pointwise_acc_l7_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_pointwise_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_pointwise_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_caddq_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_caddq_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_chknorm_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_chknorm_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_decompose_32_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_decompose_32_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_decompose_88_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_decompose_88_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_use_hint_32_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_use_hint_32_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_poly_use_hint_88_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_poly_use_hint_88_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_polyz_unpack_17_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_polyz_unpack_17_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_polyz_unpack_19_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_polyz_unpack_19_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_rej_uniform_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_rej_uniform_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_rej_uniform_eta2_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_rej_uniform_eta2_avx2_asm.S)
  - [mldsa/src/native/x86_64/src/mldsa_rej_uniform_eta4_avx2_asm.S](mldsa/src/native/x86_64/src/mldsa_rej_uniform_eta4_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_intt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_intt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_ntt_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_ntt_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_nttunpack_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_nttunpack_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l4_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l4_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l5_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l5_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l7_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_pointwise_acc_l7_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_pointwise_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_pointwise_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_caddq_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_caddq_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_chknorm_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_chknorm_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_decompose_32_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_decompose_32_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_decompose_88_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_decompose_88_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_use_hint_32_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_use_hint_32_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_poly_use_hint_88_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_poly_use_hint_88_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_polyz_unpack_17_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_polyz_unpack_17_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_polyz_unpack_19_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_polyz_unpack_19_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_eta2_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_eta2_avx2_asm.S)
  - [proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_eta4_avx2_asm.S](proofs/hol_light/x86_64/mldsa/mldsa_rej_uniform_eta4_avx2_asm.S)

### `Round3_Spec`

* CRYSTALS-Dilithium Algorithm Specifications and Supporting Documentation (Version 3.1)
* Author(s):
  - Shi Bai
  - Léo Ducas
  - Eike Kiltz
  - Tancrède Lepoint
  - Vadim Lyubashevsky
  - Peter Schwabe
  - Gregor Seiler
  - Damien Stehlé
* URL: https://pq-crystals.org/dilithium/data/dilithium-specification-round3-20210208.pdf
* Referenced from:
  - [SOUNDNESS.md](SOUNDNESS.md)
  - [mldsa/src/sign.c](mldsa/src/sign.c)
  - [proofs/hol_light/README.md](proofs/hol_light/README.md)

### `SLOTHY_Paper`

* Fast and Clean: Auditable high-performance assembly via constraint solving
* Author(s):
  - Amin Abdulrahman
  - Hanno Becker
  - Matthias J. Kannwischer
  - Fabien Klein
* URL: https://eprint.iacr.org/2022/1303
* Referenced from:
  - [dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_clean/src/mldsa_ntt_aarch64_asm.S)
  - [dev/aarch64_opt/README.md](dev/aarch64_opt/README.md)
  - [dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_intt_aarch64_asm.S)
  - [dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S](dev/aarch64_opt/src/mldsa_ntt_aarch64_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_intt_aarch64_asm.S)
  - [mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S](mldsa/src/native/aarch64/src/mldsa_ntt_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_intt_aarch64_asm.S)
  - [proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S](proofs/hol_light/aarch64/mldsa/mldsa_ntt_aarch64_asm.S)

### `SysVAMD64`

* System V Application Binary Interface — AMD64 Architecture Processor Supplement
* Author(s):
  - Michael Matz
  - Jan Hubička
  - Andreas Jaeger
  - Mark Mitchell
* URL: https://gitlab.com/x86-psABIs/x86-64-ABI
* Referenced from:
  - [test/abicheck/README.md](test/abicheck/README.md)
  - [test/abicheck/x86_64/abicheck_x86_64.c](test/abicheck/x86_64/abicheck_x86_64.c)

### `libmceliece`

* libmceliece implementation of Classic McEliece
* Author(s):
  - Daniel J. Bernstein
  - Tung Chou
* URL: https://lib.mceliece.org/
* Referenced from:
  - [mldsa/src/ct.h](mldsa/src/ct.h)

### `m1cycles`

* Cycle counting on Apple M1
* Author(s):
  - Dougall Johnson
* URL: https://gist.github.com/dougallj/5bafb113492047c865c0c8cfbc930155#file-m1_robsize-c-L390
* Referenced from:
  - [test/hal/hal.c](test/hal/hal.c)

### `mlkem_native_soundness`

* mlkem-native SOUNDNESS document
* Author(s):
  - pq-code-package
* URL: https://github.com/pq-code-package/mlkem-native/blob/main/SOUNDNESS.md
* Referenced from:
  - [SOUNDNESS.md](SOUNDNESS.md)

### `mupq`

* Common files for pqm4, pqm3, pqriscv
* Author(s):
  - Matthias J. Kannwischer
  - Richard Petri
  - Joost Rijneveld
  - Peter Schwabe
  - Ko Stoffelen
* URL: https://github.com/mupq/mupq
* Referenced from:
  - [mldsa/src/fips202/fips202.c](mldsa/src/fips202/fips202.c)
  - [mldsa/src/fips202/keccakf1600.c](mldsa/src/fips202/keccakf1600.c)

### `optblocker`

* PQC forum post on opt-blockers using volatile globals
* Author(s):
  - Daniel J. Bernstein
* URL: https://groups.google.com/a/list.nist.gov/g/pqc-forum/c/hqbtIGFKIpU/m/H14H0wOlBgAJ
* Referenced from:
  - [mldsa/src/ct.h](mldsa/src/ct.h)

### `s2n_bignum_soundness`

* s2n-bignum soundness documentation
* Author(s):
  - Amazon Web Services
* URL: https://github.com/awslabs/s2n-bignum/blob/main/SOUNDNESS.md
* Referenced from:
  - [SOUNDNESS.md](SOUNDNESS.md)

### `supercop`

* SUPERCOP benchmarking framework
* Author(s):
  - Daniel J. Bernstein
* URL: http://bench.cr.yp.to/supercop.html
* Referenced from:
  - [mldsa/src/fips202/fips202.c](mldsa/src/fips202/fips202.c)
  - [mldsa/src/fips202/keccakf1600.c](mldsa/src/fips202/keccakf1600.c)

### `surf`

* SURF: Simple Unpredictable Random Function
* Author(s):
  - Daniel J. Bernstein
* URL: https://cr.yp.to/papers.html#surf
* Referenced from:
  - [test/notrandombytes/notrandombytes.c](test/notrandombytes/notrandombytes.c)
  - [test/notrandombytes/notrandombytes.h](test/notrandombytes/notrandombytes.h)

### `tiny_sha3`

* tiny_sha3
* Author(s):
  - Markku-Juhani O. Saarinen
* URL: https://github.com/mjosaarinen/tiny_sha3
* Referenced from:
  - [FIPS202.md](FIPS202.md)
  - [README.md](README.md)
  - [examples/bring_your_own_fips202/README.md](examples/bring_your_own_fips202/README.md)
  - [examples/bring_your_own_fips202_static/README.md](examples/bring_your_own_fips202_static/README.md)
  - [examples/bring_your_own_fips202_static/custom_fips202/README.md](examples/bring_your_own_fips202_static/custom_fips202/README.md)
  - [examples/custom_backend/README.md](examples/custom_backend/README.md)

### `tweetfips`

* 'tweetfips202' FIPS202 implementation
* Author(s):
  - Gilles Van Assche
  - Daniel J. Bernstein
  - Peter Schwabe
* URL: https://keccak.team/2015/tweetfips202.html
* Referenced from:
  - [mldsa/src/fips202/fips202.c](mldsa/src/fips202/fips202.c)
  - [mldsa/src/fips202/keccakf1600.c](mldsa/src/fips202/keccakf1600.c)

### `wycheproof`

* Project Wycheproof
* Author(s):
  - Community Cryptography Specification Project
* URL: https://github.com/C2SP/wycheproof
* Referenced from:
  - [README.md](README.md)

### `zeroRISC_Lattice_Acceleration`

* From Artifact to Production: Integrating and Refining Lattice Cryptography Acceleration
* Author(s):
  - Evan Apinis
  - Kat Fox
  - Jade Philipoom
* URL: https://www.zerorisc.com/blog/from-artifact-to-production-integrating-and-refining-lattice-cryptography-acceleration
* Referenced from:
  - [dev/aarch64_clean/src/mldsa_rej_uniform_aarch64_asm.S](dev/aarch64_clean/src/mldsa_rej_uniform_aarch64_asm.S)
  - [dev/aarch64_opt/src/mldsa_rej_uniform_aarch64_asm.S](dev/aarch64_opt/src/mldsa_rej_uniform_aarch64_asm.S)
