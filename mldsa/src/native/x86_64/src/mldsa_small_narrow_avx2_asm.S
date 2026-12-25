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


/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/x86_64/src/mldsa_small_narrow_avx2_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(small_narrow_avx2_asm)
MLD_ASM_FN_SYMBOL(small_narrow_avx2_asm)

        .cfi_startproc
        movabsq $0xd0c090805040100, %rax # imm = 0xD0C090805040100
        vmovq %rax, %xmm0
        movabsq $0xf0e0b0a07060302, %rax # imm = 0xF0E0B0A07060302
        vpinsrq $0x1, %rax, %xmm0, %xmm0
        vinserti128 $0x1, %xmm0, %ymm0, %ymm0
        vmovdqa 0x20(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, (%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, (%rdi)
        vmovdqa 0x60(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x40(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x20(%rdi)
        vmovdqa 0xa0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x80(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x40(%rdi)
        vmovdqa 0xe0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0xc0(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x60(%rdi)
        vmovdqa 0x120(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x100(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x80(%rdi)
        vmovdqa 0x160(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x140(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0xa0(%rdi)
        vmovdqa 0x1a0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x180(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0xc0(%rdi)
        vmovdqa 0x1e0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x1c0(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0xe0(%rdi)
        vmovdqa 0x220(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x200(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x100(%rdi)
        vmovdqa 0x260(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x240(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x120(%rdi)
        vmovdqa 0x2a0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x280(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x140(%rdi)
        vmovdqa 0x2e0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x2c0(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x160(%rdi)
        vmovdqa 0x320(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x300(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x180(%rdi)
        vmovdqa 0x360(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x340(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x1a0(%rdi)
        vmovdqa 0x3a0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x380(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x1c0(%rdi)
        vmovdqa 0x3e0(%rdi), %ymm1
        vpslld $0x10, %ymm1, %ymm1
        vpblendw $0x55, 0x3c0(%rdi), %ymm1, %ymm1 # ymm1 = mem[0],ymm1[1],mem[2],ymm1[3],mem[4],ymm1[5],mem[6],ymm1[7],mem[8],ymm1[9],mem[10],ymm1[11],mem[12],ymm1[13],mem[14],ymm1[15]
        vpshufb %ymm0, %ymm1, %ymm1
        vpermq $0xd8, %ymm1, %ymm1     # ymm1 = ymm1[0,2,1,3]
        vmovdqa %ymm1, 0x1e0(%rdi)
        vzeroupper
        retq
        .cfi_endproc

MLD_ASM_FN_SIZE(small_narrow_avx2_asm)


#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
