/*
 * Copyright (c) The mlkem-native project authors
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

#ifndef MLD_FIPS202_NATIVE_BACKEND_FIPS202_H
#define MLD_FIPS202_NATIVE_BACKEND_FIPS202_H

/*
 * Default FIPS202 backend
 */
#include "../../sys.h"

#if defined(MLD_SYS_AARCH64)
#include "aarch64/backend_fips202_aarch64.h"
#endif

/* The x86_64 backend requires toolchain support for the SysV ABI */
#if defined(MLD_SYS_X86_64) && defined(MLD_SYSV_ABI_SUPPORTED)
#include "x86_64/backend_fips202_x86_64.h"
#endif

/* We do not yet include the FIPS202 backend for Armv8.1-M+MVE by default
 * as it is still experimental and undergoing review. */
/* #if defined(MLD_SYS_ARMV81M_MVE) */
/* #include "armv81m/mve.h" */
/* #endif */

#endif /* !MLD_FIPS202_NATIVE_BACKEND_FIPS202_H */
