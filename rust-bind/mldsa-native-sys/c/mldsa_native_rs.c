/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*
 * Check each inclusion against mldsa_native.h, from which autogen generates
 * the Rust declarations.
 */
#define MLD_CHECK_APIS

/*
 * With more than one parameter set, build.rs sets RUST_BIND_CONFIG_MULTILEVEL
 * and this is a multilevel build: the first enabled parameter set emits the
 * level-independent code, and headers shared between inclusions are kept
 * until the end of this unit. With one parameter set, it is a plain build,
 * as mldsa_native_config.h recommends.
 */
#if defined(RUST_BIND_CONFIG_MULTILEVEL)
#define MLD_CONFIG_MULTILEVEL_WITH_SHARED
#define MLD_CONFIG_MONOBUILD_KEEP_SHARED_HEADERS
#endif

#if defined(RUST_BIND_CONFIG_MLDSA44)
#define MLD_CONFIG_PARAMETER_SET 44
#include "mldsa_native.c"
#undef MLD_CONFIG_PARAMETER_SET
#undef MLD_CONFIG_MULTILEVEL_WITH_SHARED
#define MLD_CONFIG_MULTILEVEL_NO_SHARED
#endif /* RUST_BIND_CONFIG_MLDSA44 */

#if defined(RUST_BIND_CONFIG_MLDSA65)
#define MLD_CONFIG_PARAMETER_SET 65
#include "mldsa_native.c"
#undef MLD_CONFIG_PARAMETER_SET
#undef MLD_CONFIG_MULTILEVEL_WITH_SHARED
#define MLD_CONFIG_MULTILEVEL_NO_SHARED
#endif /* RUST_BIND_CONFIG_MLDSA65 */

#if defined(RUST_BIND_CONFIG_MLDSA87)
#define MLD_CONFIG_PARAMETER_SET 87
#include "mldsa_native.c"
#undef MLD_CONFIG_PARAMETER_SET
#endif

/* CFLAGS must not replace mldsa_native_rs_config.h. */
#if !defined(RUST_BIND_CONFIG_H)
#error mldsa-native-sys must be built with mldsa_native_rs_config.h
#endif
