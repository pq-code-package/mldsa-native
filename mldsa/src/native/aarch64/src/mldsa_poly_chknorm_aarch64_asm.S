/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */
/*yaml
  Name: poly_chknorm_aarch64_asm
  Description: AArch64 infinity-norm bound check on polynomial coefficients
  Signature: int mld_poly_chknorm_aarch64_asm(const int32_t a[256], int64_t B)
  ABI:
    Architecture: aarch64
    CallingConvention: AAPCS64
    Features: [NEON]
    x0:
      type: buffer
      size_bytes: 1024
      permissions: read-only
      c_parameter: const int32_t a[256]
      description: Input polynomial (256 x int32_t)
    x1:
      type: scalar
      c_parameter: int64_t B
      description: Norm bound
      test_with: 131072  # representative non-negative bound (1 << 17)
*/

#include "../../../common.h"

#if defined(MLD_SYS_AARCH64_NEON) && \
    defined(MLD_ARITH_BACKEND_AARCH64) && !defined(MLD_CONFIG_MULTILEVEL_NO_SHARED)

/*
 * WARNING: This file is auto-derived from the mldsa-native source file
 *   dev/aarch64_opt/src/mldsa_poly_chknorm_aarch64_asm.S using scripts/simpasm. Do not modify it directly.
 */

.text
.balign 4
.global MLD_ASM_NAMESPACE(poly_chknorm_aarch64_asm)
MLD_ASM_FN_SYMBOL(poly_chknorm_aarch64_asm)

        .cfi_startproc
        movi v21.16b, #0x0
        mov x2, #0x10               // =16

Lmld_poly_chknorm_loop:
        ldp q0, q1, [x0]
        ldp q2, q3, [x0, #0x20]
        add x0, x0, #0x40
        abs v0.4s, v0.4s
        abs v1.4s, v1.4s
        abs v2.4s, v2.4s
        abs v3.4s, v3.4s
        umax v0.4s, v0.4s, v1.4s
        umax v1.4s, v2.4s, v3.4s
        umax v0.4s, v0.4s, v1.4s
        umax v21.4s, v21.4s, v0.4s
        subs x2, x2, #0x1
        b.ne Lmld_poly_chknorm_loop
        umaxv s21, v21.4s
        mov w0, v21.s[0]
        cmp w0, w1
        cset w0, hs
        ret
        .cfi_endproc

MLD_ASM_FN_SIZE(poly_chknorm_aarch64_asm)

#endif /* MLD_SYS_AARCH64_NEON && MLD_ARITH_BACKEND_AARCH64 && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */

#if defined(__ELF__)
.section .note.GNU-stack,"",%progbits
#endif
