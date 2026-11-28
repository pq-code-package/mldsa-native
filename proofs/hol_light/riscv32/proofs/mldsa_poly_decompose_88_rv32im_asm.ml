(*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Decompose for GAMMA2 = (q-1)/88.                                         *)
(* ========================================================================= *)

(* This file proves that the RV32 routine replaces each coefficient r of a0
   by the low part of Decompose(r) and writes the high part to a1.
   `MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_CORRECT` states this for a call of
   the routine, and `MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_SAFE` proves that
   the call reads only a0, writes only a0 and a1, and that its trace does
   not depend on the coefficients. *)

needs "s2n_bignum/riscv/proofs/base.ml";;

(**** print_literal_from_elf
 "riscv32/mldsa/mldsa_poly_decompose_88_rv32im_asm.o";;
 ****)

let mldsa_poly_decompose_88_mc = define_assert_from_elf
  "mldsa_poly_decompose_88_mc"
  "riscv32/mldsa/mldsa_poly_decompose_88_rv32im_asm.o"
(*** BYTECODE START ***)
[
  0x000032b7;       (* riscv_LUI T0 (word 12288) *)
  0xc0b28293;       (* riscv_ADDI T0 T0 (word 4294966283) *)
  0x00800337;       (* riscv_LUI T1 (word 8388608) *)
  0x0002f3b7;       (* riscv_LUI T2 (word 192512) *)
  0x80038393;       (* riscv_ADDI T2 T2 (word 4294965248) *)
  0x003ffe37;       (* riscv_LUI T3 (word 4190208) *)
  0x007feeb7;       (* riscv_LUI T4 (word 8380416) *)
  0x001e8e93;       (* riscv_ADDI T4 T4 (word 1) *)
  0x40058613;       (* riscv_ADDI A2 A1 (word 1024) *)
  0x0005a683;       (* riscv_LW A3 A1 (word 0) *)
  0x0045a703;       (* riscv_LW A4 A1 (word 4) *)
  0x07f68793;       (* riscv_ADDI A5 A3 (word 127) *)
  0x0077d793;       (* riscv_SRLI A5 A5 7 *)
  0x025787b3;       (* riscv_MUL A5 A5 T0 *)
  0x006787b3;       (* riscv_ADD A5 A5 T1 *)
  0x0187d793;       (* riscv_SRLI A5 A5 24 *)
  0x02c7bf13;       (* riscv_SLTIU T5 A5 (word 44) *)
  0x41e00f33;       (* riscv_SUB T5 ZERO T5 *)
  0x01e7f7b3;       (* riscv_AND A5 A5 T5 *)
  0x02778f33;       (* riscv_MUL T5 A5 T2 *)
  0x41e686b3;       (* riscv_SUB A3 A3 T5 *)
  0x40de0fb3;       (* riscv_SUB T6 T3 A3 *)
  0x41ffdf93;       (* riscv_SRAI T6 T6 31 *)
  0x01dfffb3;       (* riscv_AND T6 T6 T4 *)
  0x41f686b3;       (* riscv_SUB A3 A3 T6 *)
  0x07f70813;       (* riscv_ADDI A6 A4 (word 127) *)
  0x00785813;       (* riscv_SRLI A6 A6 7 *)
  0x02580833;       (* riscv_MUL A6 A6 T0 *)
  0x00680833;       (* riscv_ADD A6 A6 T1 *)
  0x01885813;       (* riscv_SRLI A6 A6 24 *)
  0x02c83f13;       (* riscv_SLTIU T5 A6 (word 44) *)
  0x41e00f33;       (* riscv_SUB T5 ZERO T5 *)
  0x01e87833;       (* riscv_AND A6 A6 T5 *)
  0x02780f33;       (* riscv_MUL T5 A6 T2 *)
  0x41e70733;       (* riscv_SUB A4 A4 T5 *)
  0x40ee0fb3;       (* riscv_SUB T6 T3 A4 *)
  0x41ffdf93;       (* riscv_SRAI T6 T6 31 *)
  0x01dfffb3;       (* riscv_AND T6 T6 T4 *)
  0x41f70733;       (* riscv_SUB A4 A4 T6 *)
  0x00f52023;       (* riscv_SW A5 A0 (word 0) *)
  0x01052223;       (* riscv_SW A6 A0 (word 4) *)
  0x00d5a023;       (* riscv_SW A3 A1 (word 0) *)
  0x00e5a223;       (* riscv_SW A4 A1 (word 4) *)
  0x00850513;       (* riscv_ADDI A0 A0 (word 8) *)
  0x00858593;       (* riscv_ADDI A1 A1 (word 8) *)
  0xf6c598e3;       (* riscv_BNE A1 A2 (word 4294967152) *)
  0x00008067       (* riscv_JALR ZERO RA (word 0) *)
];;
(*** BYTECODE END ***)

let MLDSA_POLY_DECOMPOSE_88_EXEC =
  RISCV_MK_EXEC_RULE mldsa_poly_decompose_88_mc;;

let LENGTH_MLDSA_POLY_DECOMPOSE_88_MC =
  REWRITE_CONV[mldsa_poly_decompose_88_mc]
    `LENGTH mldsa_poly_decompose_88_mc`
  |> CONV_RULE (RAND_CONV LENGTH_CONV);;

needs "mldsa_native/riscv32/proofs/mldsa_specs_aux.ml";;

(* ------------------------------------------------------------------------- *)
(* One coefficient.                                                          *)
(*                                                                           *)
(* rv32_decompose_88_hi and rv32_decompose_88_lo are the words the routine   *)
(* computes for a coefficient x. For val x < q they are the high and low     *)
(* parts of Decompose: with f = (x + 127) >> 7, the high part rounded half   *)
(* down is (f * 11275 + 2^23) >> 24, and its wrap-around value 44 is mapped  *)
(* to 0. The low part is x minus the high part times 2*GAMMA2, minus q if    *)
(* that exceeds (q-1)/2.                                                     *)
(* ------------------------------------------------------------------------- *)

let rv32_decompose_88_hi = new_definition
 `rv32_decompose_88_hi (x:int32):int32 =
    word_and
     (word_ushr
       (word_add
         (word_mul (word_ushr (word_add x (word 127)) 7) (word 11275))
         (word 8388608))
       24)
     (word_sub (word 0)
       (if val
            (word_ushr
              (word_add
                (word_mul (word_ushr (word_add x (word 127)) 7)
                          (word 11275))
                (word 8388608))
              24) < 44
        then word 1 else word 0))`;;

let rv32_decompose_88_lo = new_definition
 `rv32_decompose_88_lo (x:int32):int32 =
    let t = word_sub x (word_mul (rv32_decompose_88_hi x) (word 190464)) in
    word_sub t (word_and (word_ishr (word_sub (word 4190208) t) 31)
                         (word 8380417))`;;

let DECOMPOSE_ROUND_88 = prove
 (`!r. r < 8380417
       ==> (((r + 127) DIV 128) * 11275 + 8388608) DIV 16777216 =
           (if r MOD 190464 * 2 <= 190464 then r DIV 190464
            else r DIV 190464 + 1)`,
  GEN_TAC THEN DISCH_TAC THEN
  ABBREV_TAC `k = (r + 95231) DIV 190464` THEN
  MP_TAC(SPECL [`r + 95231`; `190464`] DIVISION) THEN
  MP_TAC(SPECL [`r:num`; `190464`] DIVISION) THEN
  MP_TAC(SPECL [`r + 127`; `128`] DIVISION) THEN
  ASM_REWRITE_TAC[ARITH_EQ] THEN
  ABBREV_TAC `f = (r + 127) DIV 128` THEN
  ABBREV_TAC `q = r DIV 190464` THEN
  ABBREV_TAC `s = r MOD 190464` THEN
  REPEAT STRIP_TAC THEN
  SUBGOAL_THEN `k <= 44` ASSUME_TAC THENL [ASM_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN `f + 743 >= 1488 * k /\ f <= 1488 * k + 744`
  STRIP_ASSUME_TAC THENL [ASM_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN `(f * 11275 + 8388608) DIV 16777216 = k` SUBST1_TAC THENL
   [MATCH_MP_TAC DIV_SANDWICH THEN ASM_ARITH_TAC; ALL_TAC] THEN
  COND_CASES_TAC THEN ASM_ARITH_TAC);;

let RV32_DECOMPOSE_88_ROUND_VAL = prove
 (`!x:int32. val x < 8380417
     ==> val(word_ushr
              (word_add
                (word_mul (word_ushr (word_add x (word 127)) 7)
                          (word 11275))
                (word 8388608))
              24) =
         (if val x MOD 190464 * 2 <= 190464 then val x DIV 190464
          else val x DIV 190464 + 1)`,
  GEN_TAC THEN DISCH_TAC THEN
  FIRST_ASSUM(fun th -> REWRITE_TAC[GSYM(MATCH_MP DECOMPOSE_ROUND_88 th)]) THEN
  REWRITE_TAC[VAL_WORD_USHR; VAL_WORD_ADD; VAL_WORD_MUL; VAL_WORD;
              DIMINDEX_32] THEN
  CONV_TAC NUM_REDUCE_CONV THEN
  SUBGOAL_THEN `(val(x:int32) + 127) MOD 4294967296 = val x + 127`
  SUBST1_TAC THENL [MATCH_MP_TAC MOD_LT THEN ASM_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN `(val(x:int32) + 127) DIV 128 <= 65472` ASSUME_TAC THENL
   [ASM_SIMP_TAC[RDIV_LT_EQ; ARITH_RULE `a <= b <=> a < b + 1`; ARITH_EQ] THEN
    ASM_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN
   `((val(x:int32) + 127) DIV 128 * 11275) MOD 4294967296 =
    (val x + 127) DIV 128 * 11275` SUBST1_TAC THENL
   [MATCH_MP_TAC MOD_LT THEN ASM_ARITH_TAC; ALL_TAC] THEN
  SUBGOAL_THEN
   `((val(x:int32) + 127) DIV 128 * 11275 + 8388608) MOD 4294967296 =
    (val x + 127) DIV 128 * 11275 + 8388608` SUBST1_TAC THENL
   [MATCH_MP_TAC MOD_LT THEN ASM_ARITH_TAC; REFL_TAC]);;

let RV32_SIGN_MASK_Q = prove
 (`!y:int32. word_and (word_ishr y 31) (word 8380417) =
             if ival y < &0 then word 8380417 else word 0`,
  GEN_TAC THEN
  REWRITE_TAC[GSYM(REWRITE_RULE[DIMINDEX_32; ARITH] (ISPEC `y:int32` MSB_IVAL))] THEN
  BITBLAST_TAC);;

let IVAL_IWORD_32 = prove
 (`!z. --(&2147483648) <= z /\ z < &2147483648 ==> ival(iword z:int32) = z`,
  GEN_TAC THEN STRIP_TAC THEN MATCH_MP_TAC IVAL_IWORD THEN
  REWRITE_TAC[DIMINDEX_32] THEN CONV_TAC NUM_REDUCE_CONV THEN
  CONV_TAC INT_REDUCE_CONV THEN ASM_REWRITE_TAC[]);;

let RV32_DECOMPOSE_88_LO_GEN = prove
 (`!r H. r < 8380417 /\ H <= 44
     ==> ival(word_sub (word_sub (word r) (word_mul (word H) (word 190464)))
              (word_and (word_ishr (word_sub (word 4190208)
                 (word_sub (word r) (word_mul (word H) (word 190464)))) 31)
                (word 8380417)):int32) =
         if (&4190208:int) < &r - &H * &190464
         then &r - &H * &190464 - &8380417
         else &r - &H * &190464`,
  REPEAT GEN_TAC THEN
  REWRITE_TAC[GSYM INT_OF_NUM_LT; GSYM INT_OF_NUM_LE] THEN STRIP_TAC THEN
  MP_TAC(SPEC `r:num` INT_POS) THEN MP_TAC(SPEC `H:num` INT_POS) THEN
  REPEAT DISCH_TAC THEN
  REWRITE_TAC[RV32_SIGN_MASK_Q] THEN
  REWRITE_TAC[WORD_IWORD; GSYM IWORD_INT_SUB; GSYM IWORD_INT_MUL] THEN
  SUBGOAL_THEN
   `ival(iword(&4190208 - (&r - &H * &190464)):int32) =
    &4190208 - (&r - &H * &190464)` SUBST1_TAC THENL
   [MATCH_MP_TAC IVAL_IWORD_32 THEN ASM_INT_ARITH_TAC; ALL_TAC] THEN
  COND_CASES_TAC THEN REWRITE_TAC[GSYM IWORD_INT_SUB; INT_SUB_RZERO] THEN
  COND_CASES_TAC THEN
  (MATCH_MP_TAC IVAL_IWORD_32 THEN ASM_INT_ARITH_TAC ORELSE
   ASM_INT_ARITH_TAC));;

let RV32_HI_SEL_44 = prove
 (`!h:int32.
     word_and h (word_sub (word 0) (if val h < 44 then word 1 else word 0)) =
     word(if val h < 44 then val h else 0)`,
  GEN_TAC THEN COND_CASES_TAC THEN REWRITE_TAC[WORD_VAL] THEN
  CONV_TAC WORD_REDUCE_CONV THEN REWRITE_TAC[WORD_AND_ONES_32; WORD_AND_0]);;

let DECOMPOSE_88_FIN_TAC =
  SUBGOAL_THEN `q <= 44` ASSUME_TAC THENL [ASM_ARITH_TAC; ALL_TAC] THEN
  REPEAT(COND_CASES_TAC THEN ASM_REWRITE_TAC[]) THEN
  TRY(MATCH_MP_TAC(TAUT `F ==> p`) THEN ASM_ARITH_TAC) THEN
  CONJ_TAC THENL
   [CONV_TAC NUM_REDUCE_CONV THEN TRY(MATCH_MP_TAC MOD_LT THEN ASM_ARITH_TAC);
    ALL_TAC] THEN
  W(fun (asl,w) ->
    let head t = try fst(dest_const(fst(strip_comb t))) with _ -> "" in
    let t = find_term (fun t -> head t = "word_mul" &&
                         (try rand t = `word 190464:int32` with _ -> false))
              w in
    let t2 = find_term (fun u -> head u = "word_sub" &&
                          (try rand u = t with _ -> false)) w in
    MP_TAC(SPECL [rand(lhand t2); rand(lhand t)] RV32_DECOMPOSE_88_LO_GEN)) THEN
  ANTS_TAC THENL [ASM_ARITH_TAC; DISCH_THEN SUBST1_TAC] THEN
  REWRITE_TAC[GSYM INT_OF_NUM_ADD; GSYM INT_OF_NUM_MUL] THEN
  MP_TAC(SPEC `s:num` INT_POS) THEN MP_TAC(SPEC `q:num` INT_POS) THEN
  COND_CASES_TAC THEN
  RULE_ASSUM_TAC(REWRITE_RULE[GSYM INT_OF_NUM_LT; GSYM INT_OF_NUM_LE;
     GSYM INT_OF_NUM_EQ; GSYM INT_OF_NUM_ADD; GSYM INT_OF_NUM_MUL]) THEN
  ASM_INT_ARITH_TAC;;

let RV32_DECOMPOSE_88_CORRECT = prove
 (`!x:int32. val x < 8380417
     ==> val(rv32_decompose_88_hi x) = FST(mldsa_decompose_88(val x)) /\
         ival(rv32_decompose_88_lo x) = SND(mldsa_decompose_88(val x))`,
  GEN_TAC THEN DISCH_TAC THEN
  REWRITE_TAC[MLDSA_DECOMPOSE_88_EXPAND; rv32_decompose_88_lo; mldsa_cmod] THEN
  CONV_TAC(TOP_DEPTH_CONV let_CONV) THEN
  REWRITE_TAC[rv32_decompose_88_hi; RV32_HI_SEL_44] THEN
  FIRST_ASSUM(fun th ->
    REWRITE_TAC[MATCH_MP RV32_DECOMPOSE_88_ROUND_VAL th]) THEN
  MP_TAC(SPECL [`val(x:int32)`; `190464`] DIVISION) THEN
  REWRITE_TAC[ARITH_EQ] THEN
  SUBGOAL_THEN `x:int32 = word(val x)` (fun th -> ONCE_REWRITE_TAC[th]) THENL
   [REWRITE_TAC[WORD_VAL]; ALL_TAC] THEN
  REWRITE_TAC[VAL_WORD; DIMINDEX_32] THEN
  FIRST_ASSUM(fun th -> REWRITE_TAC[MATCH_MP MOD_LT
    (MATCH_MP (ARITH_RULE `x < 8380417 ==> x < 2 EXP 32`) th)]) THEN
  ABBREV_TAC `r = val(x:int32)` THEN
  ABBREV_TAC `q = r DIV 190464` THEN
  ABBREV_TAC `s = r MOD 190464` THEN
  STRIP_TAC THEN
  ASM_CASES_TAC `s * 2 <= 190464` THEN ASM_REWRITE_TAC[] THENL
   [ASM_CASES_TAC `q = 44`; ASM_CASES_TAC `q + 1 = 44`] THEN
  ASM_REWRITE_TAC[ARITH] THEN DECOMPOSE_88_FIN_TAC);;

(* ------------------------------------------------------------------------- *)
(* Main loop: two coefficients per iteration, with the four stores at the    *)
(* end of the iteration.                                                     *)
(* ------------------------------------------------------------------------- *)

let ALIGNED4_A_OFFSET = prove
 (`!a:int32 n. aligned 4 a ==> aligned 4 (word_add a (word(4 * n)):int32)`,
  REPEAT STRIP_TAC THEN
  ASM_SIMP_TAC[ALIGNED_WORD_ADD_EQ; ALIGNED_WORD; DIMINDEX_32] THEN
  CONJ_TAC THENL
   [CONV_TAC NUM_DIVIDES_CONV;
    MATCH_MP_TAC DIVIDES_RMUL THEN REWRITE_TAC[DIVIDES_REFL]]);;

let COEFFICIENT_ORTHOGONAL_SAME = prove
 (`!a:int32 i j.
      i < 256 /\ j < 256 /\ ~(j = i)
      ==> orthogonal_components
           ((memory :> bytes32 (word_add a (word(4 * j))))
            : (riscvstate,int32)component)
           (memory :> bytes32 (word_add a (word(4 * i))))`,
  REPEAT STRIP_TAC THEN
  SUBGOAL_THEN
   `nonoverlapping (word_add (a:int32) (word(4 * j)),4)
                   (word_add a (word(4 * i)),4)`
  MP_TAC THENL
   [REWRITE_TAC[nonoverlapping] THEN
    MATCH_MP_TAC NONOVERLAPPING_MODULO_OFFSET_BOTH THEN
    REWRITE_TAC[DIMINDEX_32] THEN
    SUBGOAL_THEN `j:num < i \/ i < j` STRIP_ASSUME_TAC THEN ASM_ARITH_TAC;
    DISCH_TAC THEN ORTHOGONAL_COMPONENTS_TAC]);;

let COEFFICIENT_ORTHOGONAL_DIFF = prove
 (`!a b:int32 i j.
      nonoverlapping (a,1024) (b,1024) /\ i < 256 /\ j < 256
      ==> orthogonal_components
           ((memory :> bytes32 (word_add a (word(4 * i))))
            : (riscvstate,int32)component)
           (memory :> bytes32 (word_add b (word(4 * j))))`,
  REPEAT STRIP_TAC THEN
  SUBGOAL_THEN
   `nonoverlapping (word_add (a:int32) (word(4 * i)),4)
                   (word_add b (word(4 * j)),4)`
  MP_TAC THENL
   [NONOVERLAPPING_TAC;
    DISCH_TAC THEN ORTHOGONAL_COMPONENTS_TAC]);;

let READ_THROUGH_ORTH = prove
 (`orthogonal_components c d /\ read c s = z
   ==> read c (write d y s) = z`,
  MESON_TAC[orthogonal_components]);;

(* Read a component through the writes of the stores: take the stored value
   if the component is the one written, otherwise pass the write using an
   orthogonality fact. Once no write is left, finish with fin. *)

let is_read_write tm =
  try fst(dest_const(fst(strip_comb(rand(lhs tm))))) = "write"
  with _ -> false;;

let rec READ_THROUGH_STORES_TAC fin (asl,w as g) =
  if not(is_read_write w) then fin g else
  (FIRST
    [CHANGED_TAC(CONV_TAC(LAND_CONV COMPONENT_READ_OVER_WRITE_CONV)) THEN
     READ_THROUGH_STORES_TAC fin;
     MATCH_MP_TAC READ_THROUGH_ORTH THEN CONJ_TAC THENL
      [FIRST [ASM_REWRITE_TAC[] THEN NO_TAC; ORTHOGONAL_COMPONENTS_TAC];
       READ_THROUGH_STORES_TAC fin]]) g;;

let INDEX_RULES =
  [ARITH_RULE `4 * (2 * i + 0) = 8 * i`; ARITH_RULE `4 * (2 * i + 1) = 8 * i + 4`;
   ARITH_RULE `4 * (2 * i) = 8 * i`; ADD_0];;

let DECOMPOSE_REWRITE_STORES_TAC =
  MAP_EVERY (fun l -> USE_THEN l (fun th -> ONCE_REWRITE_TAC[GSYM th]))
   ["store3"; "store2"; "store1"; "store0"];;

let DECOMPOSE_88_VALUE_TAC =
  DECOMPOSE_REWRITE_STORES_TAC THEN
  READ_THROUGH_STORES_TAC
   (CONV_TAC(TOP_DEPTH_CONV COMPONENT_READ_OVER_WRITE_CONV) THEN
    ASM_REWRITE_TAC[rv32_decompose_88_lo; rv32_decompose_88_hi] THEN
    CONV_TAC(TOP_DEPTH_CONV let_CONV) THEN REFL_TAC);;

let DECOMPOSE_FRAME_TAC arr =
  MAP_EVERY (fun (b,k) ->
    let ii = mk_comb(mk_comb(`(+):num->num->num`, `2 * i`),
                     mk_small_numeral k) in
    (if b = arr then MP_TAC(SPECL [arr; ii; `j:num`] COEFFICIENT_ORTHOGONAL_SAME)
     else MP_TAC(SPECL [arr; b; `j:num`; ii] COEFFICIENT_ORTHOGONAL_DIFF)) THEN
    ANTS_TAC THENL
     [REPEAT CONJ_TAC THEN FIRST [NONOVERLAPPING_TAC; ASM_ARITH_TAC];
      REWRITE_TAC INDEX_RULES THEN DISCH_TAC])
   [`hi:int32`,0; `hi:int32`,1; `lo:int32`,0; `lo:int32`,1] THEN
  DECOMPOSE_REWRITE_STORES_TAC THEN
  READ_THROUGH_STORES_TAC (ASM_SIMP_TAC[] THEN NO_TAC);;

let MLDSA_POLY_DECOMPOSE_88_CORE = prove
 (`!hi lo:int32 x:num->int32 pc.
    aligned 4 hi /\ aligned 4 lo /\
    nonoverlapping (hi,1024) (lo,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (hi,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (lo,1024)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_decompose_88_mc /\
           read PC s = word pc /\
           C_ARGUMENTS [hi; lo] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add lo (word(4 * i)))) s = x i))
      (\s. read PC s = word(pc + 184) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add hi (word(4 * i)))) s =
                rv32_decompose_88_hi(x i)) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add lo (word(4 * i)))) s =
                rv32_decompose_88_lo(x i)))
      (MAYCHANGE [PC; A0; A1; A2; A3; A4; A5; A6;
                  T0; T1; T2; T3; T4; T5; T6] ,,
       MAYCHANGE [events] ,,
       MAYCHANGE [memory :> bytes(hi,1024); memory :> bytes(lo,1024)])`,
  MAP_EVERY X_GEN_TAC [`hi:int32`; `lo:int32`; `x:num->int32`; `pc:num`] THEN
  REWRITE_TAC[LENGTH_MLDSA_POLY_DECOMPOSE_88_MC; C_ARGUMENTS] THEN
  REPEAT STRIP_TAC THEN
  ENSURES_WHILE_UP_TAC `128` `pc + 36` `pc + 180`
   `\i s. read T0 s = word 11275 /\ read T1 s = word 8388608 /\
          read T2 s = word 190464 /\ read T3 s = word 4190208 /\
          read T4 s = word 8380417 /\
          read A2 s = word_add lo (word 1024) /\
          read A0 s = word_add hi (word(8 * i)) /\
          read A1 s = word_add lo (word(8 * i)) /\
          (!j. j < 256 ==>
               read(memory :> bytes32(word_add lo (word(4 * j)))) s =
               if j < 2 * i then rv32_decompose_88_lo(x j) else x j) /\
          (!j. j < 2 * i ==>
               read(memory :> bytes32(word_add hi (word(4 * j)))) s =
               rv32_decompose_88_hi(x j))` THEN
  REPEAT CONJ_TAC THENL
   [CONV_TAC NUM_REDUCE_CONV;
    ENSURES_INIT_TAC "s0" THEN
    RISCV_STEPS_TAC MLDSA_POLY_DECOMPOSE_88_EXEC (1--9) THEN
    ENSURES_FINAL_STATE_TAC THEN
    ASM_REWRITE_TAC[MULT_CLAUSES; WORD_ADD_0; ARITH_RULE `~(j < 0)`] THEN
    CONV_TAC WORD_REDUCE_CONV;
    X_GEN_TAC `i:num` THEN STRIP_TAC THEN ENSURES_INIT_TAC "s0" THEN
    MAP_EVERY (fun (arr,k) ->
      MP_TAC(SPECL [arr; mk_comb(mk_comb(`(+):num->num->num`, `2 * i`),
                                 mk_small_numeral k)] ALIGNED4_A_OFFSET) THEN
      ASM_REWRITE_TAC INDEX_RULES THEN DISCH_TAC)
     [`hi:int32`,0; `hi:int32`,1; `lo:int32`,0; `lo:int32`,1] THEN
    MAP_EVERY (fun k ->
      let ii = mk_comb(mk_comb(`(+):num->num->num`, `2 * i`),
                       mk_small_numeral k) in
      FIRST_ASSUM(fun th ->
        if is_forall(concl th) && vfree_in `x:num->int32` (concl th) &&
           vfree_in `lo:int32` (concl th)
        then MP_TAC(SPEC ii th) else NO_TAC) THEN
      ANTS_TAC THENL
       [ASM_ARITH_TAC;
        REWRITE_TAC(ARITH_RULE `~(2 * i + k < 2 * i)` :: INDEX_RULES) THEN
        DISCH_TAC]) [0; 1] THEN
    RISCV_STEPS_TAC MLDSA_POLY_DECOMPOSE_88_EXEC (1--30) THEN
    MAP_EVERY (fun n ->
      RISCV_STEP_TAC MLDSA_POLY_DECOMPOSE_88_EXEC []
        ("s" ^ string_of_int (30 + n)) None
       (fun th -> LABEL_TAC ("store" ^ string_of_int (n - 1)) th THEN
                  STRIP_TAC)) (1--4) THEN
    SUBGOAL_THEN
     `!j. j < 256 ==>
          read(memory :> bytes32(word_add lo (word(4 * j)))) s34 =
          if j < 2 * (i + 1) then rv32_decompose_88_lo(x j) else x j`
    ASSUME_TAC THENL
     [X_GEN_TAC `j:num` THEN DISCH_TAC THEN
      REWRITE_TAC[ARITH_RULE
       `j < 2 * (i + 1) <=> j < 2 * i \/ j = 2 * i + 0 \/ j = 2 * i + 1`] THEN
      ASM_CASES_TAC `j = 2 * i + 0` THENL
       [ASM_REWRITE_TAC INDEX_RULES THEN DECOMPOSE_88_VALUE_TAC; ALL_TAC] THEN
      ASM_CASES_TAC `j = 2 * i + 1` THENL
       [ASM_REWRITE_TAC INDEX_RULES THEN DECOMPOSE_88_VALUE_TAC; ALL_TAC] THEN
      ASM_REWRITE_TAC[] THEN DECOMPOSE_FRAME_TAC `lo:int32`;
      ALL_TAC] THEN
    SUBGOAL_THEN
     `!j. j < 2 * (i + 1) ==>
          read(memory :> bytes32(word_add hi (word(4 * j)))) s34 =
          rv32_decompose_88_hi(x j)`
    ASSUME_TAC THENL
     [X_GEN_TAC `j:num` THEN DISCH_TAC THEN
      ASM_CASES_TAC `j = 2 * i + 0` THENL
       [ASM_REWRITE_TAC INDEX_RULES THEN DECOMPOSE_88_VALUE_TAC; ALL_TAC] THEN
      ASM_CASES_TAC `j = 2 * i + 1` THENL
       [ASM_REWRITE_TAC INDEX_RULES THEN DECOMPOSE_88_VALUE_TAC; ALL_TAC] THEN
      SUBGOAL_THEN `j < 2 * i /\ j < 256` STRIP_ASSUME_TAC THENL
       [ASM_ARITH_TAC; ALL_TAC] THEN
      DECOMPOSE_FRAME_TAC `hi:int32`;
      ALL_TAC] THEN
    DISCARD_OLDSTATE_TAC "s34" THEN
    RISCV_STEPS_TAC MLDSA_POLY_DECOMPOSE_88_EXEC (35--36) THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN
    CONV_TAC WORD_RULE;
    X_GEN_TAC `i:num` THEN STRIP_TAC THEN ENSURES_INIT_TAC "s0" THEN
    SUBGOAL_THEN
     `~(word_add lo (word (8 * i)):int32 = word_add lo (word 1024))`
    ASSUME_TAC THENL
     [REWRITE_TAC[WORD_RULE
       `word_add a (word x):int32 = word_add a (word y) <=>
        (word x:int32) = word y`] THEN
      REWRITE_TAC[WORD_EQ; DIMINDEX_32; CONG] THEN
      CONV_TAC NUM_REDUCE_CONV THEN
      SUBGOAL_THEN `8 * i < 4294967296`
       (fun th -> REWRITE_TAC[MATCH_MP MOD_LT th]) THEN
      ASM_ARITH_TAC;
      ALL_TAC] THEN
    RISCV_STEPS_TAC MLDSA_POLY_DECOMPOSE_88_EXEC [1] THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[];
    ENSURES_INIT_TAC "s0" THEN
    RISCV_STEPS_TAC MLDSA_POLY_DECOMPOSE_88_EXEC [1] THEN
    RULE_ASSUM_TAC(CONV_RULE NUM_REDUCE_CONV) THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN
    REPEAT CONJ_TAC THEN X_GEN_TAC `j:num` THEN DISCH_TAC THEN ASM_SIMP_TAC[]]);;

(* ------------------------------------------------------------------------- *)
(* Subroutine form.                                                          *)
(* ------------------------------------------------------------------------- *)

let MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_EXACT = prove
 (`!hi lo:int32 x:num->int32 pc returnaddress.
    aligned 4 hi /\ aligned 4 lo /\ aligned 4 returnaddress /\
    nonoverlapping (hi,1024) (lo,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (hi,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (lo,1024)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_decompose_88_mc /\
           read PC s = word pc /\
           read RA s = returnaddress /\
           C_ARGUMENTS [hi; lo] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add lo (word(4 * i)))) s = x i))
      (\s. read PC s = returnaddress /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add hi (word(4 * i)))) s =
                rv32_decompose_88_hi(x i)) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add lo (word(4 * i)))) s =
                rv32_decompose_88_lo(x i)))
      (MAYCHANGE_REGS_PERMITTED_BY_ABI ,,
       MAYCHANGE [memory :> bytes(hi,1024); memory :> bytes(lo,1024)])`,
  REWRITE_TAC[fst MLDSA_POLY_DECOMPOSE_88_EXEC] THEN
  RISCV_ADD_RETURN_NOSTACK_TAC MLDSA_POLY_DECOMPOSE_88_EXEC
    (REWRITE_RULE[fst MLDSA_POLY_DECOMPOSE_88_EXEC]
      MLDSA_POLY_DECOMPOSE_88_CORE));;

(* NOTE: This must be kept in sync with the CBMC specification
 * in mldsa/src/native/rv32im/src/arith_native_rv32im.h *)

let MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_CORRECT = prove
 (`!hi lo:int32 x:num->int32 pc returnaddress.
    aligned 4 hi /\ aligned 4 lo /\ aligned 4 returnaddress /\
    nonoverlapping (hi,1024) (lo,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (hi,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (lo,1024) /\
    (!i. i < 256 ==> val(x i) < 8380417)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_decompose_88_mc /\
           read PC s = word pc /\
           read RA s = returnaddress /\
           C_ARGUMENTS [hi; lo] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add lo (word(4 * i)))) s = x i))
      (\s. read PC s = returnaddress /\
           (!i. i < 256 ==>
                val(read(memory :> bytes32(word_add hi (word(4 * i)))) s) =
                FST(mldsa_decompose_88(val(x i)))) /\
           (!i. i < 256 ==>
                ival(read(memory :> bytes32(word_add lo (word(4 * i)))) s) =
                SND(mldsa_decompose_88(val(x i)))))
      (MAYCHANGE_REGS_PERMITTED_BY_ABI ,,
       MAYCHANGE [memory :> bytes(hi,1024); memory :> bytes(lo,1024)])`,
  REPEAT GEN_TAC THEN STRIP_TAC THEN
  MP_TAC(SPECL [`hi:int32`; `lo:int32`; `x:num->int32`; `pc:num`;
                `returnaddress:int32`]
    MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_EXACT) THEN
  ASM_REWRITE_TAC[] THEN
  MATCH_MP_TAC(REWRITE_RULE[IMP_CONJ] ENSURES_POSTCONDITION_THM) THEN
  REWRITE_TAC[] THEN X_GEN_TAC `s:riscvstate` THEN STRIP_TAC THEN
  ASM_SIMP_TAC[RV32_DECOMPOSE_88_CORRECT]);;

(* ------------------------------------------------------------------------- *)
(* Constant-time and memory-safety proof.                                    *)
(* ------------------------------------------------------------------------- *)

needs "s2n_bignum/riscv/proofs/consttime.ml";;
needs "mldsa_native/riscv32/proofs/consttime_aux.ml";;

let mldsa_poly_decompose_88_rv32im_signature =
  ([("a1","int32_t[static 256]","false");
    ("a0","int32_t[static 256]","false")],
   "void",
   [("a0","256",4)],
   [("a1","256",4); ("a0","256",4)],
   []);;

let _,public_vars = mk_safety_spec
    ~keep_maychanges:false
    mldsa_poly_decompose_88_rv32im_signature
    MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_EXACT
    MLDSA_POLY_DECOMPOSE_88_EXEC;;

(* The generated specification with loads restricted to a0. *)

let MLDSA_POLY_DECOMPOSE_88_SUBROUTINE_SAFE = time prove
 (`exists f_events.
     forall e hi lo pc returnaddress.
       aligned 4 hi /\ aligned 4 lo /\ aligned 4 returnaddress /\
       nonoverlapping (hi,1024) (lo,1024) /\
       nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (hi,1024) /\
       nonoverlapping (word pc,LENGTH mldsa_poly_decompose_88_mc) (lo,1024)
       ==> ensures riscv
            (\s. aligned_bytes_loaded s (word pc) mldsa_poly_decompose_88_mc /\
                 read PC s = word pc /\
                 read RA s = returnaddress /\
                 C_ARGUMENTS [hi; lo] s /\
                 read events s = e)
            (\s. read PC s = returnaddress /\
                 exists e2.
                   read events s = APPEND e2 e /\
                   e2 = f_events hi lo pc returnaddress /\
                   memaccess_inbounds e2 [lo,1024] [hi,1024; lo,1024])
            (\s s'. true)`,
  PROVE_SAFETY_SPEC_TAC ~public_vars:public_vars MLDSA_POLY_DECOMPOSE_88_EXEC);;
