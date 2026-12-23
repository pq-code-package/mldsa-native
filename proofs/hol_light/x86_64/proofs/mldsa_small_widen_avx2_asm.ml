(*
 * Copyright (c) The mldsa-native project authors
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Functional correctness of small_widen:                                    *)
(* Reduction modulo 3329 to the representatives of smallest absolute value,  *)
(* and conversion to 32-bit coefficients                                     *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/base.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_small_ntt_specs.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_utils.ml";;

(**** print_literal_from_elf "x86_64/mldsa/mldsa_small_widen_avx2_asm.o";;
 ****)

let mldsa_small_widen_mc = define_assert_from_elf "mldsa_small_widen_mc" "x86_64/mldsa/mldsa_small_widen_avx2_asm.o"
(*** BYTECODE START ***)
[
  0xf3; 0x0f; 0x1e; 0xfa;  (* ENDBR64 *)
  0xb8; 0x01; 0x0d; 0x01; 0x0d;
                           (* MOV (% eax) (Imm32 (word 218172673)) *)
  0xc5; 0xf9; 0x6e; 0xc0;  (* VMOVD (%_% xmm0) (% eax) *)
  0xc4; 0xe2; 0x7d; 0x58; 0xc0;
                           (* VPBROADCASTD (%_% ymm0) (%_% xmm0) *)
  0xb8; 0xbf; 0x4e; 0xbf; 0x4e;
                           (* MOV (% eax) (Imm32 (word 1321160383)) *)
  0xc5; 0xf9; 0x6e; 0xc8;  (* VMOVD (%_% xmm1) (% eax) *)
  0xc4; 0xe2; 0x7d; 0x58; 0xc9;
                           (* VPBROADCASTD (%_% ymm1) (%_% xmm1) *)
  0xb8; 0x20; 0x00; 0x20; 0x00;
                           (* MOV (% eax) (Imm32 (word 2097184)) *)
  0xc5; 0xf9; 0x6e; 0xd0;  (* VMOVD (%_% xmm2) (% eax) *)
  0xc4; 0xe2; 0x7d; 0x58; 0xd2;
                           (* VPBROADCASTD (%_% ymm2) (%_% xmm2) *)
  0x48; 0xb8; 0x00; 0x01; 0x08; 0x09; 0x02; 0x03; 0x0a; 0x0b;
                           (* MOV (% rax) (Imm64 (word 795451591460651264)) *)
  0xc4; 0xe1; 0xf9; 0x6e; 0xd8;
                           (* VMOVQ (%_% xmm3) (% rax) *)
  0x48; 0xb8; 0x04; 0x05; 0x0c; 0x0d; 0x06; 0x07; 0x0e; 0x0f;
                           (* MOV (% rax) (Imm64 (word 1084812282812957956)) *)
  0xc4; 0xe3; 0xe1; 0x22; 0xd8; 0x01;
                           (* VPINSRQ (%_% xmm3) (%_% xmm3) (% rax) (Imm8 (word 1)) *)
  0xc4; 0xe3; 0x65; 0x38; 0xdb; 0x01;
                           (* VINSERTI128 (%_% ymm3) (%_% ymm3) (%_% xmm3) (Imm8 (word 1)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,480))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0xc0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,960))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xe0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,992))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xc0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,448))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x80; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,896))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xa0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,928))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,416))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x40; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,832))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x60; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,864))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x80; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,384))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x00; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,768))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x20; 0x03; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,800))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,352))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0xc0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,704))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xe0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,736))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x40; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,320))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x80; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,640))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xa0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,672))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,288))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x40; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,576))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x60; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,608))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x00; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,256))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x00; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,512))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x20; 0x02; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,544))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,224))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0xc0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,448))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,480))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xc0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,192))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x80; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,384))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,416))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,160))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x40; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,320))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,352))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x80; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,128))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x00; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,256))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,288))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0x67; 0x60;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,96))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0xc0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,192))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,224))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0x67; 0x40;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,64))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0xaf; 0x80; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,128))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0xa7; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,160))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0x67; 0x20;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,32))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0x6f; 0x40;
                           (* VMOVDQA (Memop Word256 (%% (rdi,64))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0x67; 0x60;
                           (* VMOVDQA (Memop Word256 (%% (rdi,96))) (%_% ymm4) *)
  0xc5; 0xfd; 0x6f; 0x27;  (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,0))) *)
  0xc5; 0xdd; 0xe5; 0xe9;  (* VPMULHW (%_% ymm5) (%_% ymm4) (%_% ymm1) *)
  0xc4; 0xe2; 0x55; 0x0b; 0xea;
                           (* VPMULHRSW (%_% ymm5) (%_% ymm5) (%_% ymm2) *)
  0xc5; 0xd5; 0xd5; 0xe8;  (* VPMULLW (%_% ymm5) (%_% ymm5) (%_% ymm0) *)
  0xc5; 0xdd; 0xf9; 0xe5;  (* VPSUBW (%_% ymm4) (%_% ymm4) (%_% ymm5) *)
  0xc4; 0xe3; 0xfd; 0x00; 0xe4; 0xd8;
                           (* VPERMQ (%_% ymm4) (%_% ymm4) (Imm8 (word 216)) *)
  0xc4; 0xe2; 0x5d; 0x00; 0xe3;
                           (* VPSHUFB (%_% ymm4) (%_% ymm4) (%_% ymm3) *)
  0xc5; 0xd5; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xd5; 0x72; 0xe5; 0x10;
                           (* VPSRAD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc5; 0xdd; 0x72; 0xe4; 0x10;
                           (* VPSRAD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc5; 0xfd; 0x7f; 0x2f;  (* VMOVDQA (Memop Word256 (%% (rdi,0))) (%_% ymm5) *)
  0xc5; 0xfd; 0x7f; 0x67; 0x20;
                           (* VMOVDQA (Memop Word256 (%% (rdi,32))) (%_% ymm4) *)
  0xc5; 0xf8; 0x77;        (* VZEROUPPER *)
  0xc3                     (* RET *)
];;
(*** BYTECODE END ***)

let mldsa_small_widen_tmc = define_trimmed "mldsa_small_widen_tmc" mldsa_small_widen_mc;;
let MLDSA_SMALL_WIDEN_TMC_EXEC = X86_MK_CORE_EXEC_RULE mldsa_small_widen_tmc;;

let LENGTH_MLDSA_SMALL_WIDEN_TMC =
  REWRITE_CONV[mldsa_small_widen_tmc] `LENGTH mldsa_small_widen_tmc`
  |> CONV_RULE(RAND_CONV LENGTH_CONV);;

let MLDSA_SMALL_WIDEN_POSTAMBLE_LENGTH = new_definition
  `MLDSA_SMALL_WIDEN_POSTAMBLE_LENGTH = 1`;;

let MLDSA_SMALL_WIDEN_CORE_END = new_definition
  `MLDSA_SMALL_WIDEN_CORE_END =
     LENGTH mldsa_small_widen_tmc - MLDSA_SMALL_WIDEN_POSTAMBLE_LENGTH`;;

let LENGTH_SIMPLIFY_CONV =
  REWRITE_CONV[LENGTH_MLDSA_SMALL_WIDEN_TMC;
              MLDSA_SMALL_WIDEN_CORE_END;
              MLDSA_SMALL_WIDEN_POSTAMBLE_LENGTH] THENC
  NUM_REDUCE_CONV THENC REWRITE_CONV [ADD_0];;

(* ------------------------------------------------------------------------- *)
(* Core correctness theorem                                                  *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_WIDEN_CORRECT = prove
 (`!a x pc.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_widen_tmc) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) (BUTLAST mldsa_small_widen_tmc) /\
                  read RIP s = word pc /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256
                      ==> read(memory :> bytes16(word_add a (word(2 * i)))) s =
                          x i))
             (\s. read RIP s = word(pc + MLDSA_SMALL_WIDEN_CORE_END) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes32(word_add a (word(4 * i)))) s in
                        (ival zi == ival(x i)) (mod &3329) /\
                        abs(ival zi) <= &1664))
             (MAYCHANGE [events] ,,
              MAYCHANGE [ZMM0; ZMM1; ZMM2; ZMM3; ZMM4; ZMM5; ZMM6; ZMM7;
                         ZMM8; ZMM9; ZMM10; ZMM11; ZMM12; ZMM13; ZMM14;
                         ZMM15] ,,
              MAYCHANGE [RIP] ,, MAYCHANGE [RAX] ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  CONV_TAC LENGTH_SIMPLIFY_CONV THEN
  MAP_EVERY X_GEN_TAC [`a:int64`; `x:num->int16`; `pc:num`] THEN
  REWRITE_TAC[C_ARGUMENTS; NONOVERLAPPING_CLAUSES;
              fst MLDSA_SMALL_WIDEN_TMC_EXEC] THEN
  DISCH_THEN(REPEAT_TCL CONJUNCTS_THEN ASSUME_TAC) THEN
  CONV_TAC(RATOR_CONV(LAND_CONV(ONCE_DEPTH_CONV EXPAND_CASES_CONV))) THEN
  CONV_TAC NUM_REDUCE_CONV THEN REPEAT STRIP_TAC THEN
  GHOST_INTRO_TAC `init_ymm0:int256` `read YMM0` THEN
  GHOST_INTRO_TAC `init_ymm1:int256` `read YMM1` THEN
  GHOST_INTRO_TAC `init_ymm2:int256` `read YMM2` THEN
  GHOST_INTRO_TAC `init_ymm3:int256` `read YMM3` THEN
  ENSURES_INIT_TAC "s0" THEN
  MEMORY_256_FROM_16_TAC "a" 16 THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS [`read (memory :> bytes16 a) s = x`] THEN
  STRIP_TAC THEN

  (let step = X86_STEPS_TAC MLDSA_SMALL_WIDEN_TMC_EXEC
   and simplify = SIMD_SIMPLIFY_TAC
     [WORD_SX_JOIN_LOWER; WORD_SX_JOIN_UPPER; WORD_JOIN_BYTES_16;
      barred_centered_x86] in
   MAP_UNTIL_TARGET_PC (fun n -> step [n] THEN simplify) 1) THEN
  ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN

  REPEAT(FIRST_X_ASSUM(STRIP_ASSUME_TAC o
     CONV_RULE(SIMD_SIMPLIFY_CONV[]) o
     CONV_RULE(READ_MEMORY_SPLIT_CONV 3) o
     check (can (term_match [] `read qqq s:int256 = xxx`) o concl))) THEN
  CONV_TAC(ONCE_DEPTH_CONV EXPAND_CASES_CONV THENC
           ONCE_DEPTH_CONV NUM_MULT_CONV) THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS [`read c s = x`] THEN
  CONV_TAC(ONCE_DEPTH_CONV let_CONV) THEN
  SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
  REWRITE_TAC[BARRED_CENTERED_X86]);;

(* ------------------------------------------------------------------------- *)
(* Subroutine correctness theorem (includes return)                          *)
(* NOTE: This must be kept in sync with the CBMC specification               *)
(* in mldsa/src/native/x86_64/src/arith_native_x86_64.h                      *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_WIDEN_NOIBT_SUBROUTINE_CORRECT = prove
 (`!a x pc stackpointer returnaddress.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_widen_tmc) (a,1024) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_widen_tmc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256
                      ==> read(memory :> bytes16(word_add a (word(2 * i)))) s =
                          x i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes32(word_add a (word(4 * i)))) s in
                        (ival zi == ival(x i)) (mod &3329) /\
                        abs(ival zi) <= &1664))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_widen_tmc
    (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_WIDEN_CORRECT));;

let MLDSA_SMALL_WIDEN_SUBROUTINE_CORRECT = prove
 (`!a x pc stackpointer returnaddress.
        aligned 32 a /\
        nonoverlapping (word pc,LENGTH mldsa_small_widen_mc) (a,1024) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_widen_mc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a] s /\
                  (!i. i < 256
                      ==> read(memory :> bytes16(word_add a (word(2 * i)))) s =
                          x i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  (!i. i < 256
                      ==> let zi =
                        read(memory :> bytes32(word_add a (word(4 * i)))) s in
                        (ival zi == ival(x i)) (mod &3329) /\
                        abs(ival zi) <= &1664))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  MATCH_ACCEPT_TAC(ADD_IBT_RULE MLDSA_SMALL_WIDEN_NOIBT_SUBROUTINE_CORRECT));;

(* ========================================================================= *)
(* Constant-time and memory safety proof.                                    *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/consttime.ml";;
needs "mldsa_native/x86_64/proofs/subroutine_signatures.ml";;

let full_spec,public_vars = mk_safety_spec
    ~keep_maychanges:true
    (assoc "mldsa_small_widen_x86" subroutine_signatures)
    (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_WIDEN_CORRECT)
    MLDSA_SMALL_WIDEN_TMC_EXEC;;

let MLDSA_SMALL_WIDEN_SAFE = time prove
 (full_spec,
  PROVE_SAFETY_SPEC_TAC ~public_vars:public_vars MLDSA_SMALL_WIDEN_TMC_EXEC);;

let MLDSA_SMALL_WIDEN_NOIBT_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a pc stackpointer returnaddress.
          aligned 32 a /\
          nonoverlapping (word pc,LENGTH mldsa_small_widen_tmc) (a,1024) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_widen_tmc /\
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
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_widen_tmc MLDSA_SMALL_WIDEN_SAFE THEN
  DISCHARGE_SAFETY_PROPERTY_TAC);;

let MLDSA_SMALL_WIDEN_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a pc stackpointer returnaddress.
          aligned 32 a /\
          nonoverlapping (word pc,LENGTH mldsa_small_widen_mc) (a,1024) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_widen_mc /\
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
  MATCH_ACCEPT_TAC(ADD_IBT_RULE MLDSA_SMALL_WIDEN_NOIBT_SUBROUTINE_SAFE));;
