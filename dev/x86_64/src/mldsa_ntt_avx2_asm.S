/*
 * Copyright (c) The mlkem-native project authors
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/* References
 * ==========
 *
 * - [NeonNTT_Autoformalised]
 *   Neon NTT - (Auto)formalised
 *   Hanno Becker
 *   https://eprint.iacr.org/2026/1223
 *
 * - [REF_AVX2]
 *   CRYSTALS-Dilithium optimized AVX2 implementation
 *   Bai, Ducas, Kiltz, Lepoint, Lyubashevsky, Schwabe, Seiler, Stehlé
 *   https://github.com/pq-crystals/dilithium/tree/master/avx2
 */

 /*
  * This file is derived from the public domain
  * AVX2 Dilithium implementation @[REF_AVX2]. Instead of
  * Montgomery multiplication, it uses Barrett multiplication as
  * described in @[NeonNTT_Autoformalised, Section 13.2].
  */

/*yaml
  Name: ntt_avx2_asm
  Description: x86_64 AVX2 forward NTT
  Signature: void mld_ntt_avx2_asm(int32_t *r, const int32_t *qdata)
  ABI:
    Architecture: x86_64
    CallingConvention: SysV
    Features: [AVX2]
    rdi:
      type: buffer
      size_bytes: 1024
      permissions: read/write
      c_parameter: int32_t *r
      description: Input/output polynomial (256 x int32_t)
    rsi:
      type: buffer
      size_bytes: 2496
      permissions: read-only
      c_parameter: const int32_t *qdata
      description: Precomputed constants (624 x int32_t)
*/

#include "../../../common.h"
#if defined(MLD_SYS_X86_64_AVX2) && \
    defined(MLD_ARITH_BACKEND_X86_64_DEFAULT) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)
/* simpasm: header-end */

#include "consts.h"

.macro shuffle8 r0, r1, r2, r3
vperm2i128 $0x20,%ymm\r1,%ymm\r0,%ymm\r2
vperm2i128 $0x31,%ymm\r1,%ymm\r0,%ymm\r3
.endm

.macro shuffle4 r0, r1, r2, r3
vpunpcklqdq %ymm\r1,%ymm\r0,%ymm\r2
vpunpckhqdq %ymm\r1,%ymm\r0,%ymm\r3
.endm

.macro shuffle2 r0, r1, r2, r3
#vpsllq  $32,%ymm\r1,%ymm\r2
vmovsldup %ymm\r1,%ymm\r2
vpblendd $0xAA,%ymm\r2,%ymm\r0,%ymm\r2
vpsrlq  $32,%ymm\r0,%ymm\r0
#vmovshdup %ymm\r0,%ymm\r0
vpblendd $0xAA,%ymm\r1,%ymm\r0,%ymm\r3
.endm

/*
 * Compute l' = l + barmul(h, z), h' = l - barmul(h, z), where
 *
 *   barmul(h, z) = mullo(h, z) - mullo(q, mulhi(h, zt))
 *   zt           = round(z * 2^32 / q),   |z| < q
 *
 * This is unsigned Barrett multiplication with round-to-nearest, that is,
 * barM^+[[N, n, f]]<a, b> from @[NeonNTT_Autoformalised, Section 6.2] for
 * N = q, n = 32, f = round, a = h, b = z:
 *
 *   barmul(h, z) = h * z - q * floor(h * zt / 2^32)
 *
 * See @[NeonNTT_Autoformalised, Section 13.2,
 * barrett_mul_unsigned_neon_word_correct] for this equality, and for
 * barmul(h, z) = h * z (mod q).
 *
 * Bounds: |barmul(h, z)| < q + |h| * q / 2^33
 *         |l'|, |h'| < |l| + 1.01q if |h| < 10q
 *
 * The first bound is @[NeonNTT_Autoformalised, Section 7.2,
 * barrett_montgomery_bounds_eps (4)] with eps <= 1/2. To see it directly, write
 *
 *   zt                   = z * 2^32 / q + e,      |e| <= 1/2
 *   floor(h * zt / 2^32) = h * zt / 2^32 - d,     0 <= d < 1
 *
 * Then barmul(h, z) = q * d - h * q * e / 2^32.
 *
 * For the small |h| here, this is stronger than the generic bound of 1.25q for
 * all 32-bit h established in @[NeonNTT_Autoformalised, Section 7.2,
 * barrett_mul_narrow (3)].
 *
 * In conclusion, the magnitudes of all coefficients grow by at most 1.01q after
 * each layer.
 *
 * The even positions of zt0 and zt1 hold zt for the even and for the odd lanes
 * of h, respectively. z holds the constants for all lanes.
 */
.macro butterfly l, h, zt0=1, zt1=1, z=2
vpmuldq  %ymm\zt0,%ymm\h,%ymm13
vmovshdup %ymm\h,%ymm12
vpmuldq  %ymm\zt1,%ymm12,%ymm14

vpmulld  %ymm\z,%ymm\h,%ymm12 /* mullo(h, z) */

vmovshdup %ymm13,%ymm13
vpblendd $0xAA,%ymm14,%ymm13,%ymm13 /* mulhi(h, zt) */

vpmulld  %ymm0,%ymm13,%ymm13
vpsubd   %ymm13,%ymm12,%ymm12 /* barmul(h, z) */

vpsubd   %ymm12,%ymm\l,%ymm\h /* h' */
/*
 * VEX Encoding Optimization for Platform-Independent Code
 *
 * Some assemblers (notably clang) will automatically swap operands of
 * commutative instructions like VPADDD to use shorter encodings, while others
 * (like gcc) may not. This causes different machine code across platforms.
 *
 * VEX prefixes come in two forms:
 * - 2-byte VEX (0xC5): Can only be used when the ModR/M.rm operand is ymm0-7
 * - 3-byte VEX (0xC4): Required when ModR/M.rm operand is ymm8-15
 *
 * When one operand is in ymm0-7 and another is in ymm8-15, we explicitly
 * place the lower-numbered register (ymm0-7) as the second source operand
 * to enable the 2-byte VEX encoding. Since VPADDD is commutative, this
 * produces identical results while ensuring consistent machine code across
 * different assemblers.
 *
 * Example:
 *   VPADDD ymm4, ymm4, ymm8  -> 3-byte VEX (0xC4 0xC1 0x5D 0xFE 0xE0)
 *   VPADDD ymm4, ymm8, ymm4  -> 2-byte VEX (0xC5 0xBD 0xFE 0xE4) ✓ preferred
 */
.if \l < 8
vpaddd   %ymm\l,%ymm12,%ymm\l /* l' */
.else
vpaddd   %ymm12,%ymm\l,%ymm\l
.endif
.endm

.macro levels0t1 off
/* level 0 */
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+1)*4(%rsi),%ymm1
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+1)*4(%rsi),%ymm2

vmovdqa    0+32*\off(%rdi),%ymm4
vmovdqa  128+32*\off(%rdi),%ymm5
vmovdqa  256+32*\off(%rdi),%ymm6
vmovdqa   384+32*\off(%rdi),%ymm7
vmovdqa  512+32*\off(%rdi),%ymm8
vmovdqa  640+32*\off(%rdi),%ymm9
vmovdqa  768+32*\off(%rdi),%ymm10
vmovdqa   896+32*\off(%rdi),%ymm11

/* Bounds: |ymm{i}| < q */

butterfly 4, 8
butterfly 5, 9
butterfly 6, 10
butterfly 7, 11

/* Bounds: |ymm{i}| < 2.01q */

/* level 1 */
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+2)*4(%rsi),%ymm1
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+2)*4(%rsi),%ymm2
butterfly 4, 6
butterfly 5, 7

vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+3)*4(%rsi),%ymm1
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+3)*4(%rsi),%ymm2
butterfly 8, 10
butterfly 9, 11

/* Bounds: |ymm{i}| < 3.02q */

vmovdqa  %ymm4,  0+32*\off(%rdi)
vmovdqa  %ymm5,128+32*\off(%rdi)
vmovdqa  %ymm6,256+32*\off(%rdi)
vmovdqa  %ymm7,384+32*\off(%rdi)
vmovdqa  %ymm8,512+32*\off(%rdi)
vmovdqa  %ymm9,640+32*\off(%rdi)
vmovdqa  %ymm10,768+32*\off(%rdi)
vmovdqa  %ymm11,896+32*\off(%rdi)
.endm

.macro levels2t7 off
/* level 2 */
vmovdqa  256*\off+  0(%rdi),%ymm4
vmovdqa  256*\off+ 32(%rdi),%ymm5
vmovdqa  256*\off+ 64(%rdi),%ymm6
vmovdqa   256*\off+ 96(%rdi),%ymm7
vmovdqa  256*\off+128(%rdi),%ymm8
vmovdqa  256*\off+160(%rdi),%ymm9
vmovdqa  256*\off+192(%rdi),%ymm10
vmovdqa   256*\off+224(%rdi),%ymm11

vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+4+\off)*4(%rsi),%ymm1
vpbroadcastd (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+4+\off)*4(%rsi),%ymm2

butterfly 4, 8
butterfly 5, 9
butterfly 6, 10
butterfly 7, 11

shuffle8 4, 8, 3, 8
shuffle8 5, 9, 4, 9
shuffle8 6, 10, 5, 10
shuffle8 7, 11, 6, 11

/* Bounds: |ymm{i}| < 4.03q */

/* level 3 */
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+8+8*\off)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+8+8*\off)*4(%rsi),%ymm2

butterfly 3, 5
butterfly 8, 10
butterfly 4, 6
butterfly 9, 11

shuffle4 3, 5, 7, 5
shuffle4 8, 10, 3, 10
shuffle4 4, 6, 8, 6
shuffle4 9, 11, 4, 11

/* Bounds: |ymm{i}| < 5.04q */

/* level 4 */
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+40+8*\off)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+40+8*\off)*4(%rsi),%ymm2

butterfly 7, 8
butterfly 5, 6
butterfly 3, 4
butterfly 10, 11

shuffle2 7, 8, 9, 8
shuffle2 5, 6, 7, 6
shuffle2 3, 4, 5, 4
shuffle2 10, 11, 3, 11

/* Bounds: |ymm{i}| < 6.05q */

/* level 5 */
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+72+8*\off)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+72+8*\off)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10

butterfly 9, 5, 1, 10
butterfly 8, 4, 1, 10
butterfly 7, 3, 1, 10
butterfly 6, 11, 1, 10

/* Bounds: |ymm{i}| < 7.06q */

/* level 6 */
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+104+8*\off)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+104+8*\off)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 9, 7, 1, 10
butterfly 8, 6, 1, 10

vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+104+8*\off+32)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+104+8*\off+32)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 5, 3, 1, 10
butterfly 4, 11, 1, 10

/* Bounds: |ymm{i}| < 8.07q */

/* level 7 */
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+168+8*\off)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+168+8*\off)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 9, 8, 1, 10

vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+168+8*\off+32)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+168+8*\off+32)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 7, 6, 1, 10

vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+168+8*\off+64)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+168+8*\off+64)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 5, 4, 1, 10

vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS_TWISTED+168+8*\off+96)*4(%rsi),%ymm1
vmovdqa  (MLD_AVX2_BACKEND_DATA_OFFSET_ZETAS+168+8*\off+96)*4(%rsi),%ymm2
vpsrlq  $32,%ymm1,%ymm10
butterfly 3, 11, 1, 10

/* Bounds: |ymm{i}| < 9.08q */

vmovdqa  %ymm9,256*\off+  0(%rdi)
vmovdqa  %ymm8,256*\off+ 32(%rdi)
vmovdqa  %ymm7,256*\off+ 64(%rdi)
vmovdqa  %ymm6,256*\off+ 96(%rdi)
vmovdqa  %ymm5,256*\off+128(%rdi)
vmovdqa  %ymm4,256*\off+160(%rdi)
vmovdqa  %ymm3,256*\off+192(%rdi)
vmovdqa  %ymm11,256*\off+224(%rdi)
.endm

.text
.balign 4
.global MLD_ASM_NAMESPACE(ntt_avx2_asm)
MLD_ASM_FN_SYMBOL(ntt_avx2_asm)
vmovdqa  MLD_AVX2_BACKEND_DATA_OFFSET_8XQ*4(%rsi),%ymm0

levels0t1 0
levels0t1 1
levels0t1 2
levels0t1 3

levels2t7 0
levels2t7 1
levels2t7 2
levels2t7 3

/* Clear upper halves of YMM registers to avoid a performance
 * penalty when switching to SSE. */
vzeroupper
ret
/* simpasm: footer-start */
#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */
