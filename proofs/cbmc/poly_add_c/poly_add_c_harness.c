// Copyright (c) The mldsa-native project authors
// SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

#include "poly.h"
void mld_poly_add_c(mld_poly *r, const mld_poly *b);

void harness(void)
{
  mld_poly *r, *b;
  mld_poly_add_c(r, b);
}
