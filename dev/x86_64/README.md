[//]: # (SPDX-License-Identifier: CC-BY-4.0)

This directory contains the native x86_64 arithmetic backend for ML-DSA provided by the official [AVX2
implementation](https://github.com/pq-crystals/dilithium/blob/master/avx2) of the Dilithium team. The NTT modulo 3329
for products of small polynomials (`src/mldsa_small_ntt_avx2_asm.S`, `src/mldsa_small_intt_avx2_asm.S`) is derived from the
[AVX2 implementation](https://github.com/pq-crystals/kyber/tree/main/avx2) of the Kyber team.
