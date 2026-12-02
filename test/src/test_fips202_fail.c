/*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
 */
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#include "../../mldsa/mldsa_native.h"
#include "../notrandombytes/notrandombytes.h"
#include "expected_test_vectors.h"
#include "test_common.h"
#include "test_namespace.h"

/*
 * This test checks that we handle failures of a custom FIPS202
 * implementation correctly (see MLD_CONFIG_FIPS202_CAN_FAIL):
 * - The API function returns MLD_ERR_FIPS202_FAIL.
 * - Its output buffers are unmodified or zeroized.
 *
 * It is built with test/configs/test_fips202_fail_config.h, whose custom
 * FIPS202 headers (test/fips202_fail/) wrap mldsa-native's own FIPS202
 * implementation. Each FIPS202 call is made to fail either before it runs,
 * or after it has run and written its outputs and state.
 */

static int fips202_counter = 0;
static int fips202_fail_on_counter = -1;
static int fips202_fail_after_call = 0;
static int fips202_fail_now = 0;

int mld_test_fips202_fail_before(void);
int mld_test_fips202_fail_before(void)
{
  fips202_fail_now = (fips202_counter++ == fips202_fail_on_counter);
  return fips202_fail_now && !fips202_fail_after_call;
}

int mld_test_fips202_fail_after(void);
int mld_test_fips202_fail_after(void)
{
  return fips202_fail_now && fips202_fail_after_call;
}

static void reset_all(void)
{
  fips202_counter = 0;
  fips202_fail_on_counter = -1;
  fips202_fail_after_call = 0;
  fips202_fail_now = 0;
  randombytes_reset();
}

#define OUTPUT_MARKER 0xA5

/* Returns 1 if buf is unmodified (all OUTPUT_MARKER) or zeroized. */
static int unmodified_or_zeroized(const uint8_t *buf, size_t len)
{
  size_t i;
  int unmodified = 1, zeroized = 1;
  for (i = 0; i < len; i++)
  {
    unmodified &= (buf[i] == OUTPUT_MARKER);
    zeroized &= (buf[i] == 0);
  }
  return unmodified || zeroized;
}

/*
 * Run `call` once to count its FIPS202 calls, then twice per FIPS202 call,
 * making that call fail before and after it runs. Before each run, the output
 * buffers out0 and out1 (of lengths len0 and len1; len1 may be 0) are set to
 * OUTPUT_MARKER.
 */
#define TEST_FIPS202_FAILURE(test_name, call, out0, len0, out1, len1)         \
  do                                                                          \
  {                                                                           \
    int num_fips202_calls, i, after, rc;                                      \
    /* First pass: count FIPS202 invocations */                               \
    reset_all();                                                              \
    rc = call;                                                                \
    if (rc != 0)                                                              \
    {                                                                         \
      fprintf(stderr,                                                         \
              "ERROR: %s failed with return code %d (%s) in dry-run\n",       \
              test_name, rc, mld_err_name(rc));                               \
      return 1;                                                               \
    }                                                                         \
    num_fips202_calls = fips202_counter;                                      \
    /* Second pass: test each FIPS202 failure */                              \
    for (after = 0; after < 2; after++)                                       \
      for (i = 0; i < num_fips202_calls; i++)                                 \
      {                                                                       \
        reset_all();                                                          \
        fips202_fail_on_counter = i;                                          \
        fips202_fail_after_call = after;                                      \
        memset((out0), OUTPUT_MARKER, (len0));                                \
        memset((out1), OUTPUT_MARKER, (len1));                                \
        rc = call;                                                            \
        if (rc != MLD_ERR_FIPS202_FAIL)                                       \
        {                                                                     \
          fprintf(                                                            \
              stderr,                                                         \
              "ERROR: %s returned %d (%s) instead of %d (%s) when FIPS202 "   \
              "call %d/%d was instrumented to fail %s running\n",             \
              test_name, rc, mld_err_name(rc), MLD_ERR_FIPS202_FAIL,          \
              mld_err_name(MLD_ERR_FIPS202_FAIL), i + 1, num_fips202_calls,   \
              after ? "after" : "before");                                    \
          return 1;                                                           \
        }                                                                     \
        if (!unmodified_or_zeroized((out0), (len0)) ||                        \
            !unmodified_or_zeroized((out1), (len1)))                          \
        {                                                                     \
          fprintf(stderr,                                                     \
                  "ERROR: %s left an output neither unmodified nor zeroized " \
                  "when FIPS202 call %d/%d was instrumented to fail %s "      \
                  "running\n",                                                \
                  test_name, i + 1, num_fips202_calls,                        \
                  after ? "after" : "before");                                \
          return 1;                                                           \
        }                                                                     \
      }                                                                       \
    printf(                                                                   \
        "FIPS202 failure test for %s PASSED.\n"                               \
        "  Tested %d FIPS202 invocation point(s), failing before and after "  \
        "each\n",                                                             \
        test_name, num_fips202_calls);                                        \
  } while (0)

#if !defined(MLD_CONFIG_NO_KEYPAIR_API)
static int test_keypair_internal_fips202_failure(void)
{
  uint8_t pk[MLDSA_PK_BYTES];
  uint8_t sk[MLDSA_SK_BYTES];

  TEST_FIPS202_FAILURE("keypair_internal",
                       mld_sign_keypair_internal(pk, sk, test_vector_rnd), pk,
                       sizeof(pk), sk, sizeof(sk));
  return 0;
}

#if !defined(MLD_CONFIG_NO_RANDOMIZED_API)
static int test_keypair_fips202_failure(void)
{
  uint8_t pk[MLDSA_PK_BYTES];
  uint8_t sk[MLDSA_SK_BYTES];

  TEST_FIPS202_FAILURE("keypair", mld_sign_keypair(pk, sk), pk, sizeof(pk), sk,
                       sizeof(sk));
  return 0;
}
#endif /* !MLD_CONFIG_NO_RANDOMIZED_API */

static int test_pk_from_sk_fips202_failure(void)
{
  uint8_t pk[MLDSA_PK_BYTES];

  TEST_FIPS202_FAILURE("pk_from_sk", mld_sign_pk_from_sk(pk, test_vector_sk),
                       pk, sizeof(pk), pk, 0);
  return 0;
}
#endif /* !MLD_CONFIG_NO_KEYPAIR_API */

#if !defined(MLD_CONFIG_NO_SIGN_API)
#if !defined(MLD_CONFIG_NO_RANDOMIZED_API)
static int test_signature_fips202_failure(void)
{
  uint8_t sig[MLDSA_SIG_BYTES];

  TEST_FIPS202_FAILURE(
      "signature",
      mld_sign_signature(sig, (const uint8_t *)TEST_VECTOR_MSG,
                         TEST_VECTOR_MSG_LEN, (const uint8_t *)TEST_VECTOR_CTX,
                         TEST_VECTOR_CTX_LEN, test_vector_sk),
      sig, sizeof(sig), sig, 0);
  return 0;
}

static int test_signature_extmu_fips202_failure(void)
{
  uint8_t sig[MLDSA_SIG_BYTES];

  TEST_FIPS202_FAILURE(
      "signature_extmu",
      mld_sign_signature_extmu(sig, test_vector_mu, test_vector_sk), sig,
      sizeof(sig), sig, 0);
  return 0;
}
#endif /* !MLD_CONFIG_NO_RANDOMIZED_API */

static int test_signature_pre_hash_shake256_fips202_failure(void)
{
  uint8_t sig[MLDSA_SIG_BYTES];

  TEST_FIPS202_FAILURE(
      "signature_pre_hash_shake256",
      mld_sign_signature_pre_hash_shake256(
          sig, (const uint8_t *)TEST_VECTOR_MSG, TEST_VECTOR_MSG_LEN,
          (const uint8_t *)TEST_VECTOR_CTX, TEST_VECTOR_CTX_LEN,
          test_vector_rnd, test_vector_sk),
      sig, sizeof(sig), sig, 0);
  return 0;
}
#endif /* !MLD_CONFIG_NO_SIGN_API */

#if !defined(MLD_CONFIG_NO_VERIFY_API)
static int test_verify_fips202_failure(void)
{
  uint8_t unused[1] = {0};

  TEST_FIPS202_FAILURE(
      "verify",
      mld_sign_verify(test_vector_sig, (const uint8_t *)TEST_VECTOR_MSG,
                      TEST_VECTOR_MSG_LEN, (const uint8_t *)TEST_VECTOR_CTX,
                      TEST_VECTOR_CTX_LEN, test_vector_pk),
      unused, 0, unused, 0);
  return 0;
}

static int test_verify_extmu_fips202_failure(void)
{
  uint8_t unused[1] = {0};

  TEST_FIPS202_FAILURE("verify_extmu",
                       mld_sign_verify_extmu(test_vector_sig_extmu,
                                             test_vector_mu, test_vector_pk),
                       unused, 0, unused, 0);
  return 0;
}

static int test_verify_pre_hash_shake256_fips202_failure(void)
{
  uint8_t unused[1] = {0};

  TEST_FIPS202_FAILURE(
      "verify_pre_hash_shake256",
      mld_sign_verify_pre_hash_shake256(
          test_vector_sig_pre_hash_shake256, (const uint8_t *)TEST_VECTOR_MSG,
          TEST_VECTOR_MSG_LEN, (const uint8_t *)TEST_VECTOR_CTX,
          TEST_VECTOR_CTX_LEN, test_vector_pk),
      unused, 0, unused, 0);
  return 0;
}
#endif /* !MLD_CONFIG_NO_VERIFY_API */

/* Prototype for a re-#define'd main, to satisfy -Wmissing-prototypes. */
#if defined(main)
int main(void);
#endif
int main(void)
{
  int r = 0;

#if !defined(MLD_CONFIG_NO_KEYPAIR_API)
  r |= test_keypair_internal_fips202_failure();
#if !defined(MLD_CONFIG_NO_RANDOMIZED_API)
  r |= test_keypair_fips202_failure();
#endif
  r |= test_pk_from_sk_fips202_failure();
#endif /* !MLD_CONFIG_NO_KEYPAIR_API */

#if !defined(MLD_CONFIG_NO_SIGN_API)
#if !defined(MLD_CONFIG_NO_RANDOMIZED_API)
  r |= test_signature_fips202_failure();
  r |= test_signature_extmu_fips202_failure();
#endif
  r |= test_signature_pre_hash_shake256_fips202_failure();
#endif /* !MLD_CONFIG_NO_SIGN_API */

#if !defined(MLD_CONFIG_NO_VERIFY_API)
  r |= test_verify_fips202_failure();
  r |= test_verify_extmu_fips202_failure();
  r |= test_verify_pre_hash_shake256_fips202_failure();
#endif

  return r != 0;
}
