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
/* simpasm: header-end */

        /* Parameters */
        a_ptr           .req x0     // Input polynomial
        B               .req w1     // Input norm bound

        count           .req x2

        /* Vector register assignments */
        maxabs          .req v21

.text
.global MLD_ASM_NAMESPACE(poly_chknorm_aarch64_asm)
.balign 4
MLD_ASM_FN_SYMBOL(poly_chknorm_aarch64_asm)
        // Initialize the running maximum.
        movi maxabs.16b, #0

        mov count, #(64/4)

mld_poly_chknorm_loop:
        ldp q0, q1, [a_ptr]
        ldp q2, q3, [a_ptr, #32]
        add a_ptr, a_ptr, #64

        abs v0.4s, v0.4s
        abs v1.4s, v1.4s
        abs v2.4s, v2.4s
        abs v3.4s, v3.4s

        umax v0.4s, v0.4s, v1.4s
        umax v1.4s, v2.4s, v3.4s
        umax v0.4s, v0.4s, v1.4s

        umax maxabs.4s, maxabs.4s, v0.4s

        subs count, count, #1
        b.ne mld_poly_chknorm_loop

        umaxv s21, maxabs.4s
        umov w0, v21.s[0]
        cmp w0, B
        cset w0, hs

        ret

        .unreq a_ptr
        .unreq B
        .unreq count
        .unreq maxabs
/* simpasm: footer-start */
#endif /* MLD_SYS_AARCH64_NEON && MLD_ARITH_BACKEND_AARCH64 && \
          !MLD_CONFIG_MULTILEVEL_NO_SHARED */
