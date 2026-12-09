/*
 * Copyright (c) The mlkem-native project authors
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

#include "../../../mldsa/src/sys.h"

#if defined(MLD_SYS_X86_64) && defined(MLD_SYSV_ABI_SUPPORTED)

/*
 * x86_64 (System V) selftest stubs.
 *
 * Each function clobbers exactly one callee-saved register and returns.
 * `not %rN` flips every bit of an integer GPR; the result is guaranteed
 * to differ from the input random value.
 */

#if defined(__ELF__)
.section .note.GNU-stack,"",@progbits
#endif

.text

/* Emit a global label (Apple wants a leading underscore) and a one-line
 * body. Mirrors the corrupter macros in selftest_aarch64.S /
 * selftest_armv81m.S. */
.macro define_corrupter name, body
#ifdef MLD_SYS_APPLE
.global _\name
_\name:
#else
.global \name
\name:
#endif
        \body
        ret
.endm

define_corrupter selftest_x86_64_noop
define_corrupter selftest_x86_64_corrupt_rbx, "notq %rbx"
define_corrupter selftest_x86_64_corrupt_rbp, "notq %rbp"
define_corrupter selftest_x86_64_corrupt_r12, "notq %r12"
define_corrupter selftest_x86_64_corrupt_r13, "notq %r13"
define_corrupter selftest_x86_64_corrupt_r14, "notq %r14"
define_corrupter selftest_x86_64_corrupt_r15, "notq %r15"

#endif /* MLD_SYS_X86_64 && MLD_SYSV_ABI_SUPPORTED */
