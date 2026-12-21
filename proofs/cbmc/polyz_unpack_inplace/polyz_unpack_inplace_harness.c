// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

#include "poly_kl.h"


// Prototype for the function under test
#define mld_polyz_unpack_inplace MLD_ADD_PARAM_SET(mld_polyz_unpack_inplace)
void mld_polyz_unpack_inplace(mld_poly *r);


void harness(void)
{
/* mld_polyz_unpack_inplace is only defined with MLD_CONFIG_REDUCE_RAM */
#if defined(MLD_CONFIG_REDUCE_RAM)
  mld_poly *r;
  mld_polyz_unpack_inplace(r);
#endif
}
