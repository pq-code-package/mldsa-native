/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*yaml
  Name: small_widen_avx2_asm
  Description: x86_64 AVX2 reduction modulo 3329 and conversion to 32 bits.
    Replace the 256 x int16_t in the first half of the buffer by 256 x int32_t,
    their representatives modulo 3329 of smallest absolute value.
  Signature: void mld_small_widen_avx2_asm(int32_t *a)
  ABI:
    Architecture: x86_64
    CallingConvention: SysV
    Features: [AVX2]
    rdi:
      type: buffer
      size_bytes: 1024
      permissions: read/write
      c_parameter: int32_t *a
      description: Input/output polynomial (256 x int16_t in, 256 x int32_t out)
*/

#include "../../../common.h"

#if defined(MLD_SYS_X86_64_AVX2) && \
    defined(MLD_ARITH_BACKEND_X86_64_DEFAULT) && \
    (!defined(MLD_CONFIG_NO_SIGN_API) || defined(MLD_UNIT_TEST)) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)

/* simpasm: header-end */

/* Reduce and widen 16 coefficients.
 *
 * The reduction is x - 3329 * round(x * 20159 / 2^26), a Barrett reduction with
 * 20159 = round(2^26 / 3329). Since the last shift rounds, the result lies in
 * [-1664, 1664] for all x.
 *
 * The numbers show the order of the coefficients. */
.macro widen16 i
vmovdqa   (32*\i)(%rdi), %ymm4                  /* 0-15 */
vpmulhw   %ymm1, %ymm4, %ymm5                   /* floor(x * 20159 / 2^16) */
vpmulhrsw %ymm2, %ymm5, %ymm5                   /* round(... / 2^10) */
vpmullw   %ymm0, %ymm5, %ymm5
vpsubw    %ymm5, %ymm4, %ymm4
vpermq    $0xD8, %ymm4, %ymm4                   /* 0-3,8-11,4-7,12-15 */
vpshufb   %ymm3, %ymm4, %ymm4                   /* 0,8,1,9,...,7,15 */
vpslld    $16, %ymm4, %ymm5
vpsrad    $16, %ymm5, %ymm5                     /* 0,1,2,...,7, 32 bits each */
vpsrad    $16, %ymm4, %ymm4                     /* 8,9,10,...,15 */
vmovdqa   %ymm5, (64*\i)(%rdi)
vmovdqa   %ymm4, (64*\i + 32)(%rdi)
.endm

.text
.global MLD_ASM_NAMESPACE(small_widen_avx2_asm)
.balign 16
MLD_ASM_FN_SYMBOL(small_widen_avx2_asm)

/* Broadcast 3329 (0x0D01) to all elements of ymm0 */
movl $0x0D010D01, %eax
vmovd %eax, %xmm0
vpbroadcastd %xmm0, %ymm0

/* Broadcast 20159 (0x4EBF) to all elements of ymm1 */
movl $0x4EBF4EBF, %eax
vmovd %eax, %xmm1
vpbroadcastd %xmm1, %ymm1

/* Broadcast 2^5 to all elements of ymm2: vpmulhrsw divides the product by
 * 2^15 and rounds */
movl $0x00200020, %eax
vmovd %eax, %xmm2
vpbroadcastd %xmm2, %ymm2

/* Shuffle for vpshufb: in each 128-bit half, interleave the 16-bit elements of
 * the lower 64 bits with those of the upper 64 bits. */
movabs $0x0B0A030209080100, %rax
vmovq %rax, %xmm3
movabs $0x0F0E07060D0C0504, %rax
vpinsrq $1, %rax, %xmm3, %xmm3
vinserti128 $1, %xmm3, %ymm3, %ymm3

/* The output is twice as long as the input. Start at the end, to not overwrite
 * coefficients before they are loaded. */
widen16 15
widen16 14
widen16 13
widen16 12
widen16 11
widen16 10
widen16 9
widen16 8
widen16 7
widen16 6
widen16 5
widen16 4
widen16 3
widen16 2
widen16 1
widen16 0

/* Clear upper halves of YMM registers to avoid a performance
 * penalty when switching to SSE. */
vzeroupper
ret

/* simpasm: footer-start */

#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */
