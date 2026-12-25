(*
 * Copyright (c) The mldsa-native project authors
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Functional correctness of small_basemul:                                  *)
(* Base multiplication for the NTT modulo 3329                               *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/base.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_small_ntt_specs.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_utils.ml";;
needs "mldsa_native/x86_64/proofs/mldsa_small_zetas.ml";;

(**** print_literal_from_elf "x86_64/mldsa/mldsa_small_basemul_avx2_asm.o";;
 ****)

let mldsa_small_basemul_mc = define_assert_from_elf "mldsa_small_basemul_mc" "x86_64/mldsa/mldsa_small_basemul_avx2_asm.o"
(*** BYTECODE START ***)
[
  0xf3; 0x0f; 0x1e; 0xfa;  (* ENDBR64 *)
  0xb8; 0x01; 0x0d; 0x01; 0x0d;
                           (* MOV (% eax) (Imm32 (word 218172673)) *)
  0xc5; 0xf9; 0x6e; 0xc0;  (* VMOVD (%_% xmm0) (% eax) *)
  0xc4; 0xe2; 0x7d; 0x58; 0xc0;
                           (* VPBROADCASTD (%_% ymm0) (%_% xmm0) *)
  0xb8; 0x01; 0xf3; 0x01; 0xf3;
                           (* MOV (% eax) (Imm32 (word 4076991233)) *)
  0xc5; 0xf9; 0x6e; 0xc8;  (* VMOVD (%_% xmm1) (% eax) *)
  0xc4; 0xe2; 0x7d; 0x58; 0xc9;
                           (* VPBROADCASTD (%_% ymm1) (%_% xmm1) *)
  0x48; 0xb8; 0x00; 0x01; 0x04; 0x05; 0x08; 0x09; 0x0c; 0x0d;
                           (* MOV (% rax) (Imm64 (word 940136352262127872)) *)
  0xc4; 0xe1; 0xf9; 0x6e; 0xd0;
                           (* VMOVQ (%_% xmm2) (% rax) *)
  0x48; 0xb8; 0x02; 0x03; 0x06; 0x07; 0x0a; 0x0b; 0x0e; 0x0f;
                           (* MOV (% rax) (Imm64 (word 1084816697938281218)) *)
  0xc4; 0xe3; 0xe9; 0x22; 0xd0; 0x01;
                           (* VPINSRQ (%_% xmm2) (%_% xmm2) (% rax) (Imm8 (word 1)) *)
  0xc4; 0xe3; 0x6d; 0x38; 0xd2; 0x01;
                           (* VINSERTI128 (%_% ymm2) (%_% ymm2) (%_% xmm2) (Imm8 (word 1)) *)
  0xc5; 0xfd; 0x6f; 0x5f; 0x20;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,32))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x1f; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,0))) (Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0x67; 0x60;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,96))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0x67; 0x40; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,64))) (Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0x6e; 0x20;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,32))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0x2e; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,0))) (Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0x76; 0x60;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,96))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0x76; 0x40; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,64))) (Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0xe0; 0x03; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,992))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0xe0; 0x03; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,992))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xfd; 0xdc;
                           (* VPADDW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x1f;  (* VMOVDQA (Memop Word256 (%% (rdi,0))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x6f; 0x20;
                           (* VMOVDQA (Memop Word256 (%% (rdi,32))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,160))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x80; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,128)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,224))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0xc0; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,192)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,160))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x80; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,128)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,224))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0xc0; 0x00; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,192)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0xe0; 0x03; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,992))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0xe0; 0x03; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,992))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdc;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x5f; 0x40;
                           (* VMOVDQA (Memop Word256 (%% (rdi,64))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x6f; 0x60;
                           (* VMOVDQA (Memop Word256 (%% (rdi,96))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,288))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x00; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,256)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,352))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0x40; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,320)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,288))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x00; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,256)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,352))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0x40; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,320)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x00; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1024))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x00; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1024))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xfd; 0xdc;
                           (* VPADDW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0x80; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,128))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0xa0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,160))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,416))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x80; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,384)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,480))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0xc0; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,448)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,416))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x80; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,384)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,480))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0xc0; 0x01; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,448)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x00; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1024))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x00; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1024))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdc;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0xc0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,192))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0xe0; 0x00; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,224))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0x20; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,544))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x00; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,512)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x60; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,608))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0x40; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,576)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0x20; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,544))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x00; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,512)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0x60; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,608))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0x40; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,576)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x20; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1056))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x20; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1056))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xfd; 0xdc;
                           (* VPADDW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0x00; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,256))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0x20; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,288))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0xa0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,672))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x80; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,640)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,736))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0xc0; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,704)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0xa0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,672))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x80; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,640)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0xe0; 0x02; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,736))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0xc0; 0x02; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,704)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x20; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1056))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x20; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1056))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdc;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0x40; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,320))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0x60; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,352))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0x20; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,800))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x00; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,768)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0x60; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,864))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0x40; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,832)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0x20; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,800))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x00; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,768)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0x60; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,864))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0x40; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,832)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x40; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1088))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x40; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1088))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xfd; 0xdc;
                           (* VPADDW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0x80; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,384))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0xa0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,416))) (%_% ymm13) *)
  0xc5; 0xfd; 0x6f; 0x9f; 0xa0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm3) (Memop Word256 (%% (rdi,928))) *)
  0xc5; 0xe5; 0x72; 0xf3; 0x10;
                           (* VPSLLD (%_% ymm3) (%_% ymm3) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x65; 0x0e; 0x9f; 0x80; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm3) (%_% ymm3) (Memop Word256 (%% (rdi,896)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xa7; 0xe0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm4) (Memop Word256 (%% (rdi,992))) *)
  0xc5; 0xdd; 0x72; 0xf4; 0x10;
                           (* VPSLLD (%_% ymm4) (%_% ymm4) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x5d; 0x0e; 0xa7; 0xc0; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm4) (%_% ymm4) (Memop Word256 (%% (rdi,960)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xae; 0xa0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm5) (Memop Word256 (%% (rsi,928))) *)
  0xc5; 0xd5; 0x72; 0xf5; 0x10;
                           (* VPSLLD (%_% ymm5) (%_% ymm5) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x55; 0x0e; 0xae; 0x80; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm5) (%_% ymm5) (Memop Word256 (%% (rsi,896)))
(Imm8 (word 85)) *)
  0xc5; 0xfd; 0x6f; 0xb6; 0xe0; 0x03; 0x00; 0x00;
                           (* VMOVDQA (%_% ymm6) (Memop Word256 (%% (rsi,992))) *)
  0xc5; 0xcd; 0x72; 0xf6; 0x10;
                           (* VPSLLD (%_% ymm6) (%_% ymm6) (Imm8 (word 16)) *)
  0xc4; 0xe3; 0x4d; 0x0e; 0xb6; 0xc0; 0x03; 0x00; 0x00; 0x55;
                           (* VPBLENDW (%_% ymm6) (%_% ymm6) (Memop Word256 (%% (rsi,960)))
(Imm8 (word 85)) *)
  0xc5; 0xd5; 0xd5; 0xf9;  (* VPMULLW (%_% ymm7) (%_% ymm5) (%_% ymm1) *)
  0xc5; 0x4d; 0xd5; 0xc1;  (* VPMULLW (%_% ymm8) (%_% ymm6) (%_% ymm1) *)
  0xc5; 0x3d; 0xd5; 0xba; 0x40; 0x04; 0x00; 0x00;
                           (* VPMULLW (%_% ymm15) (%_% ymm8) (Memop Word256 (%% (rdx,1088))) *)
  0xc5; 0x4d; 0xe5; 0x8a; 0x40; 0x04; 0x00; 0x00;
                           (* VPMULHW (%_% ymm9) (%_% ymm6) (Memop Word256 (%% (rdx,1088))) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x35; 0xf9; 0xcf;
                           (* VPSUBW (%_% ymm9) (%_% ymm9) (%_% ymm15) *)
  0xc5; 0x35; 0xd5; 0xd1;  (* VPMULLW (%_% ymm10) (%_% ymm9) (%_% ymm1) *)
  0xc5; 0x45; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm3) *)
  0xc5; 0x55; 0xe5; 0xdb;  (* VPMULHW (%_% ymm11) (%_% ymm5) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdf;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm15) *)
  0xc5; 0x2d; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm10) (%_% ymm4) *)
  0xc5; 0x35; 0xe5; 0xe4;  (* VPMULHW (%_% ymm12) (%_% ymm9) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x1d; 0xf9; 0xe7;
                           (* VPSUBW (%_% ymm12) (%_% ymm12) (%_% ymm15) *)
  0xc5; 0x3d; 0xd5; 0xfb;  (* VPMULLW (%_% ymm15) (%_% ymm8) (%_% ymm3) *)
  0xc5; 0x4d; 0xe5; 0xeb;  (* VPMULHW (%_% ymm13) (%_% ymm6) (%_% ymm3) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x15; 0xf9; 0xef;
                           (* VPSUBW (%_% ymm13) (%_% ymm13) (%_% ymm15) *)
  0xc5; 0x45; 0xd5; 0xfc;  (* VPMULLW (%_% ymm15) (%_% ymm7) (%_% ymm4) *)
  0xc5; 0x55; 0xe5; 0xf4;  (* VPMULHW (%_% ymm14) (%_% ymm5) (%_% ymm4) *)
  0xc5; 0x05; 0xe5; 0xf8;  (* VPMULHW (%_% ymm15) (%_% ymm15) (%_% ymm0) *)
  0xc4; 0x41; 0x0d; 0xf9; 0xf7;
                           (* VPSUBW (%_% ymm14) (%_% ymm14) (%_% ymm15) *)
  0xc4; 0x41; 0x25; 0xf9; 0xdc;
                           (* VPSUBW (%_% ymm11) (%_% ymm11) (%_% ymm12) *)
  0xc4; 0x41; 0x15; 0xfd; 0xee;
                           (* VPADDW (%_% ymm13) (%_% ymm13) (%_% ymm14) *)
  0xc4; 0x62; 0x25; 0x00; 0xda;
                           (* VPSHUFB (%_% ymm11) (%_% ymm11) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xdb; 0xd8;
                           (* VPERMQ (%_% ymm11) (%_% ymm11) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0x9f; 0xc0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,448))) (%_% ymm11) *)
  0xc4; 0x62; 0x15; 0x00; 0xea;
                           (* VPSHUFB (%_% ymm13) (%_% ymm13) (%_% ymm2) *)
  0xc4; 0x43; 0xfd; 0x00; 0xed; 0xd8;
                           (* VPERMQ (%_% ymm13) (%_% ymm13) (Imm8 (word 216)) *)
  0xc5; 0x7d; 0x7f; 0xaf; 0xe0; 0x01; 0x00; 0x00;
                           (* VMOVDQA (Memop Word256 (%% (rdi,480))) (%_% ymm13) *)
  0xc5; 0xf8; 0x77;        (* VZEROUPPER *)
  0xc3                     (* RET *)
];;
(*** BYTECODE END ***)

let mldsa_small_basemul_tmc = define_trimmed "mldsa_small_basemul_tmc" mldsa_small_basemul_mc;;
let MLDSA_SMALL_BASEMUL_TMC_EXEC = X86_MK_CORE_EXEC_RULE mldsa_small_basemul_tmc;;

let LENGTH_MLDSA_SMALL_BASEMUL_TMC =
  REWRITE_CONV[mldsa_small_basemul_tmc] `LENGTH mldsa_small_basemul_tmc`
  |> CONV_RULE(RAND_CONV LENGTH_CONV);;

let LENGTH_MLDSA_SMALL_QDATA =
  REWRITE_CONV[mldsa_small_qdata] `LENGTH mldsa_small_qdata`
  |> CONV_RULE(RAND_CONV LENGTH_CONV);;

let MLDSA_SMALL_BASEMUL_POSTAMBLE_LENGTH = new_definition
  `MLDSA_SMALL_BASEMUL_POSTAMBLE_LENGTH = 1`;;

let MLDSA_SMALL_BASEMUL_CORE_END = new_definition
  `MLDSA_SMALL_BASEMUL_CORE_END =
     LENGTH mldsa_small_basemul_tmc - MLDSA_SMALL_BASEMUL_POSTAMBLE_LENGTH`;;

let LENGTH_SIMPLIFY_CONV =
  REWRITE_CONV[LENGTH_MLDSA_SMALL_BASEMUL_TMC;
              LENGTH_MLDSA_SMALL_QDATA;
              MLDSA_SMALL_BASEMUL_CORE_END;
              MLDSA_SMALL_BASEMUL_POSTAMBLE_LENGTH] THENC
  NUM_REDUCE_CONV THENC REWRITE_CONV [ADD_0];;

(* ------------------------------------------------------------------------- *)
(* Core correctness theorem                                                  *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_BASEMUL_CORRECT = prove
 (`!a b zetas x y pc.
        aligned 32 a /\
        aligned 32 b /\
        aligned 32 zetas /\
        nonoverlapping (word pc,LENGTH mldsa_small_basemul_tmc) (a,1024) /\
        nonoverlapping (a,1024) (b,1024) /\
        nonoverlapping (a,1024) (zetas,LENGTH mldsa_small_qdata * 2)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) (BUTLAST mldsa_small_basemul_tmc) /\
                  read RIP s = word pc /\
                  C_ARGUMENTS [a; b; zetas] s /\
                  wordlist_from_memory(zetas,560) s =
                  MAP (iword:int->16 word) mldsa_small_qdata /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add b (word(4 * i)))) s =
                          y i))
             (\s. read RIP s = word(pc + MLDSA_SMALL_BASEMUL_CORE_END) /\
                  ((!i. i < 256
                        ==> abs(ival(x i)) <= &1664 /\ abs(ival(y i)) <= &1664)
                   ==> !i. i < 256
                           ==> let zi =
                             read(memory :> bytes16(word_add a (word(2 * i)))) s
                             in
                             (ival zi == avx2_basemul (ival o x) (ival o y) i)
                             (mod &3329)))
             (MAYCHANGE [events] ,,
              MAYCHANGE [ZMM0; ZMM1; ZMM2; ZMM3; ZMM4; ZMM5; ZMM6; ZMM7;
                         ZMM8; ZMM9; ZMM10; ZMM11; ZMM12; ZMM13; ZMM14;
                         ZMM15] ,,
              MAYCHANGE [RIP] ,, MAYCHANGE [RAX] ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  CONV_TAC LENGTH_SIMPLIFY_CONV THEN
  MAP_EVERY X_GEN_TAC
   [`a:int64`; `b:int64`; `zetas:int64`; `x:num->int32`; `y:num->int32`;
    `pc:num`] THEN
  REWRITE_TAC[C_ARGUMENTS; NONOVERLAPPING_CLAUSES;
              fst MLDSA_SMALL_BASEMUL_TMC_EXEC] THEN
  DISCH_THEN(REPEAT_TCL CONJUNCTS_THEN ASSUME_TAC) THEN
  CONV_TAC(RATOR_CONV(LAND_CONV(ONCE_DEPTH_CONV EXPAND_CASES_CONV))) THEN
  CONV_TAC NUM_REDUCE_CONV THEN REPEAT STRIP_TAC THEN
  GHOST_INTRO_TAC `init_ymm0:int256` `read YMM0` THEN
  GHOST_INTRO_TAC `init_ymm1:int256` `read YMM1` THEN
  GHOST_INTRO_TAC `init_ymm2:int256` `read YMM2` THEN
  ENSURES_INIT_TAC "s0" THEN

  FIRST_X_ASSUM(MP_TAC o CONV_RULE (LAND_CONV WORDLIST_FROM_MEMORY_CONV)) THEN
  REWRITE_TAC[mldsa_small_qdata; MAP; CONS_11] THEN STRIP_TAC THEN

  (let merge k t = map (fun n -> READ_MEMORY_MERGE_CONV k
     (subst [mk_small_numeral(32*n),`n:num`; t,`t:int64`]
            `read (memory :> bytes256(word_add t (word n))) s0`)) in
   MP_TAC(end_itlist CONJ
    (merge 3 `a:int64` (0--31) @ merge 3 `b:int64` (0--31) @
     merge 4 `zetas:int64` (31--34)))) THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS
   [`read (memory :> bytes16 a) s = x`; `read (memory :> bytes32 a) s = x`] THEN
  CONV_TAC(LAND_CONV WORD_REDUCE_CONV) THEN STRIP_TAC THEN

  (let step = X86_STEPS_TAC MLDSA_SMALL_BASEMUL_TMC_EXEC
   and simplify = SIMD_SIMPLIFY_TAC
     [WORD_SUBWORD_SHL_16; WORD_JOIN_BYTES_16; MONTMUL_X86_ALT;
      NTT_MONTMUL_CONST] in
   MAP_UNTIL_TARGET_PC (fun n -> step [n] THEN simplify) 1) THEN
  ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN

  DISCARD_ASSUMPTIONS_TAC(vfree_in `b:int64` o concl) THEN
  DISCARD_ASSUMPTIONS_TAC(vfree_in `zetas:int64` o concl) THEN
  REPEAT(FIRST_X_ASSUM(STRIP_ASSUME_TAC o
     CONV_RULE(SIMD_SIMPLIFY_CONV[]) o
     CONV_RULE(READ_MEMORY_SPLIT_CONV 4) o
     check (can (term_match [] `read qqq s:int256 = xxx`) o concl))) THEN
  DISCH_THEN(ASSUME_TAC o CONV_RULE EXPAND_CASES_CONV) THEN
  CONV_TAC(ONCE_DEPTH_CONV EXPAND_CASES_CONV THENC
           ONCE_DEPTH_CONV NUM_MULT_CONV) THEN
  ASM_REWRITE_TAC[WORD_ADD_0] THEN
  DISCARD_MATCHING_ASSUMPTIONS [`read c s = x`] THEN
  CONV_TAC(TOP_DEPTH_CONV let_CONV) THEN
  CONV_TAC(ONCE_DEPTH_CONV AVX2_BASEMUL_CONV) THEN

  FIRST_X_ASSUM(fun th ->
    let lfn = PROCESS_BOUND_ASSUMPTIONS(CONJUNCTS th) in
    REPEAT CONJ_TAC THEN
    W(MP_TAC o CONJUNCT1 o ASM_SMALL_CONGBOUND_RULE lfn o
      rand o lhand o rator o snd)) THEN
  REWRITE_TAC[INVERSE_MOD_CONV `inverse_mod 3329 65536`] THEN
  MATCH_MP_TAC(REWRITE_RULE[IMP_CONJ_ALT] INT_CONG_TRANS) THEN
  REWRITE_TAC[GSYM INT_REM_EQ; o_THM] THEN CONV_TAC INT_REM_DOWN_CONV THEN
  REWRITE_TAC[INT_REM_EQ] THEN
  REWRITE_TAC[REAL_INT_CONGRUENCE; INT_OF_NUM_EQ; ARITH_EQ] THEN
  REWRITE_TAC[GSYM REAL_OF_INT_CLAUSES] THEN
  CONV_TAC(RAND_CONV REAL_POLY_CONV) THEN
  POP_ASSUM_LIST(K REAL_INTEGER_TAC));;

(* ------------------------------------------------------------------------- *)
(* Subroutine correctness theorem (includes return)                          *)
(* NOTE: This must be kept in sync with the CBMC specification               *)
(* in mldsa/src/native/x86_64/src/arith_native_x86_64.h                      *)
(* ------------------------------------------------------------------------- *)

let MLDSA_SMALL_BASEMUL_NOIBT_SUBROUTINE_CORRECT = prove
 (`!a b zetas x y pc stackpointer returnaddress.
        aligned 32 a /\
        aligned 32 b /\
        aligned 32 zetas /\
        nonoverlapping (word pc,LENGTH mldsa_small_basemul_tmc) (a,1024) /\
        nonoverlapping (a,1024) (b,1024) /\
        nonoverlapping (a,1024) (zetas,LENGTH mldsa_small_qdata * 2) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_basemul_tmc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a; b; zetas] s /\
                  wordlist_from_memory(zetas,560) s =
                  MAP (iword:int->16 word) mldsa_small_qdata /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add b (word(4 * i)))) s =
                          y i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  ((!i. i < 256
                        ==> abs(ival(x i)) <= &1664 /\ abs(ival(y i)) <= &1664)
                   ==> !i. i < 256
                           ==> let zi =
                             read(memory :> bytes16(word_add a (word(2 * i)))) s
                             in
                             (ival zi == avx2_basemul (ival o x) (ival o y) i)
                             (mod &3329)))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  let TWEAK_CONV = ONCE_DEPTH_CONV WORDLIST_FROM_MEMORY_CONV in
  CONV_TAC(LENGTH_SIMPLIFY_CONV THENC TWEAK_CONV) THEN
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_basemul_tmc
    (CONV_RULE TWEAK_CONV
      (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_BASEMUL_CORRECT)));;

let MLDSA_SMALL_BASEMUL_SUBROUTINE_CORRECT = prove
 (`!a b zetas x y pc stackpointer returnaddress.
        aligned 32 a /\
        aligned 32 b /\
        aligned 32 zetas /\
        nonoverlapping (word pc,LENGTH mldsa_small_basemul_mc) (a,1024) /\
        nonoverlapping (a,1024) (b,1024) /\
        nonoverlapping (a,1024) (zetas,LENGTH mldsa_small_qdata * 2) /\
        nonoverlapping (stackpointer,8) (a,1024)
        ==> ensures x86
             (\s. bytes_loaded s (word pc) mldsa_small_basemul_mc /\
                  read RIP s = word pc /\
                  read RSP s = stackpointer /\
                  read (memory :> bytes64 stackpointer) s = returnaddress /\
                  C_ARGUMENTS [a; b; zetas] s /\
                  wordlist_from_memory(zetas,560) s =
                  MAP (iword:int->16 word) mldsa_small_qdata /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add a (word(4 * i)))) s =
                          x i) /\
                  (!i. i < 256
                      ==> read(memory :> bytes32(word_add b (word(4 * i)))) s =
                          y i))
             (\s. read RIP s = returnaddress /\
                  read RSP s = word_add stackpointer (word 8) /\
                  ((!i. i < 256
                        ==> abs(ival(x i)) <= &1664 /\ abs(ival(y i)) <= &1664)
                   ==> !i. i < 256
                           ==> let zi =
                             read(memory :> bytes16(word_add a (word(2 * i)))) s
                             in
                             (ival zi == avx2_basemul (ival o x) (ival o y) i)
                             (mod &3329)))
             (MAYCHANGE [RSP] ,, MAYCHANGE_REGS_AND_FLAGS_PERMITTED_BY_ABI ,,
              MAYCHANGE [memory :> bytes(a,1024)])`,
  let TWEAK_CONV = ONCE_DEPTH_CONV WORDLIST_FROM_MEMORY_CONV in
  CONV_TAC TWEAK_CONV THEN
  MATCH_ACCEPT_TAC(ADD_IBT_RULE
    (CONV_RULE TWEAK_CONV MLDSA_SMALL_BASEMUL_NOIBT_SUBROUTINE_CORRECT)));;

(* ========================================================================= *)
(* Constant-time and memory safety proof.                                    *)
(* ========================================================================= *)

needs "s2n_bignum/x86/proofs/consttime.ml";;
needs "mldsa_native/x86_64/proofs/subroutine_signatures.ml";;

let full_spec,public_vars = mk_safety_spec
    ~keep_maychanges:true
    (assoc "mldsa_small_basemul_x86" subroutine_signatures)
    (CONV_RULE LENGTH_SIMPLIFY_CONV MLDSA_SMALL_BASEMUL_CORRECT)
    MLDSA_SMALL_BASEMUL_TMC_EXEC;;

let MLDSA_SMALL_BASEMUL_SAFE = time prove
 (full_spec,
  PROVE_SAFETY_SPEC_TAC ~public_vars:public_vars MLDSA_SMALL_BASEMUL_TMC_EXEC);;

let MLDSA_SMALL_BASEMUL_NOIBT_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a b zetas pc stackpointer returnaddress.
          aligned 32 a /\
          aligned 32 b /\
          aligned 32 zetas /\
          nonoverlapping (word pc,LENGTH mldsa_small_basemul_tmc) (a,1024) /\
          nonoverlapping (a,1024) (b,1024) /\
          nonoverlapping (a,1024) (zetas,LENGTH mldsa_small_qdata * 2) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_basemul_tmc /\
                    read RIP s = word pc /\
                    read RSP s = stackpointer /\
                    read (memory :> bytes64 stackpointer) s = returnaddress /\
                    C_ARGUMENTS [a; b; zetas] s /\
                    read events s = e)
               (\s. read RIP s = returnaddress /\
                    read RSP s = word_add stackpointer (word 8) /\
                    (exists e2.
                         read events s = APPEND e2 e /\
                         e2 = f_events a b zetas pc stackpointer returnaddress /\
                         memaccess_inbounds e2 [a,1024; b,1024; zetas,1120; stackpointer,8]
                                               [a,1024; stackpointer,8]))
               (\s s'. true)`,
  CONV_TAC LENGTH_SIMPLIFY_CONV THEN
  X86_PROMOTE_RETURN_NOSTACK_TAC mldsa_small_basemul_tmc MLDSA_SMALL_BASEMUL_SAFE THEN
  DISCHARGE_SAFETY_PROPERTY_TAC);;

let MLDSA_SMALL_BASEMUL_SUBROUTINE_SAFE = time prove
 (`exists f_events.
       forall e a b zetas pc stackpointer returnaddress.
          aligned 32 a /\
          aligned 32 b /\
          aligned 32 zetas /\
          nonoverlapping (word pc,LENGTH mldsa_small_basemul_mc) (a,1024) /\
          nonoverlapping (a,1024) (b,1024) /\
          nonoverlapping (a,1024) (zetas,LENGTH mldsa_small_qdata * 2) /\
          nonoverlapping (stackpointer,8) (a,1024)
          ==> ensures x86
               (\s.
                    bytes_loaded s (word pc) mldsa_small_basemul_mc /\
                    read RIP s = word pc /\
                    read RSP s = stackpointer /\
                    read (memory :> bytes64 stackpointer) s = returnaddress /\
                    C_ARGUMENTS [a; b; zetas] s /\
                    read events s = e)
               (\s. read RIP s = returnaddress /\
                    read RSP s = word_add stackpointer (word 8) /\
                    (exists e2.
                         read events s = APPEND e2 e /\
                         e2 = f_events a b zetas pc stackpointer returnaddress /\
                         memaccess_inbounds e2 [a,1024; b,1024; zetas,1120; stackpointer,8]
                                               [a,1024; stackpointer,8]))
               (\s s'. true)`,
  MATCH_ACCEPT_TAC(ADD_IBT_RULE MLDSA_SMALL_BASEMUL_NOIBT_SUBROUTINE_SAFE));;
