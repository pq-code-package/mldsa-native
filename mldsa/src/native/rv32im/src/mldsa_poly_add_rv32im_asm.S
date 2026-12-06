/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*
 * RV32-IM ML-DSA polynomial addition. Computes
 *
 *     r[i] = r[i] + b[i]
 *
 * for 0 <= i < 256, in place in r, without modular reduction. The caller
 * guarantees that no sum overflows int32. The routine processes four
 * coefficients per loop iteration and stores them at the end of the
 * iteration.
 */

/*yaml
  Name: poly_add_rv32im_asm
  Description: RV32IM polynomial addition without reduction
  Signature: void mld_poly_add_rv32im_asm(int32_t r[256], const int32_t b[256])
  ABI:
    Architecture: riscv32
    CallingConvention: ILP32
    Features: [RV32M]
    a0:
      type: buffer
      size_bytes: 1024
      permissions: read/write
      c_parameter: int32_t r[256]
      description: Input/output polynomial
    a1:
      type: buffer
      size_bytes: 1024
      permissions: read-only
      c_parameter: const int32_t b[256]
      description: Polynomial to add
*/

#include "../../../common.h"
#if defined(MLD_SYS_RISCV32_M) && defined(MLD_ARITH_BACKEND_RV32IM) && \
    !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)
        /* Without linker relaxation, GNU as resolves the branches to .L
         * labels and leaves no relocations in the kernel. It uses the
         * setting in force at the end of the file, so keep this outside
         * the push/pop below. */
        .option norelax
        /* Keep RV32IMC builds byte-identical to the verified RV32IM code. */
        .option push
        .option norvc

/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/riscv32/src/mldsa_poly_add_rv32im_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(poly_add_rv32im_asm)
MLD_ASM_FN_SYMBOL(poly_add_rv32im_asm)

        .cfi_startproc
        addi a2, a0, 0x400

.Lmld_poly_add_rv32im_loop:
        lw t0, 0x0(a0)
        lw a3, 0x0(a1)
        lw t1, 0x4(a0)
        lw a4, 0x4(a1)
        lw t2, 0x8(a0)
        lw a5, 0x8(a1)
        lw t3, 0xc(a0)
        lw a6, 0xc(a1)
        add t0, t0, a3
        add t1, t1, a4
        add t2, t2, a5
        add t3, t3, a6
        sw t0, 0x0(a0)
        sw t1, 0x4(a0)
        sw t2, 0x8(a0)
        sw t3, 0xc(a0)
        addi a0, a0, 0x10
        addi a1, a1, 0x10
        bne a0, a2, .Lmld_poly_add_rv32im_loop
        ret
        .cfi_endproc

MLD_ASM_FN_SIZE(poly_add_rv32im_asm)

        .option pop
#endif /* MLD_SYS_RISCV32_M && MLD_ARITH_BACKEND_RV32IM && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
