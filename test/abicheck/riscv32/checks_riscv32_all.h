/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*
 * WARNING: This file is auto-generated from scripts/autogen
 *          in the mldsa-native repository.
 *          Do not modify it directly.
 */


#ifndef MLD_TEST_ABICHECK_CHECKS_RISCV32_ALL_H
#define MLD_TEST_ABICHECK_CHECKS_RISCV32_ALL_H

#include <stddef.h>
#include "../abicheck_common.h"

#if defined(MLD_SYS_RISCV32)

#if defined(MLD_SYS_RISCV32_M)
int check_intt_rv32im_fastmul_asm(void);
int check_intt_rv32im_slowmul_asm(void);
int check_ntt_rv32im_fastmul_asm(void);
int check_ntt_rv32im_slowmul_asm(void);
int check_poly_chknorm_rv32im_asm(void);
int check_poly_decompose_32_rv32im_asm(void);
int check_poly_decompose_88_rv32im_asm(void);
int check_poly_pointwise_montgomery_rv32im_asm(void);
int check_poly_use_hint_32_rv32im_asm(void);
int check_poly_use_hint_88_rv32im_asm(void);
#endif /* MLD_SYS_RISCV32_M */
#if defined(MLD_SYS_RISCV32_M)
#if defined(MLD_SYS_LITTLE_ENDIAN)
int check_rej_uniform_rv32im_asm(void);
#endif
#endif

static const abicheck_entry_t all_checks[] = {
#if defined(MLD_SYS_RISCV32_M)
    {"intt_rv32im_fastmul_asm", check_intt_rv32im_fastmul_asm},
    {"intt_rv32im_slowmul_asm", check_intt_rv32im_slowmul_asm},
    {"ntt_rv32im_fastmul_asm", check_ntt_rv32im_fastmul_asm},
    {"ntt_rv32im_slowmul_asm", check_ntt_rv32im_slowmul_asm},
    {"poly_chknorm_rv32im_asm", check_poly_chknorm_rv32im_asm},
    {"poly_decompose_32_rv32im_asm", check_poly_decompose_32_rv32im_asm},
    {"poly_decompose_88_rv32im_asm", check_poly_decompose_88_rv32im_asm},
    {"poly_pointwise_montgomery_rv32im_asm",
     check_poly_pointwise_montgomery_rv32im_asm},
    {"poly_use_hint_32_rv32im_asm", check_poly_use_hint_32_rv32im_asm},
    {"poly_use_hint_88_rv32im_asm", check_poly_use_hint_88_rv32im_asm},
#endif /* MLD_SYS_RISCV32_M */
#if defined(MLD_SYS_RISCV32_M)
#if defined(MLD_SYS_LITTLE_ENDIAN)
    {"rej_uniform_rv32im_asm", check_rej_uniform_rv32im_asm},
#endif
#endif
    {NULL, NULL} /* Sentinel */
};

#endif /* MLD_SYS_RISCV32 */

#endif /* !MLD_TEST_ABICHECK_CHECKS_RISCV32_ALL_H */
