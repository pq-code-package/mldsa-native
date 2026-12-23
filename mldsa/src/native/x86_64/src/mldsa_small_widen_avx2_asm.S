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


/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/x86_64/src/mldsa_small_widen_avx2_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(small_widen_avx2_asm)
MLD_ASM_FN_SYMBOL(small_widen_avx2_asm)

        .cfi_startproc
        movl $0xd010d01, %eax        # imm = 0xD010D01
        vmovd %eax, %xmm0
        vpbroadcastd %xmm0, %ymm0
        movl $0x4ebf4ebf, %eax       # imm = 0x4EBF4EBF
        vmovd %eax, %xmm1
        vpbroadcastd %xmm1, %ymm1
        movl $0x200020, %eax         # imm = 0x200020
        vmovd %eax, %xmm2
        vpbroadcastd %xmm2, %ymm2
        movabsq $0xb0a030209080100, %rax # imm = 0xB0A030209080100
        vmovq %rax, %xmm3
        movabsq $0xf0e07060d0c0504, %rax # imm = 0xF0E07060D0C0504
        vpinsrq $0x1, %rax, %xmm3, %xmm3
        vinserti128 $0x1, %xmm3, %ymm3, %ymm3
        vmovdqa 0x1e0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x3c0(%rdi)
        vmovdqa %ymm4, 0x3e0(%rdi)
        vmovdqa 0x1c0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x380(%rdi)
        vmovdqa %ymm4, 0x3a0(%rdi)
        vmovdqa 0x1a0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x340(%rdi)
        vmovdqa %ymm4, 0x360(%rdi)
        vmovdqa 0x180(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x300(%rdi)
        vmovdqa %ymm4, 0x320(%rdi)
        vmovdqa 0x160(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x2c0(%rdi)
        vmovdqa %ymm4, 0x2e0(%rdi)
        vmovdqa 0x140(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x280(%rdi)
        vmovdqa %ymm4, 0x2a0(%rdi)
        vmovdqa 0x120(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x240(%rdi)
        vmovdqa %ymm4, 0x260(%rdi)
        vmovdqa 0x100(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x200(%rdi)
        vmovdqa %ymm4, 0x220(%rdi)
        vmovdqa 0xe0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x1c0(%rdi)
        vmovdqa %ymm4, 0x1e0(%rdi)
        vmovdqa 0xc0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x180(%rdi)
        vmovdqa %ymm4, 0x1a0(%rdi)
        vmovdqa 0xa0(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x140(%rdi)
        vmovdqa %ymm4, 0x160(%rdi)
        vmovdqa 0x80(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x100(%rdi)
        vmovdqa %ymm4, 0x120(%rdi)
        vmovdqa 0x60(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0xc0(%rdi)
        vmovdqa %ymm4, 0xe0(%rdi)
        vmovdqa 0x40(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x80(%rdi)
        vmovdqa %ymm4, 0xa0(%rdi)
        vmovdqa 0x20(%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, 0x40(%rdi)
        vmovdqa %ymm4, 0x60(%rdi)
        vmovdqa (%rdi), %ymm4
        vpmulhw %ymm1, %ymm4, %ymm5
        vpmulhrsw %ymm2, %ymm5, %ymm5
        vpmullw %ymm0, %ymm5, %ymm5
        vpsubw %ymm5, %ymm4, %ymm4
        vpermq $0xd8, %ymm4, %ymm4     # ymm4 = ymm4[0,2,1,3]
        vpshufb %ymm3, %ymm4, %ymm4
        vpslld $0x10, %ymm4, %ymm5
        vpsrad $0x10, %ymm5, %ymm5
        vpsrad $0x10, %ymm4, %ymm4
        vmovdqa %ymm5, (%rdi)
        vmovdqa %ymm4, 0x20(%rdi)
        vzeroupper
        retq
        .cfi_endproc

MLD_ASM_FN_SIZE(small_widen_avx2_asm)


#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
