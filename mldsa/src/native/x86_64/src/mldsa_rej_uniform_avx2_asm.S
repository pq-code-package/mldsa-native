/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/* References
 * ==========
 *
 * - [REF_AVX2]
 *   CRYSTALS-Dilithium optimized AVX2 implementation
 *   Bai, Ducas, Kiltz, Lepoint, Lyubashevsky, Schwabe, Seiler, Stehlé
 *   https://github.com/pq-crystals/dilithium/tree/master/avx2
 *
 * - [zeroRISC_Lattice_Acceleration]
 *   From Artifact to Production: Integrating and Refining Lattice Cryptography
 *   Acceleration
 *   Apinis, Fox, Philipoom
 *   https://www.zerorisc.com/blog/from-artifact-to-production-integrating-and-refining-lattice-cryptography-acceleration
 */

/*
 * This file is derived from the public domain
 * AVX2 Dilithium implementation @[REF_AVX2].
 *
 * The fast path without rejections is from @[zeroRISC_Lattice_Acceleration].
 */

/*yaml
  Name: rej_uniform_avx2_asm
  Description: x86_64 AVX2 rejection sampling of uniform coefficients mod q.
    Extract 23-bit values from the input byte buffer and accept those that are
    < MLDSA_Q, writing accepted coefficients to the output buffer. Returns the
    number of valid coefficients written (at most 256).
  Signature: unsigned mld_rej_uniform_avx2_asm(int32_t *r, const uint8_t buf[840], const uint8_t table[256][8])
  ABI:
    Architecture: x86_64
    CallingConvention: SysV
    Features: [AVX2]
    rdi:
      type: buffer
      size_bytes: 1024
      permissions: write-only
      c_parameter: int32_t *r
      description: Output buffer (256 x int32_t)
    rsi:
      type: buffer
      size_bytes: 840
      permissions: read-only
      c_parameter: const uint8_t buf[840]
      description: Input buffer (MLD_POLY_UNIFORM_NBLOCKS * SHAKE128_RATE = 5 * 168)
    rdx:
      type: buffer
      size_bytes: 2048
      permissions: read-only
      c_parameter: const uint8_t table[256][8]
      description: Lookup table (256 x 8 x uint8_t)
*/

#include "../../../common.h"
#if defined(MLD_SYS_X86_64_AVX2) && \
    defined(MLD_ARITH_BACKEND_X86_64_DEFAULT) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)

/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/x86_64/src/mldsa_rej_uniform_avx2_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(rej_uniform_avx2_asm)
MLD_ASM_FN_SYMBOL(rej_uniform_avx2_asm)

        .cfi_startproc
        movabsq $-0xfafbfc00fdff00, %r10 # imm = 0xFF050403FF020100
        vmovq %r10, %xmm0
        movabsq $-0xf4f5f600f7f8fa, %r10 # imm = 0xFF0B0A09FF080706
        vpinsrq $0x1, %r10, %xmm0, %xmm0
        movabsq $-0xf6f7f800f9fafc, %r10 # imm = 0xFF090807FF060504
        vmovq %r10, %xmm3
        movabsq $-0xf0f1f200f3f4f6, %r10 # imm = 0xFF0F0E0DFF0C0B0A
        vpinsrq $0x1, %r10, %xmm3, %xmm3
        vinserti128 $0x1, %xmm3, %ymm0, %ymm0
        movl $0x7fffff, %r8d         # imm = 0x7FFFFF
        vmovd %r8d, %xmm1
        vpbroadcastd %xmm1, %ymm1
        movl $0x7fe001, %r8d         # imm = 0x7FE001
        vmovd %r8d, %xmm2
        vpbroadcastd %xmm2, %ymm2
        xorl %eax, %eax
        xorl %ecx, %ecx

Lmld_rej_uniform_avx2_asm_loop:
        vpermq $0x94, (%rsi,%rcx), %ymm3 # ymm3 = mem[0,1,1,2]
        vpermq $0x94, 0x18(%rsi,%rcx), %ymm4 # ymm4 = mem[0,1,1,2]
        addl $0x30, %ecx
        vpshufb %ymm0, %ymm3, %ymm3
        vpshufb %ymm0, %ymm4, %ymm4
        vpand %ymm1, %ymm3, %ymm3
        vpand %ymm1, %ymm4, %ymm4
        vpsubd %ymm2, %ymm3, %ymm5
        vpsubd %ymm2, %ymm4, %ymm6
        vpand %ymm5, %ymm6, %ymm7
        vmovmskps %ymm7, %r8d
        cmpl $0xff, %r8d
        jne Lmld_rej_uniform_avx2_asm_compact
        vmovdqu %ymm3, (%rdi,%rax,4)
        vmovdqu %ymm4, 0x20(%rdi,%rax,4)
        addl $0x10, %eax
        jmp Lmld_rej_uniform_avx2_asm_next

Lmld_rej_uniform_avx2_asm_compact:
        vmovmskps %ymm5, %r8d
        popcntl %r8d, %r9d
        vmovq (%rdx,%r8,8), %xmm7
        vpmovzxbd %xmm7, %ymm7    # ymm7 = xmm7[0],zero,zero,zero,xmm7[1],zero,zero,zero,xmm7[2],zero,zero,zero,xmm7[3],zero,zero,zero,xmm7[4],zero,zero,zero,xmm7[5],zero,zero,zero,xmm7[6],zero,zero,zero,xmm7[7],zero,zero,zero
        vpermd %ymm3, %ymm7, %ymm3
        vmovdqu %ymm3, (%rdi,%rax,4)
        addl %r9d, %eax
        vmovmskps %ymm6, %r8d
        popcntl %r8d, %r9d
        vmovq (%rdx,%r8,8), %xmm7
        vpmovzxbd %xmm7, %ymm7    # ymm7 = xmm7[0],zero,zero,zero,xmm7[1],zero,zero,zero,xmm7[2],zero,zero,zero,xmm7[3],zero,zero,zero,xmm7[4],zero,zero,zero,xmm7[5],zero,zero,zero,xmm7[6],zero,zero,zero,xmm7[7],zero,zero,zero
        vpermd %ymm4, %ymm7, %ymm4
        vmovdqu %ymm4, (%rdi,%rax,4)
        addl %r9d, %eax

Lmld_rej_uniform_avx2_asm_next:
        cmpl $0x300, %ecx            # imm = 0x300
        jb Lmld_rej_uniform_avx2_asm_loop

Lmld_rej_uniform_avx2_asm_scalar:
        cmpl $0x100, %eax            # imm = 0x100
        jae Lmld_rej_uniform_avx2_asm_done
        cmpl $0x345, %ecx            # imm = 0x345
        ja Lmld_rej_uniform_avx2_asm_done
        movzwl (%rsi,%rcx), %r8d
        movzbl 0x2(%rsi,%rcx), %r9d
        shll $0x10, %r9d
        orl %r9d, %r8d
        andl $0x7fffff, %r8d         # imm = 0x7FFFFF
        addl $0x3, %ecx
        cmpl $0x7fe001, %r8d         # imm = 0x7FE001
        jae Lmld_rej_uniform_avx2_asm_scalar
        movl %r8d, (%rdi,%rax,4)
        addl $0x1, %eax
        jmp Lmld_rej_uniform_avx2_asm_scalar

Lmld_rej_uniform_avx2_asm_done:
        vzeroupper
        retq
        .cfi_endproc

MLD_ASM_FN_SIZE(rej_uniform_avx2_asm)

#endif /* MLD_SYS_X86_64_AVX2 && MLD_ARITH_BACKEND_X86_64_DEFAULT && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
