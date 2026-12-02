// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

#include "fips202/fips202x4.h"

void harness(void)
{
#if !defined(MLD_CONFIG_REDUCE_RAM)
  mld_shake128x4ctx *s;
  int r;

  r = mld_shake128x4_release(s);
#endif /* !MLD_CONFIG_REDUCE_RAM */
}
