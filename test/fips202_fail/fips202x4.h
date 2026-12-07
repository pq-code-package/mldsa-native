/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */

/*
 * Custom FIPS202-x4 header for test/src/test_fips202_fail.c; see fips202.h
 * in this directory.
 */

#ifndef MLD_TEST_FIPS202_FAIL_FIPS202X4_H
#define MLD_TEST_FIPS202_FAIL_FIPS202X4_H

#include "../../mldsa/src/fips202/fips202x4.h"
#include "fips202.h"

#if !defined(MLD_CONFIG_SERIAL_FIPS202_ONLY)
#undef mld_shake128x4_init
#define mld_shake128x4_init(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128x4_init)(state))

#undef mld_shake128x4_absorb_once
#define mld_shake128x4_absorb_once(state, in0, in1, in2, in3, inlen) \
  MLD_TEST_FIPS202_CALL(                                             \
      MLD_NAMESPACE(shake128x4_absorb_once)(state, in0, in1, in2, in3, inlen))

#undef mld_shake128x4_squeezeblocks
#define mld_shake128x4_squeezeblocks(out0, out1, out2, out3, nblocks, state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128x4_squeezeblocks)(             \
      out0, out1, out2, out3, nblocks, state))

#undef mld_shake128x4_release
#define mld_shake128x4_release(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake128x4_release)(state))

#undef mld_shake256x4_init
#define mld_shake256x4_init(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256x4_init)(state))

#undef mld_shake256x4_absorb_once
#define mld_shake256x4_absorb_once(state, in0, in1, in2, in3, inlen) \
  MLD_TEST_FIPS202_CALL(                                             \
      MLD_NAMESPACE(shake256x4_absorb_once)(state, in0, in1, in2, in3, inlen))

#undef mld_shake256x4_squeezeblocks
#define mld_shake256x4_squeezeblocks(out0, out1, out2, out3, nblocks, state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256x4_squeezeblocks)(             \
      out0, out1, out2, out3, nblocks, state))

#undef mld_shake256x4_release
#define mld_shake256x4_release(state) \
  MLD_TEST_FIPS202_CALL(MLD_NAMESPACE(shake256x4_release)(state))
#endif /* !MLD_CONFIG_SERIAL_FIPS202_ONLY */

#endif /* !MLD_TEST_FIPS202_FAIL_FIPS202X4_H */
