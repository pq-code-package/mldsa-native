/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*yaml
  Name: small_basemul_avx2_asm
  Description: x86_64 AVX2 base multiplication modulo 3329.
    Multiply two polynomials that were transformed by small_ntt_avx2_asm and
    widened by small_widen_avx2_asm. The product is stored as 256 x int16_t in
    the first half of the first input, for small_invntt_avx2_asm.
  Signature: void mld_small_basemul_avx2_asm(int32_t *a, const int32_t *b, const int16_t *qdata)
  ABI:
    Architecture: x86_64
    CallingConvention: SysV
    Features: [AVX2]
    rdi:
      type: buffer
      size_bytes: 1024
      permissions: read/write
      c_parameter: int32_t *a
      description: Input/output polynomial (256 x int32_t in, 256 x int16_t out)
    rsi:
      type: buffer
      size_bytes: 1024
      permissions: read-only
      c_parameter: const int32_t *b
      description: Second input polynomial (256 x int32_t)
    rdx:
      type: buffer
      size_bytes: 1120
      permissions: read-only
      c_parameter: const int16_t *qdata
      description: Precomputed constants (560 x int16_t)
*/

#include "../../../common.h"

#if defined(MLD_SYS_X86_64_AVX2) && \
    defined(MLD_ARITH_BACKEND_X86_64_DEFAULT) && \
    (!defined(MLD_CONFIG_NO_SIGN_API) || defined(MLD_UNIT_TEST)) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)

/* simpasm: header-end */

#include "consts.h"

/*
 * The NTT modulo 3329 maps a polynomial to 128 polynomials a0 + a1*X modulo
 * X^2 - zeta, for the 128 primitive 256-th roots of unity zeta. The product of
 * two of them is
 *
 *   (a0 + a1*X) * (b0 + b1*X) = (a0*b0 + a1*b1*zeta) + (a0*b1 + a1*b0)*X.
 *
 * In memory, 16 times a0 are followed by the 16 a1 that belong to them.
 */

/* Montgomery multiplication: d = a * b / 2^16 modulo 3329, where
 * bq = b * 3329^-1 modulo 2^16. Uses ymm15 for a temporary value.
 *
 * Note on operand order: if a commutative VEX instruction such as vpmullw
 * has one source register in ymm8-15 and the other in ymm0-7, the one in
 * ymm8-15 comes second. Only then do all assemblers emit the same bytes:
 * clang's assembler would swap the operands itself to use the 2-byte VEX
 * prefix, while GNU as keeps the order. The HOL Light proofs are about
 * these bytes. Therefore, a must not be in ymm8-15. */
.macro montmul d, a, b, bq
vpmullw \a, \bq, %ymm15
vpmulhw \a, \b, \d
vpmulhw %ymm0, %ymm15, %ymm15
vpsubw  %ymm15, \d, \d
.endm

/* Load 16 coefficients in the order 0,8,1,9,...,7,15, with 16 bits each. */
.macro load16 r, offset, ptr
vmovdqa  (\offset+32)(\ptr), \r
vpslld   $16, \r, \r
vpblendw $0x55, (\offset)(\ptr), \r, \r
.endm

/* Put 16 coefficients in the order 0-15 and store them. */
.macro store16 r, offset, ptr
vpshufb %ymm2, \r, \r                           /* 0-3,8-11,4-7,12-15 */
vpermq  $0xD8, \r, \r
vmovdqa \r, (\offset)(\ptr)
.endm

/* Multiply 16 polynomials of degree 1. The roots of unity are the i-th vector
 * of zetas for j = 0 (op is vpaddw), and their negatives for j = 1 (op is
 * vpsubw). */
.macro basemul16 i, j, op
load16 %ymm3, (256*\i+128*\j), %rdi             /* a0 */
load16 %ymm4, (256*\i+128*\j+64), %rdi          /* a1 */
load16 %ymm5, (256*\i+128*\j), %rsi             /* b0 */
load16 %ymm6, (256*\i+128*\j+64), %rsi          /* b1 */
vpmullw %ymm1, %ymm5, %ymm7                     /* b0 * 3329^-1 */
vpmullw %ymm1, %ymm6, %ymm8                     /* b1 * 3329^-1 */
montmul %ymm9, (MLD_AVX2_BACKEND_SMALL_DATA_OFFSET_ZETAS_BASEMUL+16*\i)*2(%rdx), %ymm6, %ymm8 /* b1*zeta */
vpmullw %ymm1, %ymm9, %ymm10                    /* b1*zeta * 3329^-1 */
montmul %ymm11, %ymm3, %ymm5, %ymm7             /* a0*b0 */
montmul %ymm12, %ymm4, %ymm9, %ymm10            /* a1*b1*zeta */
montmul %ymm13, %ymm3, %ymm6, %ymm8             /* a0*b1 */
montmul %ymm14, %ymm4, %ymm5, %ymm7             /* a1*b0 */
\op    %ymm12, %ymm11, %ymm11
vpaddw %ymm14, %ymm13, %ymm13
store16 %ymm11, (128*\i+64*\j), %rdi
store16 %ymm13, (128*\i+64*\j+32), %rdi
.endm

.text
.global MLD_ASM_NAMESPACE(small_basemul_avx2_asm)
.balign 16
MLD_ASM_FN_SYMBOL(small_basemul_avx2_asm)

/* Broadcast 3329 (0x0D01) to all elements of ymm0 */
movl $0x0D010D01, %eax
vmovd %eax, %xmm0
vpbroadcastd %xmm0, %ymm0

/* Broadcast 3329^-1 modulo 2^16 (0xF301) to all elements of ymm1 */
movl $0xF301F301, %eax
vmovd %eax, %xmm1
vpbroadcastd %xmm1, %ymm1

/* Shuffle for vpshufb: in each 128-bit half, move the 16-bit elements at even
 * positions to the lower 64 bits, and the others to the upper 64 bits. */
movabs $0x0D0C090805040100, %rax
vmovq %rax, %xmm2
movabs $0x0F0E0B0A07060302, %rax
vpinsrq $1, %rax, %xmm2, %xmm2
vinserti128 $1, %xmm2, %ymm2, %ymm2

basemul16 0, 0, vpaddw
basemul16 0, 1, vpsubw
basemul16 1, 0, vpaddw
basemul16 1, 1, vpsubw
basemul16 2, 0, vpaddw
basemul16 2, 1, vpsubw
basemul16 3, 0, vpaddw
basemul16 3, 1, vpsubw

/* Clear upper halves of YMM registers to avoid a performance
 * penalty when switching to SSE. */
vzeroupper
ret

/* simpasm: footer-start */

#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */
