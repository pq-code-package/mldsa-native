// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

#include "sign.h"

int mld_challenge_small_to_ntt(
    mld_poly *cp, const uint8_t challenge_bytes[MLDSA_CTILDEBYTES]);

void harness(void)
{
  mld_poly *cp;
  uint8_t *challenge_bytes;
  int r;
  r = mld_challenge_small_to_ntt(cp, challenge_bytes);
}
