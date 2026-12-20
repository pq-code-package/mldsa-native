/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */
#ifndef MLD_SYMMETRIC_H
#define MLD_SYMMETRIC_H

#include "cbmc.h"
#include "common.h"

#include MLD_FIPS202_HEADER_FILE
#if !defined(MLD_CONFIG_SERIAL_FIPS202_ONLY)
#include MLD_FIPS202X4_HEADER_FILE
#endif

/*
 * MLD_FIPS202_CALL and MLD_FIPS202X4_CALL return 0 if the FIPS202 call
 * succeeded and MLD_ERR_FIPS202_FAIL if it failed.
 *
 * FIPS202 functions are expected to return 0 on success and non-zero on
 * failure. Custom FIPS202 implementations without MLD_CONFIG_FIPS202_CAN_FAIL
 * are the exception: their functions are expected to return void, as they
 * cannot fail, so their calls are always treated as successful.
 *
 * A custom implementation that returns error codes but does not set
 * MLD_CONFIG_FIPS202_CAN_FAIL would have its errors silently ignored. To
 * prevent this, its calls are wrapped in (1 ? (call) : (void)0), which makes
 * the compiler report any call that does not return void (GCC and clang
 * report it with -Wpedantic). With -Wpedantic -Werror, such an implementation
 * therefore fails to build instead of silently ignoring its errors.
 */
#if defined(MLD_CONFIG_FIPS202_CUSTOM_HEADER) && \
    !defined(MLD_CONFIG_FIPS202_CAN_FAIL)
#define MLD_FIPS202_CALL(call) ((1 ? (call) : (void)0), 0)
#else
#define MLD_FIPS202_CALL(call) ((call) == 0 ? 0 : MLD_ERR_FIPS202_FAIL)
#endif

#if defined(MLD_CONFIG_FIPS202X4_CUSTOM_HEADER) && \
    !defined(MLD_CONFIG_FIPS202_CAN_FAIL)
#define MLD_FIPS202X4_CALL(call) ((1 ? (call) : (void)0), 0)
#else
#define MLD_FIPS202X4_CALL(call) ((call) == 0 ? 0 : MLD_ERR_FIPS202_FAIL)
#endif

#define MLD_STREAM128_BLOCKBYTES SHAKE128_RATE
#define MLD_STREAM256_BLOCKBYTES SHAKE256_RATE

#define mld_xof256_ctx mld_shake256ctx
#define mld_xof256_init(CTX) MLD_FIPS202_CALL(mld_shake256_init(CTX))

#define mld_xof256_absorb_once(CTX, IN, INBYTES)                \
  (MLD_FIPS202_CALL(mld_shake256_absorb(CTX, IN, INBYTES)) != 0 \
       ? MLD_ERR_FIPS202_FAIL                                   \
       : MLD_FIPS202_CALL(mld_shake256_finalize(CTX)))

#define mld_xof256_release(CTX) MLD_FIPS202_CALL(mld_shake256_release(CTX))
#define mld_xof256_squeezeblocks(OUT, OUTBLOCKS, STATE) \
  MLD_FIPS202_CALL(                                     \
      mld_shake256_squeeze(OUT, (OUTBLOCKS) * SHAKE256_RATE, STATE))

#define mld_xof256_absorb(CTX, IN, INBYTES) \
  MLD_FIPS202_CALL(mld_shake256_absorb(CTX, IN, INBYTES))
#define mld_xof256_finalize(CTX) MLD_FIPS202_CALL(mld_shake256_finalize(CTX))
#define mld_xof256_squeeze(OUT, OUTLEN, CTX) \
  MLD_FIPS202_CALL(mld_shake256_squeeze(OUT, OUTLEN, CTX))
#define mld_xof256(OUT, OUTLEN, IN, INBYTES) \
  MLD_FIPS202_CALL(mld_shake256(OUT, OUTLEN, IN, INBYTES))

#define mld_xof128_ctx mld_shake128ctx
#define mld_xof128_init(CTX) MLD_FIPS202_CALL(mld_shake128_init(CTX))

#define mld_xof128_absorb_once(CTX, IN, INBYTES)                \
  (MLD_FIPS202_CALL(mld_shake128_absorb(CTX, IN, INBYTES)) != 0 \
       ? MLD_ERR_FIPS202_FAIL                                   \
       : MLD_FIPS202_CALL(mld_shake128_finalize(CTX)))

#define mld_xof128_release(CTX) MLD_FIPS202_CALL(mld_shake128_release(CTX))
#define mld_xof128_squeezeblocks(OUT, OUTBLOCKS, STATE) \
  MLD_FIPS202_CALL(                                     \
      mld_shake128_squeeze(OUT, (OUTBLOCKS) * SHAKE128_RATE, STATE))

#define mld_xof256_x4_ctx mld_shake256x4ctx
#define mld_xof256_x4_init(CTX) MLD_FIPS202X4_CALL(mld_shake256x4_init((CTX)))
#define mld_xof256_x4_absorb(CTX, IN, INBYTES)                           \
  MLD_FIPS202X4_CALL(mld_shake256x4_absorb_once((CTX), (IN)[0], (IN)[1], \
                                                (IN)[2], (IN)[3], (INBYTES)))
#define mld_xof256_x4_squeezeblocks(BUF, NBLOCKS, CTX) \
  MLD_FIPS202X4_CALL(mld_shake256x4_squeezeblocks(     \
      (BUF)[0], (BUF)[1], (BUF)[2], (BUF)[3], (NBLOCKS), (CTX)))
#define mld_xof256_x4_release(CTX) \
  MLD_FIPS202X4_CALL(mld_shake256x4_release((CTX)))

#define mld_xof128_x4_ctx mld_shake128x4ctx
#define mld_xof128_x4_init(CTX) MLD_FIPS202X4_CALL(mld_shake128x4_init((CTX)))
#define mld_xof128_x4_absorb(CTX, IN, INBYTES)                           \
  MLD_FIPS202X4_CALL(mld_shake128x4_absorb_once((CTX), (IN)[0], (IN)[1], \
                                                (IN)[2], (IN)[3], (INBYTES)))
#define mld_xof128_x4_squeezeblocks(BUF, NBLOCKS, CTX) \
  MLD_FIPS202X4_CALL(mld_shake128x4_squeezeblocks(     \
      (BUF)[0], (BUF)[1], (BUF)[2], (BUF)[3], (NBLOCKS), (CTX)))
#define mld_xof128_x4_release(CTX) \
  MLD_FIPS202X4_CALL(mld_shake128x4_release((CTX)))

#endif /* !MLD_SYMMETRIC_H */
