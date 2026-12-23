(*
 * Copyright (c) The mldsa-native project authors
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Functional correctness of small_narrow:                                   *)
(* Conversion of a polynomial to 16-bit coefficients                         *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/base.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_small_ntt_specs.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_utils.ml";;

(**** print_literal_from_elf "x86_64/mldsa/mldsa_small_narrow_avx2_asm.o";;
 ****)

let mldsa_small_narrow_mc = define_assert_from_elf "mldsa_small_narrow_mc" "x86_64/mldsa/mldsa_small_narrow_avx2_asm.o"
(*** BYTECODE START ***)
[
  0xf3; 0x0f; 0x1e; 0xfa;  (* ENDBR64 *)
  0x48; 0xb8; 0x00; 0x01; 0x04; 0x05; 0x08; 0x09; 0x0c; 0x0d;
                           (* MOV (% rax) (Imm64 (word 940136352262127872)) *)
  0xc4; 0xe1; 0xf9; 0x6e; 0xc0;
                           (* VMOVQ (%_% xmm0) (% rax) *)
  0x48; 0xb8; 0x02; 0x03; 0x06; 0x07; 0x0a; 0x0b; 0x0e; 0x0f;
                           (* MOV (% rax) (Imm64 (word 1084816697938281218)) *)
  0xc4; 0xe3; 0xf9; 0x22; 0xc0; 0x01;
                           (* VPINSRQ (%_% xmm0) (%_% xmm0) (% rax) (Imm8 (word 1)) *)
  0xc4; 0xe3; 0x7d; 0x38; 0xc0; 0x01;
                           (* VINSERTI128 (%_% ymm0) (%_% ymm0) (%_% xmm0) (Imm8 (word 1)) *)
  0xc5; 0xfd; 0x6f; 0x4f; 0x20;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,32))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x0f; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,0))) (Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x0f;  (* VMOVDQA (Memop Word256 (%% (rdi,0))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x4f; 0x60;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,96))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x4f; 0x40; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,64))) (Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x4f; 0x20;
                           (* VMOVDQA (Memop Word256 (%% (rdi,32))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,160))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x80; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,128)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x4f; 0x40;
                           (* VMOVDQA (Memop Word256 (%% (rdi,64))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,224))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0xc0; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,192)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x4f; 0x60;
                           (* VMOVDQA (Memop Word256 (%% (rdi,96))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,288))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x00; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,256)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x80; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,128))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,352))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x40; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,320)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,160))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,416))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x80; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,384)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xc0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,192))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,480))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0xc0; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,448)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,224))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x20; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,544))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x00; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,512)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x00; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,256))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x60; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,608))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x40; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,576)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,288))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xa0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,672))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x80; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,640)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x40; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,320))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xe0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,736))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0xc0; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,704)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,352))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x20; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,800))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x00; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,768)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0x80; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,384))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0x60; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,864))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x40; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,832)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,416))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xa0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,928))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0x80; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,896)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xc0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,448))) (%_% ymm1) *)
  0xc5; 0xfd; 0x6f; 0x8f; 0xe0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm1) (Memop Word256 (%% (rdi,992))) *)
  0xc5; 0xf5; 0x72; 0xf1; 0x10;
                           (* VPSLLD (%_% ymm1) (%_% ymm1) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x75; 0x0e; 0x8f; 0xc0; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm1) (%_% ymm1) (Memop Word256 (%% (rdi,960)))
(Imm8 (word 85)) *)
  0xc4; 0xe2; 0x75; 0x00; 0xc8;
                           (* VPSHUFB (%_% ymm1) (%_% ymm1) (%_% ymm0) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xc9; 0xd8;
                           (* VPERMQ (%_% ymm1) (%_% ymm1) (Imm8 (word 216)) *)
  0xc5; 0xfd; 0x7f; 0x8f; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,480))) (%_% ymm1) *)
  0xc5; 0xf8; 0x77;        (* VZEROUPPER *)
  0xc3                     (* RET *)
];;
(*** BYTECODE END ***)

let mldsa_small_narrow_tmc = define_trimmed "mldsa_small_narrow_tmc" mldsa_small_narrow_mc;;
let MLDSA_SMALL_NARROW_TMC_EXEC = X86_MK_CORE_EXEC_RULE mldsa_small_narrow_tmc;;

let LENGTH_MLDSA_SMALL_NARROW_TMC =
  REWRITE_CONV[mldsa_small_narrow_tmc] `LENGTH mldsa_small_narrow_tmc`
  |> CONV_RULE(RAND_CONV LENGTH_CONV);;

let MLDSA_SMALL_NARROW_POSTAMBLE_LENGTH = new_definition
  `MLDSA_SMALL_NARROW_POSTAMBLE_LENGTH = 1`;;

let MLDSA_SMALL_NARROW_CORE_END = new_definition
  `MLDSA_SMALL_NARROW_CORE_END =
     LENGTH mldsa_small_narrow_tmc - MLDSA_SMALL_NARROW_POSTAMBLE_LENGTH`;;

let LENGTH_SIMPLIFY_CONV =
  REWRITE_CONV[LENGTH_MLDSA_SMALL_NARROW_TMC;
              MLDSA_SMALL_NARROW_CORE_END;
              MLDSA_SMALL_NARROW_POSTAMBLE_LENGTH] THENC
  NUM_REDUCE_CONV THENC REWRITE_CONV [ADD_0];;

(* ------------------------------------------------------------------------- *)
(* Core correctness theorem                                                  *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_NARROW_CORRECT = prove
 (`!a x pc.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_narrow_tmc) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) (BUTLAST mldsa_small_narrow_tmc) /\
                  read RIP s = word pc /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256 ==> abs(ival(x i)) <= &3328) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i))
             (\s. read RIP s = word(pc + MLDSA_SMALL_NARROW_CORE_END) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes16(word_add a (word(2 * i)))) s in
                        ival zi = ival(x i) /\ abs(ival zi) <= &3328))
             (MAYCHANGE [events] ,,
              MAYCHANGE [ZMM0; ZMM1; ZMM2; ZMM3; ZMM4; ZMM5; ZMM6; ZMM7;
                         ZMM8; ZMM9; ZMM10; ZMM11; ZMM12; ZMM13; ZMM14;
                         ZMM15] ,,
              MAYCHANGE [RIP] ,, MAYCHANGE [RAX] ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  CONV_TAC LENGTH_SIMPLIFY_CONV THEN
  MAP_EVERY X_GEN_TAC [`a:int64`; `x:num->int32`; `pc:num`] THEN
  REWRITE_TAC[C_ARGUMENTS; NONOVERLAPPING_CLAUSES;
              fst MLDSA_SMALL_NARROW_TMC_EXEC] THEN
  DISCH_THEN(REPEAT_TCL CONJUNCTS_THEN ASSUME_TAC) THEN
  GLOBALIZE_PRECONDITION_TAC THEN
  CONV_TAC(RATOR_CONV(LAND_CONV(ONCE_DEPTH_CONV EXPAND_CASES_CONV))) THEN
  CONV_TAC NUM_REDUCE_CONV THEN REPEAT STRIP_TAC THEN
  GHOST_INTRO_TAC `init_ymm0:int256` `read YMM0` THEN
  ENSURES_INIT_TAC "s0" THEN
  MP_TAC(end_itlist CONJ (map (fun n -> READ_MEMORY_MERGE_CONV 3
            (subst[mk_small_numeral(32*n),`n:num`]
                  `read (memory :> bytes256(word_add a (word n))) s0`))
            (0--31))) THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS [`read (memory :> bytes32 a) s = x`] THEN
  STRIP_TAC THEN

  (let step = X86_STEPS_TAC MLDSA_SMALL_NARROW_TMC_EXEC
   and simplify = SIMD_SIMPLIFY_TAC
     [WORD_SUBWORD_SHL_16; WORD_JOIN_BYTES_32] in
   MAP_UNTIL_TARGET_PC (fun n -> step [n] THEN simplify) 1) THEN
  ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN

  REPEAT(FIRST_X_ASSUM(STRIP_ASSUME_TAC o
     CONV_RULE(SIMD_SIMPLIFY_CONV[]) o
     CONV_RULE(READ_MEMORY_SPLIT_CONV 4) o
     check (can (term_match [] `read qqq s:int256 = xxx`) o concl))) THEN
  CONV_TAC(ONCE_DEPTH_CONV EXPAND_CASES_CONV THENC
           ONCE_DEPTH_CONV NUM_MULT_CONV) THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS [`read c s = x`] THEN
  CONV_TAC(ONCE_DEPTH_CONV let_CONV) THEN
  ASM_SIMP_TAC[IVAL_WORD_SUBWORD_LOW; ARITH;
               INT_ARITH `x:int <= &3328 ==> x <= &32767`]);;

(* ------------------------------------------------------------------------- *)
(* Subroutine correctness theorem (includes return)                          *)
(* NOTE: This must be kept in sync with the CBMC specification               *)
(* in mldsa/src/native/x86_64/src/arith_native_x86_64.h                      *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_NARROW_NOIBT_SUBROUTINE_CORRECT = prove
 (`!a x pc stackpointer returnaddress.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_narrow_tmc) (a,1024) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_narrow_tmc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256 ==> abs(ival(x i)) <= &3328) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes16(word_add a (word(2 * i)))) s in
                        ival zi = ival(x i) /\ abs(ival zi) <= &3328))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_narrow_tmc
    (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_NARROW_CORRECT));;

let MLDSA_SMALL_NARROW_SUBROUTINE_CORRECT = prove
 (`!a x pc stackpointer returnaddress.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_narrow_mc) (a,1024) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_narrow_mc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256 ==> abs(ival(x i)) <= &3328) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes16(word_add a (word(2 * i)))) s in
                        ival zi = ival(x i) /\ abs(ival zi) <= &3328))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  MATCH_ACCEPT_TAC(ADD_IBT_RULE MLDSA_SMALL_NARROW_NOIBT_SUBROUTINE_CORRECT));;

(* ========================================================================= *)
(* Constant-time and memory safety proof.                                    *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/consttime.ml";;
needs "mldsa_native/x86_64/proofs/subroutine_signatures.ml";;

let full_spec,public_vars = mk_safety_spec
    ~keep_maychanges:true
    (assoc "mldsa_small_narrow_x86" subroutine_signatures)
    (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_NARROW_CORRECT)
    MLDSA_SMALL_NARROW_TMC_EXEC;;

let MLDSA_SMALL_NARROW_SAFE = time prove
 (full_spec,
  PROVE_SAFETY_SPEC_TAC ~public_vars:public_vars MLDSA_SMALL_NARROW_TMC_EXEC);;

let MLDSA_SMALL_NARROW_NOIBT_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a pc stackpointer returnaddress.
          aligned 32 a /\
          nonoverlapping (word pc,LENGTH mldsa_small_narrow_tmc) (a,1024) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_narrow_tmc /\
                    read RIP s = word pc /\
                    read RSP s = stackpointer /\
                    read (memory :> bytes64 stackpointer) s = returnaddress /\
                    C_ARGUMENTS [a] s /\
                    read events s = e)
               (\s. read RIP s = returnaddress /\
                    read RSP s = word_add stackpointer (word 8) /\
                    (exists e2.
                         read events s = APPEND e2 e /\
                         e2 = f_events a pc stackpointer returnaddress /\
                         memaccess_inbounds e2 [a,1024; stackpointer,8]
                                               [a,1024; stackpointer,8]))
               (\s s'. true)`,
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_narrow_tmc MLDSA_SMALL_NARROW_SAFE THEN
  DISCHARGE_SAFETY_PROPERTY_TAC);;

let MLDSA_SMALL_NARROW_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a pc stackpointer returnaddress.
          aligned 32 a /\
          nonoverlapping (word pc,LENGTH mldsa_small_narrow_mc) (a,1024) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_narrow_mc /\
                    read RIP s = word pc /\
                    read RSP s = stackpointer /\
                    read (memory :> bytes64 stackpointer) s = returnaddress /\
                    C_ARGUMENTS [a] s /\
                    read events s = e)
               (\s. read RIP s = returnaddress /\
                    read RSP s = word_add stackpointer (word 8) /\
                    (exists e2.
                         read events s = APPEND e2 e /\
                         e2 = f_events a pc stackpointer returnaddress /\
                         memaccess_inbounds e2 [a,1024; stackpointer,8]
                                               [a,1024; stackpointer,8]))
               (\s s'. true)`,
  MATCH_ACCEPT_TAC(ADD_IBT_RULE MLDSA_SMALL_NARROW_NOIBT_SUBROUTINE_SAFE));;
