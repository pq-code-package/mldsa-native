/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*
 * Custom FIPS202 header for test/src/test_fips202_fail.c.
 *
 * It uses the FIPS202 implementation shipped with mldsa-native, but lets the
 * test make any call fail, including the init and release functions. See
 * MLD_CONFIG_FIPS202_CAN_FAIL.
 */

#ifndef MLD_TEST_FIPS202_FAIL_FIPS202_H
#define MLD_TEST_FIPS202_FAIL_FIPS202_H

#include "../../mldsa/src/fips202/fips202.h"

/* Return non-zero if the current FIPS202 call should fail before or after
 * running; defined in test/src/test_fips202_fail.c. */
int mld_test_fips202_fail_before(void);
int mld_test_fips202_fail_after(void);

#define MLD_TEST_FIPS202_CALL(call)     \
  (mld_test_fips202_fail_before()  ? -1 \
   : (call) != 0                   ? -1 \
   : mld_test_fips202_fail_after() ? -1 \
                                   : 0)

#undef mld_shake128_init
#define mld_shake128_init(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128_init)(state))

#undef mld_shake128_absorb
#define mld_shake128_absorb(state, in, inlen) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128_absorb)(state, in, inlen))

#undef mld_shake128_finalize
#define mld_shake128_finalize(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128_finalize)(state))

#undef mld_shake128_squeeze
#define mld_shake128_squeeze(out, outlen, state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128_squeeze)(out, outlen, state))

#undef mld_shake128_release
#define mld_shake128_release(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128_release)(state))

#undef mld_shake256_init
#define mld_shake256_init(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256_init)(state))

#undef mld_shake256_absorb
#define mld_shake256_absorb(state, in, inlen) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256_absorb)(state, in, inlen))

#undef mld_shake256_finalize
#define mld_shake256_finalize(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256_finalize)(state))

#undef mld_shake256_squeeze
#define mld_shake256_squeeze(out, outlen, state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256_squeeze)(out, outlen, state))

#undef mld_shake256_release
#define mld_shake256_release(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256_release)(state))

#undef mld_shake256
#define mld_shake256(out, outlen, in, inlen) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256)(out, outlen, in, inlen))

#endif /* !MLD_TEST_FIPS202_FAIL_FIPS202_H */
