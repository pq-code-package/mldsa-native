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


/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/x86_64/src/mldsa_small_basemul_avx2_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(small_basemul_avx2_asm)
MLD_ASM_FN_SYMBOL(small_basemul_avx2_asm)

        .cfi_startproc
        movl $0xd010d01, %eax        # imm = 0xD010D01
        vmovd %eax, %xmm0
        vpbroadcastd %xmm0, %ymm0
        movl $0xf301f301, %eax       # imm = 0xF301F301
        vmovd %eax, %xmm1
        vpbroadcastd %xmm1, %ymm1
        movabsq $0xd0c090805040100, %rax # imm = 0xD0C090805040100
        vmovq %rax, %xmm2
        movabsq $0xf0e0b0a07060302, %rax # imm = 0xF0E0B0A07060302
        vpinsrq $0x1, %rax, %xmm2, %xmm2
        vinserti128 $0x1, %xmm2, %ymm2, %ymm2
        vmovdqa 0x20(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, (%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x60(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x40(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x20(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, (%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x60(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x40(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x3e0(%rdx), %ymm8, %ymm15
        vpmulhw 0x3e0(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpaddw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, (%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x20(%rdi)
        vmovdqa 0xa0(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x80(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0xe0(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0xc0(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0xa0(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x80(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0xe0(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0xc0(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x3e0(%rdx), %ymm8, %ymm15
        vpmulhw 0x3e0(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpsubw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x40(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x60(%rdi)
        vmovdqa 0x120(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x100(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x160(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x140(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x120(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x100(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x160(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x140(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x400(%rdx), %ymm8, %ymm15
        vpmulhw 0x400(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpaddw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x80(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0xa0(%rdi)
        vmovdqa 0x1a0(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x180(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x1e0(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x1c0(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x1a0(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x180(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x1e0(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x1c0(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x400(%rdx), %ymm8, %ymm15
        vpmulhw 0x400(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpsubw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0xc0(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0xe0(%rdi)
        vmovdqa 0x220(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x200(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x260(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x240(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x220(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x200(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x260(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x240(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x420(%rdx), %ymm8, %ymm15
        vpmulhw 0x420(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpaddw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x100(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x120(%rdi)
        vmovdqa 0x2a0(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x280(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x2e0(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x2c0(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x2a0(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x280(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x2e0(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x2c0(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x420(%rdx), %ymm8, %ymm15
        vpmulhw 0x420(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpsubw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x140(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x160(%rdi)
        vmovdqa 0x320(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x300(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x360(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x340(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x320(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x300(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x360(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x340(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x440(%rdx), %ymm8, %ymm15
        vpmulhw 0x440(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpaddw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x180(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x1a0(%rdi)
        vmovdqa 0x3a0(%rdi), %ymm3
        vpslld $0x10, %ymm3, %ymm3
        vpblendw $0x55, 0x380(%rdi), %ymm3, %ymm3 # ymm3 = mem[0],ymm3[1],mem[2],ymm3[3],mem[4],ymm3[5],mem[6],ymm3[7],mem[8],ymm3[9],mem[10],ymm3[11],mem[12],ymm3[13],mem[14],ymm3[15]
        vmovdqa 0x3e0(%rdi), %ymm4
        vpslld $0x10, %ymm4, %ymm4
        vpblendw $0x55, 0x3c0(%rdi), %ymm4, %ymm4 # ymm4 = mem[0],ymm4[1],mem[2],ymm4[3],mem[4],ymm4[5],mem[6],ymm4[7],mem[8],ymm4[9],mem[10],ymm4[11],mem[12],ymm4[13],mem[14],ymm4[15]
        vmovdqa 0x3a0(%rsi), %ymm5
        vpslld $0x10, %ymm5, %ymm5
        vpblendw $0x55, 0x380(%rsi), %ymm5, %ymm5 # ymm5 = mem[0],ymm5[1],mem[2],ymm5[3],mem[4],ymm5[5],mem[6],ymm5[7],mem[8],ymm5[9],mem[10],ymm5[11],mem[12],ymm5[13],mem[14],ymm5[15]
        vmovdqa 0x3e0(%rsi), %ymm6
        vpslld $0x10, %ymm6, %ymm6
        vpblendw $0x55, 0x3c0(%rsi), %ymm6, %ymm6 # ymm6 = mem[0],ymm6[1],mem[2],ymm6[3],mem[4],ymm6[5],mem[6],ymm6[7],mem[8],ymm6[9],mem[10],ymm6[11],mem[12],ymm6[13],mem[14],ymm6[15]
        vpmullw %ymm1, %ymm5, %ymm7
        vpmullw %ymm1, %ymm6, %ymm8
        vpmullw 0x440(%rdx), %ymm8, %ymm15
        vpmulhw 0x440(%rdx), %ymm6, %ymm9
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm9, %ymm9
        vpmullw %ymm1, %ymm9, %ymm10
        vpmullw %ymm3, %ymm7, %ymm15
        vpmulhw %ymm3, %ymm5, %ymm11
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm11, %ymm11
        vpmullw %ymm4, %ymm10, %ymm15
        vpmulhw %ymm4, %ymm9, %ymm12
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm12, %ymm12
        vpmullw %ymm3, %ymm8, %ymm15
        vpmulhw %ymm3, %ymm6, %ymm13
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm13, %ymm13
        vpmullw %ymm4, %ymm7, %ymm15
        vpmulhw %ymm4, %ymm5, %ymm14
        vpmulhw %ymm0, %ymm15, %ymm15
        vpsubw %ymm15, %ymm14, %ymm14
        vpsubw %ymm12, %ymm11, %ymm11
        vpaddw %ymm14, %ymm13, %ymm13
        vpshufb %ymm2, %ymm11, %ymm11
        vpermq $0xd8, %ymm11, %ymm11   # ymm11 = ymm11[0,2,1,3]
        vmovdqa %ymm11, 0x1c0(%rdi)
        vpshufb %ymm2, %ymm13, %ymm13
        vpermq $0xd8, %ymm13, %ymm13   # ymm13 = ymm13[0,2,1,3]
        vmovdqa %ymm13, 0x1e0(%rdi)
        vzeroupper
        retq
        .cfi_endproc

MLD_ASM_FN_SIZE(small_basemul_avx2_asm)


#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          (!MLD_CONFIG_NO_SIGN_API || MLD_UNIT_TEST) && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
