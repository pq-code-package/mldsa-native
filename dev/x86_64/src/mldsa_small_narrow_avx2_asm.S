/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*yaml
  Name: small_narrow_avx2_asm
  Description: x86_64 AVX2 conversion of a polynomial to 16 bits.
    Replace the 256 x int32_t in the buffer by 256 x int16_t in its first half.
  Signature: void mld_small_narrow_avx2_asm(int32_t *a)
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
*/

#include "../../../common.h"

#if defined(MLD_SYS_X86_64_AVX2) && \
    defined(MLD_ARITH_BACKEND_X86_64_DEFAULT) && \
    (!defined(MLD_CONFIG_NO_SIGN_API) || defined(MLD_UNIT_TEST)) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)

/* simpasm: header-end */

/* Narrow 16 coefficients. The numbers show the order of the coefficients. */
.macro narrow16 i
vmovdqa  (64*\i + 32)(%rdi), %ymm1              /* 8,9,10,...,15, 32 bits each */
vpslld   $16, %ymm1, %ymm1
vpblendw $0x55, (64*\i)(%rdi), %ymm1, %ymm1     /* 0,8,1,9,...,7,15 */
vpshufb  %ymm0, %ymm1, %ymm1                    /* 0-3,8-11,4-7,12-15 */
vpermq   $0xD8, %ymm1, %ymm1                    /* 0-15 */
vmovdqa  %ymm1, (32*\i)(%rdi)
.endm

.text
.global MLD_ASM_NAMESPACE(small_narrow_avx2_asm)
.balign 16
MLD_ASM_FN_SYMBOL(small_narrow_avx2_asm)

/* Shuffle for vpshufb: in each 128-bit half, move the 16-bit elements at even
 * positions to the lower 64 bits, and the others to the upper 64 bits. */
movabs $0x0D0C090805040100, %rax
vmovq %rax, %xmm0
movabs $0x0F0E0B0A07060302, %rax
vpinsrq $1, %rax, %xmm0, %xmm0
vinserti128 $1, %xmm0, %ymm0, %ymm0

narrow16 0
narrow16 1
narrow16 2
narrow16 3
narrow16 4
narrow16 5
narrow16 6
narrow16 7
narrow16 8
narrow16 9
narrow16 10
narrow16 11
narrow16 12
narrow16 13
narrow16 14
narrow16 15

/* Clear upper halves of YMM registers to avoid a performance
 * penalty when switching to SSE. */
vzeroupper
ret

/* simpasm: footer-start */

#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */
