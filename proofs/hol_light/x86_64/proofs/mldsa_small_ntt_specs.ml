(*
 * Copyright (c) The mldsa-native project authors
 * Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Specifications and rules for the x86_64 kernels that multiply small       *)
(* polynomials with an NTT modulo 3329, which is the NTT of ML-KEM.          *)
(* The definitions without `mldsa` in their name are about this NTT.         *)
(* ========================================================================= *)

needs "mldsa_native/common/mldsa_specs.ml";;

(* ------------------------------------------------------------------------- *)
(* The pure forms of forward and inverse NTT with no reordering.             *)
(* ------------------------------------------------------------------------- *)

let pure_forward_ntt = define
 `pure_forward_ntt f k =
    isum (0..127) (\j. f(2 * j + k MOD 2) *
                       &17 pow ((2 * k DIV 2 + 1) * j))
    rem &3329`;;

let pure_inverse_ntt = define
 `pure_inverse_ntt f k =
    (&3303 * isum (0..127) (\j. f(2 * j + k MOD 2) *
                                &1175 pow ((2 * j + 1) * k DIV 2)))
    rem &3329`;;

(* ------------------------------------------------------------------------- *)
(* Order of the coefficients in the output of the forward NTT.               *)
(* ------------------------------------------------------------------------- *)

let bitreverse7 = define
 `bitreverse7(n) = val(word_reversefields 1 (word n:7 word))`;;

let avx2_ntt_order = define
 `avx2_ntt_order i =
    bitreverse7(64 * (i DIV 64) + ((i MOD 64) DIV 16) + 4 * (i MOD 16))`;;

let avx2_ntt_order' = define
 `avx2_ntt_order' i =
    let j = bitreverse7 i in
    (64 * (j DIV 64) + 16 * (j MOD 4) + (j MOD 64) DIV 4)`;;

let avx2_reorder = define
 `avx2_reorder i =
    let r = (i DIV 16) MOD 2
    and q = 16 * (i DIV 32) + i MOD 16 in
    2 * avx2_ntt_order q + r`;;

let avx2_reorder' = define
 `avx2_reorder' i =
    let r = i MOD 2
    and q = avx2_ntt_order'(i DIV 2) in
    (q DIV 16) * 32 + r * 16 + q MOD 16`;;

(* ------------------------------------------------------------------------- *)
(* Conversion of each element of an array to Montgomery form with B = 2^16.  *)
(* ------------------------------------------------------------------------- *)

let tomont_3329 = define
 `tomont_3329 (a:num->int) = \i. (&2 pow 16 * a i) rem &3329`;;

(* ------------------------------------------------------------------------- *)
(* The precise specs of the forward and inverse NTT code.                    *)
(* ------------------------------------------------------------------------- *)

let avx2_forward_ntt = define
 `avx2_forward_ntt f k =
    let r = (k DIV 16) MOD 2
    and q = 16 * (k DIV 32) + k MOD 16 in
    isum (0..127) (\j. f(2 * j + r) *
                       &17 pow ((2 * avx2_ntt_order q + 1) * j))
    rem &3329`;;

let avx2_inverse_ntt = define
 `avx2_inverse_ntt f k =
    (&512 * isum (0..127)
                 (\j. f(avx2_ntt_order' j DIV 16 * 32 +
                        k MOD 2 * 16 +
                        avx2_ntt_order' j MOD 16) *
                      &1175 pow ((2 * j + 1) * k DIV 2)))
    rem &3329`;;

(* ------------------------------------------------------------------------- *)
(* Show how these relate to the "pure" ones.                                 *)
(* ------------------------------------------------------------------------- *)

let AVX2_FORWARD_NTT = prove
 (`avx2_forward_ntt = reorder avx2_reorder o pure_forward_ntt`,
  REWRITE_TAC[FUN_EQ_THM; o_DEF; avx2_reorder; reorder] THEN
  REWRITE_TAC[avx2_forward_ntt; pure_forward_ntt] THEN
  MAP_EVERY X_GEN_TAC [`x:num->int`; `k:num`] THEN
  CONV_TAC(ONCE_DEPTH_CONV let_CONV) THEN
  SIMP_TAC[MOD_MULT_ADD; DIV_MULT_ADD; ARITH_EQ; MOD_MOD_REFL] THEN
  REWRITE_TAC[ARITH_RULE `x MOD 2 DIV 2 = 0`; ADD_CLAUSES]);;

let AVX2_INVERSE_NTT = prove
 (`avx2_inverse_ntt = tomont_3329 o pure_inverse_ntt o reorder avx2_reorder'`,
  REWRITE_TAC[FUN_EQ_THM; o_DEF; avx2_reorder'; reorder] THEN
  REWRITE_TAC[avx2_inverse_ntt; pure_inverse_ntt; tomont_3329] THEN
  REWRITE_TAC[ARITH_RULE `(2 * x + i MOD 2) DIV 2 = x`] THEN
  REWRITE_TAC[MOD_MULT_ADD; MOD_MOD_REFL] THEN
  MAP_EVERY X_GEN_TAC [`x:num->int`; `k:num`] THEN
  CONV_TAC(ONCE_DEPTH_CONV let_CONV) THEN
  CONV_TAC INT_REM_DOWN_CONV THEN REWRITE_TAC[INT_MUL_ASSOC] THEN
  ONCE_REWRITE_TAC[GSYM INT_MUL_REM] THEN CONV_TAC INT_REDUCE_CONV);;

(* ------------------------------------------------------------------------- *)
(* The base multiplication. The outputs k and k + 16 of the forward NTT, for *)
(* k MOD 32 < 16, are a polynomial f k + f (k + 16) * X modulo X^2 - zeta.   *)
(* The factor of the Montgomery multiplication, 2^-16, cancels with          *)
(* tomont_3329 in the inverse NTT.                                           *)
(* ------------------------------------------------------------------------- *)

let avx2_basemul = define
 `avx2_basemul f g k =
    let zeta = &17 pow (2 * avx2_ntt_order (16 * (k DIV 32) + k MOD 16) + 1)
    and i = 32 * (k DIV 32) + k MOD 16 in
    let j = i + 16 in
    (&(inverse_mod 3329 65536) *
     (if k = i then f i * g i + f j * g j * zeta else f i * g j + f j * g i))
    rem &3329`;;

(* ------------------------------------------------------------------------- *)
(* Explicit computation rules to evaluate mod-3329 powers/sums less naively. *)
(* ------------------------------------------------------------------------- *)

let BITREVERSE7_CLAUSES = end_itlist CONJ (map
 (GEN_REWRITE_CONV I [bitreverse7] THENC DEPTH_CONV WORD_NUM_RED_CONV)
 (map (curry mk_comb `bitreverse7` o mk_small_numeral) (0--127)));;

let AVX2_FORWARD_NTT_ALT = prove
 (`avx2_forward_ntt f k =
   let r = (k DIV 16) MOD 2
   and q = 16 * (k DIV 32) + k MOD 16 in
   isum (0..127)
        (\j. f(2 * j + r) *
             (&17 pow ((2 * avx2_ntt_order q + 1) * j)) rem &3329)
    rem &3329`,
  REWRITE_TAC[avx2_forward_ntt] THEN
  CONV_TAC(TOP_DEPTH_CONV let_CONV) THEN MATCH_MP_TAC
   (REWRITE_RULE[] (ISPEC
      `(\x y. x rem &3329 = y rem &3329)` ISUM_RELATED)) THEN
  REWRITE_TAC[INT_REM_EQ; FINITE_NUMSEG; INT_CONG_ADD] THEN
  X_GEN_TAC `i:num` THEN DISCH_TAC THEN
  REWRITE_TAC[GSYM INT_OF_NUM_REM; GSYM INT_OF_NUM_CLAUSES;
              GSYM INT_REM_EQ] THEN
  CONV_TAC INT_REM_DOWN_CONV THEN
  AP_THM_TAC THEN AP_TERM_TAC THEN CONV_TAC INT_ARITH);;

let AVX2_INVERSE_NTT_ALT = prove
 (`avx2_inverse_ntt f k =
    isum (0..127)
      (\j. f(avx2_ntt_order' j DIV 16 * 32 +
             k MOD 2 * 16 +
             avx2_ntt_order' j MOD 16) *
           (&512 *
            (&1175 pow ((2 * j + 1) * k DIV 2)) rem &3329)
           rem &3329) rem &3329`,
  REWRITE_TAC[avx2_inverse_ntt; GSYM ISUM_LMUL] THEN
  MATCH_MP_TAC (REWRITE_RULE[] (ISPEC
      `(\x y. x rem &3329 = y rem &3329)` ISUM_RELATED)) THEN
  REWRITE_TAC[INT_REM_EQ; FINITE_NUMSEG; INT_CONG_ADD] THEN
  X_GEN_TAC `i:num` THEN DISCH_TAC THEN
  REWRITE_TAC[GSYM INT_OF_NUM_REM; GSYM INT_OF_NUM_CLAUSES;
              GSYM INT_REM_EQ] THEN
  CONV_TAC INT_REM_DOWN_CONV THEN
  AP_THM_TAC THEN AP_TERM_TAC THEN CONV_TAC INT_ARITH);;

let AVX2_NTT_ORDER_CLAUSES = end_itlist CONJ (map
 (GEN_REWRITE_CONV I [avx2_ntt_order] THENC DEPTH_CONV WORD_NUM_RED_CONV THENC
  GEN_REWRITE_CONV I [BITREVERSE7_CLAUSES])
 (map (curry mk_comb `avx2_ntt_order` o mk_small_numeral) (0--127)));;

let AVX2_NTT_ORDER_CLAUSES' = end_itlist CONJ (map
 (GEN_REWRITE_CONV I [avx2_ntt_order'] THENC DEPTH_CONV WORD_NUM_RED_CONV THENC
 DEPTH_CONV let_CONV THENC
 GEN_REWRITE_CONV ONCE_DEPTH_CONV [BITREVERSE7_CLAUSES] THENC NUM_REDUCE_CONV)
 (map (curry mk_comb `avx2_ntt_order'` o mk_small_numeral) (0--127)));;

let AVX2_FORWARD_NTT_CONV =
  GEN_REWRITE_CONV I [AVX2_FORWARD_NTT_ALT] THENC
  NUM_REDUCE_CONV THENC ONCE_DEPTH_CONV let_CONV THENC
  LAND_CONV EXPAND_ISUM_CONV THENC
  DEPTH_CONV NUM_RED_CONV THENC
  GEN_REWRITE_CONV ONCE_DEPTH_CONV [AVX2_NTT_ORDER_CLAUSES] THENC
  DEPTH_CONV NUM_RED_CONV THENC
  GEN_REWRITE_CONV DEPTH_CONV [INT_OF_NUM_POW; INT_OF_NUM_REM] THENC
  ONCE_DEPTH_CONV EXP_MOD_CONV THENC INT_REDUCE_CONV;;

let AVX2_INVERSE_NTT_CONV =
  GEN_REWRITE_CONV I [AVX2_INVERSE_NTT_ALT] THENC
  NUM_REDUCE_CONV THENC ONCE_DEPTH_CONV let_CONV THENC
  LAND_CONV EXPAND_ISUM_CONV THENC
  DEPTH_CONV NUM_RED_CONV THENC
  GEN_REWRITE_CONV ONCE_DEPTH_CONV [AVX2_NTT_ORDER_CLAUSES'] THENC
  DEPTH_CONV NUM_RED_CONV THENC
  GEN_REWRITE_CONV DEPTH_CONV [INT_OF_NUM_POW; INT_OF_NUM_REM] THENC
  ONCE_DEPTH_CONV EXP_MOD_CONV THENC INT_REDUCE_CONV;;

let AVX2_BASEMUL_CONV =
  GEN_REWRITE_CONV I [avx2_basemul] THENC NUM_REDUCE_CONV THENC
  GEN_REWRITE_CONV ONCE_DEPTH_CONV [AVX2_NTT_ORDER_CLAUSES] THENC
  TOP_DEPTH_CONV let_CONV THENC NUM_REDUCE_CONV;;

(* ------------------------------------------------------------------------- *)
(* Abbreviate the Barrett reductions and Montgomery multiplications in the   *)
(* code.                                                                     *)
(* ------------------------------------------------------------------------- *)

let barred_x86 = define
 `(barred_x86:int16->int16) x =
  word_sub
   (x)
   (word_mul
     (word_ishr
       (word_subword
         (word_mul ((word_sx x):int32) (word 20159))
         (16,16))
       (10))
     (word 3329))`;;

(* Like barred_x86, but the last shift rounds. The result is then the        *)
(* representative modulo 3329 of smallest absolute value.                    *)

let barred_centered_x86 = define
 `(barred_centered_x86:int16->int16) x =
  word_sub
   (x)
   (word_mul
     (word_subword
       (word_add
         (word_ushr
           (word_mul
             ((word_sx (word_subword
               (word_mul ((word_sx x):int32) (word 20159))
               (16,16):int16)):int32)
             (word 32))
           (14))
         (word 1))
       (1,16))
     (word 3329))`;;

let montmul_x86 = define
  `montmul_x86 (x : int16) (y :int16) =
   word_sub
     (word_subword (word_mul (word_sx y : int32) (word_sx x)) (16,16) : int16)
     (word_subword
        (word_mul (word 3329) (word_sx (word_mul y (word_mul (word 62209) x)) : int32))
        (16,16))
  `;;

let ntt_montmul = define
 `ntt_montmul (a:int32, b:int16) (x:int16) =
  word_sub
  (word_subword (word_mul (word_sx (x:int16)) a:int32) (16,16):int16)
  (word_subword
    (word_mul (word_sx
      ((word_mul (x:int16) b:int16)))
      (word 3329:int32))
    (16,16))`;;

let ntt_montmul_add = prove
 (`word_add y (ntt_montmul (a, b) x) =
   word_sub
   (word_add
       (y)
       (word_subword (word_mul (word_sx (x:int16)) a:int32) (16,16):int16))
   (word_subword
     (word_mul (word_sx
       ((word_mul (x:int16) b:int16)))
       (word 3329:int32))
     (16,16))`,
  REWRITE_TAC[ntt_montmul] THEN CONV_TAC WORD_RULE);;

let ntt_montmul_sub = prove
 (`word_sub y (ntt_montmul (a, b) x) =
   word_add
   (word_sub
       (y)
       (word_subword (word_mul (word_sx (x:int16)) a:int32) (16,16):int16))
   (word_subword
     (word_mul (word_sx
       ((word_mul (x:int16) b:int16)))
       (word 3329:int32))
     (16,16))`,
  REWRITE_TAC[ntt_montmul] THEN CONV_TAC WORD_RULE);;

(* The forms of both multiplications in the base multiplication, where the   *)
(* multiple of 3329 is computed from y * 3329^-1. In the second one, the     *)
(* other factor is a constant from the table.                                *)

let MONTMUL_X86_ALT = prove
 (`montmul_x86 x y =
   word_sub
     (word_subword (word_mul (word_sx y:int32) (word_sx x)) (16,16):int16)
     (word_subword
       (word_mul (word_sx (word_mul (word_mul y (word 62209)) x):int32)
                 (word 3329))
       (16,16))`,
  REWRITE_TAC[montmul_x86] THEN
  GEN_REWRITE_TAC (LAND_CONV o RAND_CONV o ONCE_DEPTH_CONV) [WORD_MUL_SYM] THEN
  REPEAT(AP_TERM_TAC ORELSE AP_THM_TAC) THEN CONV_TAC WORD_RULE);;

let NTT_MONTMUL_CONST = prove
 (`ntt_montmul (word m,word(62209 * n)) x =
   word_sub
     (word_subword (word_mul (word_sx x:int32) (word m)) (16,16):int16)
     (word_subword
       (word_mul (word_sx (word_mul (word_mul x (word 62209)) (word n)):int32)
                 (word 3329))
       (16,16))`,
  REWRITE_TAC[ntt_montmul; GSYM WORD_MUL_ASSOC] THEN
  REWRITE_TAC[WORD_RULE `word_mul (word m) (word n) = word(m * n)`]);;

(* ------------------------------------------------------------------------- *)
(* Rules for coefficients that change between 32 and 16 bits. All but the    *)
(* first are for SIMD_SIMPLIFY_TAC, which applies them from right to left.   *)
(* ------------------------------------------------------------------------- *)

let IVAL_WORD_SUBWORD_LOW = prove
 (`!x:int32. abs(ival x) <= &32767
             ==> ival(word_subword x (0,16):int16) = ival x`,
  REWRITE_TAC[INT_ABS_BOUNDS] THEN BITBLAST_TAC);;

let WORD_SUBWORD_SHL_16 = WORD_BLAST
 `word_subword (x:int32) (0,16):int16 = word_subword (word_shl x 16) (16,16)`;;

(* VPSHUFB moves a 16-bit element as two bytes. *)

let WORD_JOIN_BYTES_16 = WORD_BLAST
 `x:int16 = word_join (word_subword x (8,8):byte) (word_subword x (0,8):byte)`;;

let WORD_JOIN_BYTES_32 = WORD_BLAST
 `word_subword (x:int32) (0,16):int16 =
  word_join (word_subword x (8,8):byte) (word_subword x (0,8):byte)`;;

(* Sign extension of the lower and the upper half of a 32-bit element. *)

let WORD_SX_JOIN_LOWER = WORD_BLAST
 `word_sx (l:int16):int32 =
  word_ishr (word_shl (word_join (h:int16) l) 16) 16`;;

let WORD_SX_JOIN_UPPER = WORD_BLAST
 `word_sx (h:int16):int32 = word_ishr (word_join h (l:int16)) 16`;;

(* ------------------------------------------------------------------------- *)
(* Congruence and bounds of these operations.                                *)
(* ------------------------------------------------------------------------- *)

let CONGBOUND_BARRED_X86 = prove
 (`!a a' l u.
        ((ival a == a') (mod &3329) /\ l <= ival a /\ ival a <= u)
        ==> (ival(barred_x86 a) == a') (mod &3329) /\
            &0 <= ival(barred_x86 a) /\ ival(barred_x86 a) <= &6657`,
  REPEAT GEN_TAC THEN STRIP_TAC THEN REWRITE_TAC[barred_x86] THEN
  REWRITE_TAC[WORD_BLAST
   `word_ishr (word_subword (x:int32) (16,16):int16) 10 =
    word_sx(word_ishr x 26)`] THEN
  REWRITE_TAC[WORD_RULE
   `word_sub a (word_mul b (word n)) = iword(ival a - ival b * &n)`] THEN
  REWRITE_TAC[BITBLAST_RULE
   `ival(word_sx(word_ishr (x:int32) 26):int16) = ival(word_ishr x 26)`] THEN
  REWRITE_TAC[WORD_MUL_IMODULAR; imodular; IVAL_WORD_ISHR] THEN
  SIMP_TAC[IVAL_WORD_SX; DIMINDEX_32; DIMINDEX_16; ARITH] THEN
  CONV_TAC WORD_REDUCE_CONV THEN
  SUBGOAL_THEN
   `ival(iword(ival(a:int16) * &20159):int32) = ival a * &20159`
  SUBST1_TAC THENL
   [MATCH_MP_TAC IVAL_IWORD THEN REWRITE_TAC[DIMINDEX_32] THEN BOUNDER_TAC[];
    ALL_TAC] THEN
  W(MP_TAC o PART_MATCH (lhand o rand) IVAL_IWORD o
    lhand o rator o lhand o snd) THEN
  ANTS_TAC THENL
   [MP_TAC(ISPEC `a:int16` IVAL_BOUND) THEN REWRITE_TAC[DIMINDEX_16] THEN
    CONV_TAC NUM_REDUCE_CONV THEN INT_ARITH_TAC;
    DISCH_THEN SUBST1_TAC] THEN
  ASM_REWRITE_TAC[INTEGER_RULE
   `(a - x * p:int == a') (mod p) <=> (a == a') (mod p)`] THEN
  MP_TAC(ISPEC `a:int16` IVAL_BOUND) THEN REWRITE_TAC[DIMINDEX_16] THEN
  CONV_TAC NUM_REDUCE_CONV THEN INT_ARITH_TAC
 );;

let BARRED_CENTERED_X86 = prove
 (`!x. (ival(barred_centered_x86 x) == ival x) (mod &3329) /\
       abs(ival(barred_centered_x86 x)) <= &1664`,
  let lemma = prove
   (`!x:int32. ival(word_subword x (16,16):int16) = ival x div &65536`,
    GEN_TAC THEN TRANS_TAC EQ_TRANS `ival(word_ishr (x:int32) 16)` THEN
    CONJ_TAC THENL [BITBLAST_TAC; REWRITE_TAC[IVAL_WORD_ISHR]] THEN
    CONV_TAC INT_REDUCE_CONV)
  and rlemma = prove
   (`!x:int16. ival(word_subword
                (word_add (word_ushr
                   (word_mul (word_sx x:int32) (word 32)) 14) (word 1))
                (1,16):int16) =
               (ival x + &512) div &1024`,
    GEN_TAC THEN
    TRANS_TAC EQ_TRANS
     `ival(word_ishr (word_add (word_sx (x:int16):int32) (word 512)) 10)` THEN
    CONJ_TAC THENL [BITBLAST_TAC; REWRITE_TAC[IVAL_WORD_ISHR]] THEN
    CONV_TAC INT_REDUCE_CONV THEN AP_THM_TAC THEN AP_TERM_TAC THEN
    REWRITE_TAC[WORD_ADD_IMODULAR; imodular] THEN
    SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
    CONV_TAC WORD_REDUCE_CONV THEN MATCH_MP_TAC IVAL_IWORD THEN
    REWRITE_TAC[DIMINDEX_32] THEN BOUNDER_TAC[]) in
  GEN_TAC THEN REWRITE_TAC[barred_centered_x86] THEN
  REWRITE_TAC[WORD_RULE
   `word_sub a (word_mul b (word n)) = iword(ival a - ival b * &n)`] THEN
  REWRITE_TAC[rlemma; lemma] THEN
  SUBGOAL_THEN
   `ival(word_mul (word_sx (x:int16)) (word 20159):int32) = ival x * &20159`
  SUBST1_TAC THENL
   [REWRITE_TAC[WORD_MUL_IMODULAR; imodular] THEN
    SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
    CONV_TAC WORD_REDUCE_CONV THEN MATCH_MP_TAC IVAL_IWORD THEN
    REWRITE_TAC[DIMINDEX_32] THEN BOUNDER_TAC[];
    ALL_TAC] THEN
  MP_TAC(ISPEC `x:int16` IVAL_BOUND) THEN REWRITE_TAC[DIMINDEX_16] THEN
  CONV_TAC NUM_REDUCE_CONV THEN CONV_TAC INT_REDUCE_CONV THEN STRIP_TAC THEN
  SUBGOAL_THEN
   `abs(ival(x:int16) -
        (((ival x * &20159) div &65536 + &512) div &1024) * &3329) <= &1664`
  ASSUME_TAC THENL [ASM_INT_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN
   `ival(iword(ival(x:int16) -
        (((ival x * &20159) div &65536 + &512) div &1024) * &3329):int16) =
    ival x - (((ival x * &20159) div &65536 + &512) div &1024) * &3329`
  SUBST1_TAC THENL
   [MATCH_MP_TAC IVAL_IWORD THEN REWRITE_TAC[DIMINDEX_16] THEN
    CONV_TAC NUM_REDUCE_CONV THEN CONV_TAC INT_REDUCE_CONV THEN
    ASM_INT_ARITH_TAC;
    ASM_REWRITE_TAC[INTEGER_RULE
     `(a - x * p:int == a) (mod p)`]]);;

let CONGBOUND_MONTMUL_X86 = prove
 (`!x y. ((ival x == x') (mod &3329) /\ lx <= ival x /\ ival x <= ux) /\
         ((ival y == y') (mod &3329) /\ ly <= ival y /\ ival y <= uy)
         ==> (ival(montmul_x86 x y) ==
              &(inverse_mod 3329 65536) * x' * y') (mod &3329) /\
             (min (lx * ly) (min (lx * uy) (min (ux * ly) (ux * uy))) -
              &109081343) div &65536 <= ival(montmul_x86 x y) /\
             ival(montmul_x86 x y)
             <= (max (lx * ly) (max (lx * uy) (max (ux * ly) (ux * uy))) +
                 &109150207) div &65536`,
  let lemma = prove
   (`l:int <= x /\ x <= u
     ==> !a. a * l <= a * x /\ a * x <= a * u \/
             a * u <= a * x /\ a * x <= a * l`,
    MESON_TAC[INT_LE_NEGTOTAL; INT_LE_LMUL;
              INT_ARITH `a * x:int <= a * y <=> --a * y <= --a * x`])
  and ilemma = prove
   (`!x:int32. ival(word_subword x (16,16):int16) = ival x div &2 pow 16`,
    REWRITE_TAC[GSYM DIMINDEX_16; GSYM IVAL_WORD_ISHR] THEN
    GEN_TAC THEN REWRITE_TAC[DIMINDEX_16] THEN BITBLAST_TAC) in
  let mainlemma = prove
   (`!x:int32 y:int32.
          (ival x == ival y) (mod (&2 pow 16))
          ==> &2 pow 16 *
              ival(word_sub (word_subword x (16,16))
                            (word_subword y (16,16)):int16) =
              ival(word_sub x y)`,
    REPEAT STRIP_TAC THEN MATCH_MP_TAC(INT_ARITH
     `b rem &2 pow 16 = &0 /\ a = &2 pow 16 * b div &2 pow 16 ==> a = b`) THEN
    CONJ_TAC THENL
     [REWRITE_TAC[WORD_SUB_IMODULAR; imodular; INT_REM_EQ_0] THEN
      SIMP_TAC[INT_DIVIDES_IVAL_IWORD; DIMINDEX_32; ARITH] THEN
      POP_ASSUM MP_TAC THEN CONV_TAC INTEGER_RULE;
      AP_TERM_TAC THEN REWRITE_TAC[GSYM ilemma] THEN AP_TERM_TAC] THEN
    FIRST_X_ASSUM(MP_TAC o GEN_REWRITE_RULE I [GSYM INT_REM_EQ]) THEN
    SIMP_TAC[INT_REM_IVAL; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
    BITBLAST_TAC) in
  REPEAT GEN_TAC THEN DISCH_TAC THEN
  CONV_TAC NUM_REDUCE_CONV THEN CONV_TAC(ONCE_DEPTH_CONV INVERSE_MOD_CONV) THEN
  MP_TAC(SPECL [`&169:int`; `(&2:int) pow 16`; `&3329:int`] (INTEGER_RULE
 `!d e n:int. (e * d == &1) (mod n)
              ==> !x y. ((x == d * y) (mod n) <=> (e * x == y) (mod n))`)) THEN
  ANTS_TAC THENL
   [REWRITE_TAC[GSYM INT_REM_EQ] THEN INT_ARITH_TAC;
    DISCH_THEN(fun th -> REWRITE_TAC[th])] THEN
  ONCE_REWRITE_TAC[INT_ARITH
   `l:int <= x <=> &2 pow 16 * l <= &2 pow 16 * x`] THEN
  REWRITE_TAC[montmul_x86] THEN
  REWRITE_TAC[WORD_MUL_IMODULAR; imodular] THEN
  SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
  CONV_TAC WORD_REDUCE_CONV THEN
  REWRITE_TAC[WORD_RULE
   `!x:int16 y:int16.
        iword(ival y * ival(iword(c * ival x):int16)):int16 =
        iword(c * ival x * ival y)`] THEN
  W(MP_TAC o PART_MATCH (lhand o rand) mainlemma o
   lhand o rator o lhand o snd) THEN
  ANTS_TAC THENL
   [SIMP_TAC[GSYM INT_REM_EQ; INT_REM_IVAL_IWORD; DIMINDEX_32; ARITH] THEN
    ONCE_REWRITE_TAC[GSYM INT_MUL_REM] THEN
    SIMP_TAC[INT_REM_IVAL_IWORD; DIMINDEX_16; ARITH; DIMINDEX_32] THEN
    REWRITE_TAC[GSYM INT_REM_EQ] THEN CONV_TAC INT_REM_DOWN_CONV THEN
    REWRITE_TAC[INT_REM_EQ] THEN MATCH_MP_TAC(INTEGER_RULE
     `(a * b:int == &1) (mod p) ==> (y * x == a * b * x * y) (mod p)`) THEN
    REWRITE_TAC[GSYM INT_REM_EQ] THEN INT_ARITH_TAC;
    DISCH_THEN SUBST1_TAC THEN REWRITE_TAC[GSYM IWORD_INT_SUB]] THEN
  W(MP_TAC o PART_MATCH (lhand o rand) IVAL_IWORD o
    lhand o rator o lhand o snd) THEN
  ANTS_TAC THENL
   [REWRITE_TAC[DIMINDEX_32; ARITH] THEN BOUNDER_TAC[];
    DISCH_THEN SUBST1_TAC] THEN
  ONCE_REWRITE_TAC[INT_ARITH `ival x * ival y = ival y * ival x`] THEN
  ASM_SIMP_TAC[INTEGER_RULE
   `(x:int == x') (mod p) /\ (y == y') (mod p)
    ==> (x * y - p * z == x' * y') (mod p)`] THEN
  MATCH_MP_TAC(INT_ARITH
  `(l <= p /\ p <= u) /\ (&65535 - c <= q /\ q <= b)
   ==> &2 pow 16 * (l - b) div &65536 <= p - q /\
       p - q <= &2 pow 16 * (u + c) div &65536`) THEN
  CONJ_TAC THENL [ALL_TAC; BOUNDER_TAC[]] THEN
  FIRST_X_ASSUM(CONJUNCTS_THEN(MP_TAC o CONJUNCT2)) THEN
  DISCH_THEN(ASSUME_TAC o SPEC `ival(x:int16)` o MATCH_MP lemma) THEN
  DISCH_THEN(MP_TAC o MATCH_MP lemma) THEN DISCH_THEN(fun th ->
        ASSUME_TAC(SPEC `ly:int` th) THEN ASSUME_TAC(SPEC `uy:int` th)) THEN
  ASM_INT_ARITH_TAC);;

let CONGBOUND_NTT_MONTMUL = prove
 (`!x x' lx ux.
       ((ival x == x') (mod &3329) /\ lx <= ival x /\ ival x <= ux)
       ==> !a b. --(&32768) <= ival a /\
                 ival a <= &32767 /\
                 (&3329 * ival b) rem &65536 = ival a rem &65536
                 ==> (ival(ntt_montmul (a,b) x) ==
                     &(inverse_mod 3329 65536) * ival a * x')
                     (mod &3329) /\
                     (min (ival a * lx) (ival a * ux) - &109081343)
                     div &65536 <= ival(ntt_montmul (a,b) x) /\
                     ival(ntt_montmul (a,b) x) <=
                     (max (ival a * lx) (ival a * ux) + &109150208)
                     div &2 pow 16`,
  let lemma = prove
   (`l:int <= x /\ x <= u
     ==> !a. a * l <= a * x /\ a * x <= a * u \/
             a * u <= a * x /\ a * x <= a * l`,
    MESON_TAC[INT_LE_NEGTOTAL; INT_LE_LMUL;
              INT_ARITH `a * x:int <= a * y <=> --a * y <= --a * x`])
  and ilemma = prove
   (`!x:int32. ival(word_subword x (16,16):int16) = ival x div &2 pow 16`,
    REWRITE_TAC[GSYM DIMINDEX_16; GSYM IVAL_WORD_ISHR] THEN
    GEN_TAC THEN REWRITE_TAC[DIMINDEX_16] THEN BITBLAST_TAC) in
  let mainlemma = prove
   (`!x:int32 y:int32.
          (ival x == ival y) (mod (&2 pow 16))
          ==> &2 pow 16 *
              ival(word_sub (word_subword x (16,16))
                            (word_subword y (16,16)):int16) =
              ival(word_sub x y)`,
    REPEAT STRIP_TAC THEN MATCH_MP_TAC(INT_ARITH
     `b rem &2 pow 16 = &0 /\ a = &2 pow 16 * b div &2 pow 16 ==> a = b`) THEN
    CONJ_TAC THENL
     [REWRITE_TAC[WORD_SUB_IMODULAR; imodular; INT_REM_EQ_0] THEN
      SIMP_TAC[INT_DIVIDES_IVAL_IWORD; DIMINDEX_32; ARITH] THEN
      POP_ASSUM MP_TAC THEN CONV_TAC INTEGER_RULE;
      AP_TERM_TAC THEN REWRITE_TAC[GSYM ilemma] THEN AP_TERM_TAC] THEN
    FIRST_X_ASSUM(MP_TAC o GEN_REWRITE_RULE I [GSYM INT_REM_EQ]) THEN
    SIMP_TAC[INT_REM_IVAL; DIMINDEX_16; DIMINDEX_32; ARITH] THEN
    BITBLAST_TAC) in
  REPEAT GEN_TAC THEN DISCH_TAC THEN REPEAT GEN_TAC THEN STRIP_TAC THEN
  CONV_TAC NUM_REDUCE_CONV THEN CONV_TAC(ONCE_DEPTH_CONV INVERSE_MOD_CONV) THEN
  MP_TAC(SPECL [`&169:int`; `(&2:int) pow 16`; `&3329:int`] (INTEGER_RULE
 `!d e n:int. (e * d == &1) (mod n)
              ==> !x y. ((x == d * y) (mod n) <=> (e * x == y) (mod n))`)) THEN
  ANTS_TAC THENL
   [REWRITE_TAC[GSYM INT_REM_EQ] THEN INT_ARITH_TAC;
    DISCH_THEN(fun th -> REWRITE_TAC[th])] THEN
  ONCE_REWRITE_TAC[INT_ARITH
   `l:int <= x <=> &2 pow 16 * l <= &2 pow 16 * x`] THEN
  REWRITE_TAC[ntt_montmul] THEN
  REWRITE_TAC[WORD_MUL_IMODULAR; imodular] THEN
  SIMP_TAC[IVAL_WORD_SX; DIMINDEX_32; DIMINDEX_32; ARITH] THEN
  CONV_TAC WORD_REDUCE_CONV THEN
  W(MP_TAC o PART_MATCH (lhand o rand) mainlemma o
   lhand o rator o lhand o snd) THEN
  ANTS_TAC THENL
   [SIMP_TAC[GSYM INT_REM_EQ; INT_REM_IVAL_IWORD; DIMINDEX_32; ARITH] THEN
    SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH_LE; ARITH_LT] THEN
    ONCE_REWRITE_TAC[GSYM INT_MUL_REM] THEN
    REWRITE_TAC[REWRITE_RULE[GSYM INT_REM_EQ] IVAL_IWORD_CONG;
                GSYM DIMINDEX_16] THEN
    REWRITE_TAC[DIMINDEX_16] THEN CONV_TAC INT_REM_DOWN_CONV THEN
    REWRITE_TAC[GSYM INT_MUL_ASSOC] THEN
    ONCE_REWRITE_TAC[GSYM INT_MUL_REM] THEN
    AP_THM_TAC THEN AP_TERM_TAC THEN AP_TERM_TAC THEN
    CONV_TAC INT_REDUCE_CONV THEN ASM_REWRITE_TAC[INT_MUL_SYM];
    DISCH_THEN SUBST1_TAC THEN REWRITE_TAC[GSYM IWORD_INT_SUB]] THEN
  W(MP_TAC o PART_MATCH (lhand o rand) IVAL_IWORD o
    lhand o rator o lhand o snd) THEN
  ANTS_TAC THENL
   [SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH_LE; ARITH_LT] THEN
    REWRITE_TAC[DIMINDEX_32; ARITH] THEN ASM BOUNDER_TAC[];
    DISCH_THEN SUBST1_TAC] THEN
  SIMP_TAC[IVAL_WORD_SX; DIMINDEX_16; DIMINDEX_32; ARITH_LE; ARITH_LT] THEN
  ASM_SIMP_TAC[INTEGER_RULE
   `(x:int == x') (mod p) ==> (x * a - q * p == a * x') (mod p)`] THEN
  REWRITE_TAC[GSYM(INT_REDUCE_CONV `(&2:int) pow 16`)] THEN
  MATCH_MP_TAC(INT_ARITH
  `(l <= p /\ p <= u) /\ (&65535 - c <= q /\ q <= b)
   ==> &2 pow 16 * (l - b) div &2 pow 16 <= p - q /\
       p - q <= &2 pow 16 * (u + c) div &2 pow 16`) THEN
  CONJ_TAC THENL [ALL_TAC; BOUNDER_TAC[]] THEN
  FIRST_X_ASSUM(MP_TAC o SPEC `ival(a:int32)` o
    MATCH_MP lemma o CONJUNCT2) THEN
  INT_ARITH_TAC);;

let CONGBOUND_WORD_SUBWORD_LOW = prove
 (`!(x:int32) x' l u.
        ((ival x == x') (mod &3329) /\ l <= ival x /\ ival x <= u)
        ==> --(&32767) <= l /\ u <= &32767
            ==> (ival(word_subword x (0,16):int16) == x') (mod &3329) /\
                l <= ival(word_subword x (0,16):int16) /\
                ival(word_subword x (0,16):int16) <= u`,
  REPEAT GEN_TAC THEN STRIP_TAC THEN STRIP_TAC THEN
  MP_TAC(SPEC `x:int32` IVAL_WORD_SUBWORD_LOW) THEN ANTS_TAC THENL
   [ASM_INT_ARITH_TAC; DISCH_THEN(fun th -> ASM_REWRITE_TAC[th])]);;

(* ------------------------------------------------------------------------- *)
(* The congruence-bound propagation engine for terms with these operations.  *)
(* Their congruences and bounds are derived first, and are then available to *)
(* ASM_CONGBOUND_RULE like those of assumptions.                             *)
(* ------------------------------------------------------------------------- *)

let ASM_SMALL_CONGBOUND_RULE =
  let rec rule lfn tm = ASM_CONGBOUND_RULE (extend lfn tm) tm
  and rule_3329 lfn tm = WEAKEN_INTCONG_RULE (num 3329) (rule lfn tm)
  and extend lfn tm =
    if defined lfn tm then lfn else
    match tm with
      Comb(Comb(Const("montmul_x86",_),ltm),rtm) ->
        let th = CONJ (rule_3329 lfn ltm) (rule_3329 lfn rtm) in
        (tm |-> CONCL_BOUNDS_RULE(MATCH_MP CONGBOUND_MONTMUL_X86 th)) lfn
    | Comb(Const("barred_x86",_),t) ->
        (tm |-> MATCH_MP CONGBOUND_BARRED_X86 (rule_3329 lfn t)) lfn
    | Comb(Comb(Const("ntt_montmul",_),ab),t) ->
        let atm,btm = dest_pair ab
        and th = MATCH_MP CONGBOUND_NTT_MONTMUL (rule_3329 lfn t) in
        (tm |-> CONCL_BOUNDS_RULE(SIDE_ELIM_RULE(SPECL [atm;btm] th))) lfn
    | Comb(Comb(Const("word_subword",_),t),_) ->
        let th = MATCH_MP CONGBOUND_WORD_SUBWORD_LOW (rule_3329 lfn t) in
        (tm |-> SIDE_ELIM_RULE th) lfn
    | Comb(ltm,rtm) -> extend (extend lfn ltm) rtm
    | _ -> lfn in
  rule;;

let rec LOCAL_SMALL_CONGBOUND_RULE lfn asms =
  match asms with
    [] -> lfn
  | th::ths ->
      let bod,var = dest_eq (concl th) in
      let th1 = ASM_SMALL_CONGBOUND_RULE lfn bod in
      let th2 = SUBS[th] th1 in
      let lfn' = (var |-> th2) lfn in
      LOCAL_SMALL_CONGBOUND_RULE lfn' ths;;
