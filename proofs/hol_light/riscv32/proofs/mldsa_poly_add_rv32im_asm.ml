(*
 * Copyright (c) The mldsa-native project authors
 * SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
 *)

(* ========================================================================= *)
(* Polynomial addition without reduction.                                    *)
(* ========================================================================= *)

(* This file proves that the RV32 routine replaces each coefficient of r by
   its sum with the corresponding coefficient of b.
   `MLDSA_POLY_ADD_SUBROUTINE_CORRECT` states this for a call of the routine
   when no sum overflows int32, and `MLDSA_POLY_ADD_SUBROUTINE_SAFE` proves
   that the call accesses only r and b and that its trace does not depend on
   the coefficients. *)

needs "s2n_bignum/riscv/proofs/base.ml";;

(**** print_literal_from_elf
 "riscv32/mldsa/mldsa_poly_add_rv32im_asm.o";;
 ****)

let mldsa_poly_add_mc = define_assert_from_elf
  "mldsa_poly_add_mc"
  "riscv32/mldsa/mldsa_poly_add_rv32im_asm.o"
(*** BYTECODE START ***)
[
  0x40050613;       (* riscv_ADDI A2 A0 (word 1024) *)
  0x00052283;       (* riscv_LW T0 A0 (word 0) *)
  0x0005a683;       (* riscv_LW A3 A1 (word 0) *)
  0x00452303;       (* riscv_LW T1 A0 (word 4) *)
  0x0045a703;       (* riscv_LW A4 A1 (word 4) *)
  0x00852383;       (* riscv_LW T2 A0 (word 8) *)
  0x0085a783;       (* riscv_LW A5 A1 (word 8) *)
  0x00c52e03;       (* riscv_LW T3 A0 (word 12) *)
  0x00c5a803;       (* riscv_LW A6 A1 (word 12) *)
  0x00d282b3;       (* riscv_ADD T0 T0 A3 *)
  0x00e30333;       (* riscv_ADD T1 T1 A4 *)
  0x00f383b3;       (* riscv_ADD T2 T2 A5 *)
  0x010e0e33;       (* riscv_ADD T3 T3 A6 *)
  0x00552023;       (* riscv_SW T0 A0 (word 0) *)
  0x00652223;       (* riscv_SW T1 A0 (word 4) *)
  0x00752423;       (* riscv_SW T2 A0 (word 8) *)
  0x01c52623;       (* riscv_SW T3 A0 (word 12) *)
  0x01050513;       (* riscv_ADDI A0 A0 (word 16) *)
  0x01058593;       (* riscv_ADDI A1 A1 (word 16) *)
  0xfac51ce3;       (* riscv_BNE A0 A2 (word 4294967224) *)
  0x00008067       (* riscv_JALR ZERO RA (word 0) *)
];;
(*** BYTECODE END ***)

let MLDSA_POLY_ADD_EXEC = RISCV_MK_EXEC_RULE mldsa_poly_add_mc;;

let LENGTH_MLDSA_POLY_ADD_MC =
  REWRITE_CONV[mldsa_poly_add_mc] `LENGTH mldsa_poly_add_mc`
  |> CONV_RULE (RAND_CONV LENGTH_CONV);;

(* ------------------------------------------------------------------------- *)
(* Main loop: four coefficients per iteration, with the four stores at the   *)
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
  [ARITH_RULE `4 * (4 * i + 0) = 16 * i`;
   ARITH_RULE `4 * (4 * i + 1) = 16 * i + 4`;
   ARITH_RULE `4 * (4 * i + 2) = 16 * i + 8`;
   ARITH_RULE `4 * (4 * i + 3) = 16 * i + 12`;
   ARITH_RULE `4 * (4 * i) = 16 * i`; ADD_0];;

let POLY_ADD_REWRITE_STORES_TAC =
  MAP_EVERY (fun l -> USE_THEN l (fun th -> ONCE_REWRITE_TAC[GSYM th]))
   ["store3"; "store2"; "store1"; "store0"];;

let POLY_ADD_VALUE_TAC =
  POLY_ADD_REWRITE_STORES_TAC THEN
  READ_THROUGH_STORES_TAC
   (CONV_TAC(TOP_DEPTH_CONV COMPONENT_READ_OVER_WRITE_CONV) THEN
    ASM_REWRITE_TAC[] THEN NO_TAC);;

let POLY_ADD_FRAME_TAC arr =
  MAP_EVERY (fun k ->
    let ii = mk_comb(mk_comb(`(+):num->num->num`, `4 * i`),
                     mk_small_numeral k) in
    (if arr = `r:int32`
     then MP_TAC(SPECL [arr; ii; `j:num`] COEFFICIENT_ORTHOGONAL_SAME)
     else MP_TAC(SPECL [arr; `r:int32`; `j:num`; ii]
                   COEFFICIENT_ORTHOGONAL_DIFF)) THEN
    ANTS_TAC THENL
     [REPEAT CONJ_TAC THEN FIRST [NONOVERLAPPING_TAC; ASM_ARITH_TAC];
      REWRITE_TAC INDEX_RULES THEN DISCH_TAC]) [0; 1; 2; 3] THEN
  POLY_ADD_REWRITE_STORES_TAC THEN
  READ_THROUGH_STORES_TAC (ASM_SIMP_TAC[] THEN NO_TAC);;

let MLDSA_POLY_ADD_CORE = prove
 (`!r b:int32 x y:num->int32 pc.
    aligned 4 r /\ aligned 4 b /\
    nonoverlapping (r,1024) (b,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_add_mc) (r,1024)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_add_mc /\
           read PC s = word pc /\
           C_ARGUMENTS [r; b] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add r (word(4 * i)))) s = x i) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add b (word(4 * i)))) s = y i))
      (\s. read PC s = word(pc + 80) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add r (word(4 * i)))) s =
                word_add (x i) (y i)))
      (MAYCHANGE [PC; A0; A1; A2; A3; A4; A5; A6; T0; T1; T2; T3] ,,
       MAYCHANGE [events] ,,
       MAYCHANGE [memory :> bytes(r,1024)])`,
  MAP_EVERY X_GEN_TAC
   [`r:int32`; `b:int32`; `x:num->int32`; `y:num->int32`; `pc:num`] THEN
  REWRITE_TAC[LENGTH_MLDSA_POLY_ADD_MC; C_ARGUMENTS] THEN
  REPEAT STRIP_TAC THEN
  ENSURES_WHILE_UP_TAC `64` `pc + 4` `pc + 76`
   `\i s. read A2 s = word_add r (word 1024) /\
          read A0 s = word_add r (word(16 * i)) /\
          read A1 s = word_add b (word(16 * i)) /\
          (!j. j < 256 ==>
               read(memory :> bytes32(word_add r (word(4 * j)))) s =
               if j < 4 * i then word_add (x j) (y j) else x j) /\
          (!j. j < 256 ==>
               read(memory :> bytes32(word_add b (word(4 * j)))) s = y j)` THEN
  REPEAT CONJ_TAC THENL
   [CONV_TAC NUM_REDUCE_CONV;
    ENSURES_INIT_TAC "s0" THEN
    RISCV_STEPS_TAC MLDSA_POLY_ADD_EXEC [1] THEN
    ENSURES_FINAL_STATE_TAC THEN
    ASM_REWRITE_TAC[MULT_CLAUSES; WORD_ADD_0; ARITH_RULE `~(j < 0)`];
    X_GEN_TAC `i:num` THEN STRIP_TAC THEN ENSURES_INIT_TAC "s0" THEN
    MAP_EVERY (fun (arr,k) ->
      MP_TAC(SPECL [arr; mk_comb(mk_comb(`(+):num->num->num`, `4 * i`),
                                 mk_small_numeral k)] ALIGNED4_A_OFFSET) THEN
      ASM_REWRITE_TAC INDEX_RULES THEN DISCH_TAC)
     [`r:int32`,0; `r:int32`,1; `r:int32`,2; `r:int32`,3;
      `b:int32`,0; `b:int32`,1; `b:int32`,2; `b:int32`,3] THEN
    MAP_EVERY (fun (arr,k) ->
      let ii = mk_comb(mk_comb(`(+):num->num->num`, `4 * i`),
                       mk_small_numeral k) in
      FIRST_ASSUM(fun th ->
        if is_forall(concl th) && vfree_in arr (concl th) &&
           not(vfree_in (if arr = `r:int32` then `b:int32` else `r:int32`)
                 (concl th))
        then MP_TAC(SPEC ii th) else NO_TAC) THEN
      ANTS_TAC THENL
       [ASM_ARITH_TAC;
        REWRITE_TAC(ARITH_RULE `~(4 * i + k < 4 * i)` :: INDEX_RULES) THEN
        DISCH_TAC])
     [`r:int32`,0; `r:int32`,1; `r:int32`,2; `r:int32`,3;
      `b:int32`,0; `b:int32`,1; `b:int32`,2; `b:int32`,3] THEN
    RISCV_STEPS_TAC MLDSA_POLY_ADD_EXEC (1--12) THEN
    MAP_EVERY (fun n ->
      RISCV_STEP_TAC MLDSA_POLY_ADD_EXEC []
        ("s" ^ string_of_int (12 + n)) None
       (fun th -> LABEL_TAC ("store" ^ string_of_int (n - 1)) th THEN
                  STRIP_TAC)) (1--4) THEN
    SUBGOAL_THEN
     `!j. j < 256 ==>
          read(memory :> bytes32(word_add r (word(4 * j)))) s16 =
          if j < 4 * (i + 1) then word_add (x j) (y j) else x j`
    ASSUME_TAC THENL
     [X_GEN_TAC `j:num` THEN DISCH_TAC THEN
      REWRITE_TAC[ARITH_RULE
       `j < 4 * (i + 1) <=>
        j < 4 * i \/ j = 4 * i + 0 \/ j = 4 * i + 1 \/ j = 4 * i + 2 \/
        j = 4 * i + 3`] THEN
      MAP_EVERY (fun k ->
        ASM_CASES_TAC
         (mk_eq(`j:num`, mk_comb(mk_comb(`(+):num->num->num`, `4 * i`),
                                 mk_small_numeral k))) THENL
         [ASM_REWRITE_TAC INDEX_RULES THEN POLY_ADD_VALUE_TAC; ALL_TAC])
       [0; 1; 2; 3] THEN
      ASM_REWRITE_TAC[] THEN POLY_ADD_FRAME_TAC `r:int32`;
      ALL_TAC] THEN
    SUBGOAL_THEN
     `!j. j < 256 ==>
          read(memory :> bytes32(word_add b (word(4 * j)))) s16 = y j`
    ASSUME_TAC THENL
     [X_GEN_TAC `j:num` THEN DISCH_TAC THEN POLY_ADD_FRAME_TAC `b:int32`;
      ALL_TAC] THEN
    DISCARD_OLDSTATE_TAC "s16" THEN
    RISCV_STEPS_TAC MLDSA_POLY_ADD_EXEC (17--18) THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN
    CONV_TAC WORD_RULE;
    X_GEN_TAC `i:num` THEN STRIP_TAC THEN ENSURES_INIT_TAC "s0" THEN
    SUBGOAL_THEN
     `~(word_add r (word (16 * i)):int32 = word_add r (word 1024))`
    ASSUME_TAC THENL
     [REWRITE_TAC[WORD_RULE
       `word_add a (word x):int32 = word_add a (word y) <=>
        (word x:int32) = word y`] THEN
      REWRITE_TAC[WORD_EQ; DIMINDEX_32; CONG] THEN
      CONV_TAC NUM_REDUCE_CONV THEN
      SUBGOAL_THEN `16 * i < 4294967296`
       (fun th -> REWRITE_TAC[MATCH_MP MOD_LT th]) THEN
      ASM_ARITH_TAC;
      ALL_TAC] THEN
    RISCV_STEPS_TAC MLDSA_POLY_ADD_EXEC [1] THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[];
    ENSURES_INIT_TAC "s0" THEN
    RISCV_STEPS_TAC MLDSA_POLY_ADD_EXEC [1] THEN
    RULE_ASSUM_TAC(CONV_RULE NUM_REDUCE_CONV) THEN
    ENSURES_FINAL_STATE_TAC THEN ASM_REWRITE_TAC[] THEN
    X_GEN_TAC `j:num` THEN DISCH_TAC THEN ASM_SIMP_TAC[]]);;

(* ------------------------------------------------------------------------- *)
(* Subroutine form.                                                          *)
(* ------------------------------------------------------------------------- *)

let MLDSA_POLY_ADD_SUBROUTINE_EXACT = prove
 (`!r b:int32 x y:num->int32 pc returnaddress.
    aligned 4 r /\ aligned 4 b /\ aligned 4 returnaddress /\
    nonoverlapping (r,1024) (b,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_add_mc) (r,1024)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_add_mc /\
           read PC s = word pc /\
           read RA s = returnaddress /\
           C_ARGUMENTS [r; b] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add r (word(4 * i)))) s = x i) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add b (word(4 * i)))) s = y i))
      (\s. read PC s = returnaddress /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add r (word(4 * i)))) s =
                word_add (x i) (y i)))
      (MAYCHANGE_REGS_PERMITTED_BY_ABI ,,
       MAYCHANGE [memory :> bytes(r,1024)])`,
  REWRITE_TAC[fst MLDSA_POLY_ADD_EXEC] THEN
  RISCV_ADD_RETURN_NOSTACK_TAC MLDSA_POLY_ADD_EXEC
    (REWRITE_RULE[fst MLDSA_POLY_ADD_EXEC] MLDSA_POLY_ADD_CORE));;

let IVAL_WORD_ADD_NO_OVERFLOW = prove
 (`!x y:int32.
     --(&2147483648) <= ival x + ival y /\ ival x + ival y < &2147483648
     ==> ival(word_add x y) = ival x + ival y`,
  REPEAT STRIP_TAC THEN
  SUBGOAL_THEN `word_add x y:int32 = iword(ival x + ival y)` SUBST1_TAC THENL
   [REWRITE_TAC[IWORD_INT_ADD; IWORD_IVAL]; ALL_TAC] THEN
  MATCH_MP_TAC IVAL_IWORD THEN
  REWRITE_TAC[DIMINDEX_32] THEN CONV_TAC NUM_REDUCE_CONV THEN
  CONV_TAC INT_REDUCE_CONV THEN ASM_REWRITE_TAC[]);;

(* NOTE: This must be kept in sync with the CBMC specification
 * in mldsa/src/native/rv32im/src/arith_native_rv32im.h *)

let MLDSA_POLY_ADD_SUBROUTINE_CORRECT = prove
 (`!r b:int32 x y:num->int32 pc returnaddress.
    aligned 4 r /\ aligned 4 b /\ aligned 4 returnaddress /\
    nonoverlapping (r,1024) (b,1024) /\
    nonoverlapping (word pc,LENGTH mldsa_poly_add_mc) (r,1024) /\
    (!i. i < 256 ==> --(&2147483648) <= ival(x i) + ival(y i) /\
                     ival(x i) + ival(y i) < &2147483648)
    ==> ensures riscv
      (\s. aligned_bytes_loaded s (word pc) mldsa_poly_add_mc /\
           read PC s = word pc /\
           read RA s = returnaddress /\
           C_ARGUMENTS [r; b] s /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add r (word(4 * i)))) s = x i) /\
           (!i. i < 256 ==>
                read(memory :> bytes32(word_add b (word(4 * i)))) s = y i))
      (\s. read PC s = returnaddress /\
           (!i. i < 256 ==>
                ival(read(memory :> bytes32(word_add r (word(4 * i)))) s) =
                ival(x i) + ival(y i)))
      (MAYCHANGE_REGS_PERMITTED_BY_ABI ,,
       MAYCHANGE [memory :> bytes(r,1024)])`,
  REPEAT GEN_TAC THEN STRIP_TAC THEN
  MP_TAC(SPECL [`r:int32`; `b:int32`; `x:num->int32`; `y:num->int32`;
                `pc:num`; `returnaddress:int32`]
    MLDSA_POLY_ADD_SUBROUTINE_EXACT) THEN
  ASM_REWRITE_TAC[] THEN
  MATCH_MP_TAC(REWRITE_RULE[IMP_CONJ] ENSURES_POSTCONDITION_THM) THEN
  REWRITE_TAC[] THEN X_GEN_TAC `s:riscvstate` THEN STRIP_TAC THEN
  ASM_SIMP_TAC[IVAL_WORD_ADD_NO_OVERFLOW]);;

(* ------------------------------------------------------------------------- *)
(* Constant-time and memory-safety proof.                                    *)
(* ------------------------------------------------------------------------- *)

needs "s2n_bignum/riscv/proofs/consttime.ml";;
needs "mldsa_native/riscv32/proofs/consttime_aux.ml";;

let mldsa_poly_add_rv32im_signature =
  ([("r","int32_t[static 256]","false");
    ("b","int32_t[static 256]","true")],
   "void",
   [("r","256",4); ("b","256",4)],
   [("r","256",4)],
   []);;

let full_spec,public_vars = mk_safety_spec
    ~keep_maychanges:false
    mldsa_poly_add_rv32im_signature
    MLDSA_POLY_ADD_SUBROUTINE_EXACT
    MLDSA_POLY_ADD_EXEC;;

let MLDSA_POLY_ADD_SUBROUTINE_SAFE = time prove
 (`exists f_events.
     forall e r b pc returnaddress.
       aligned 4 r /\ aligned 4 b /\ aligned 4 returnaddress /\
       nonoverlapping (r,1024) (b,1024) /\
       nonoverlapping (word pc,LENGTH mldsa_poly_add_mc) (r,1024)
       ==> ensures riscv
            (\s. aligned_bytes_loaded s (word pc) mldsa_poly_add_mc /\
                 read PC s = word pc /\
                 read RA s = returnaddress /\
                 C_ARGUMENTS [r; b] s /\
                 read events s = e)
            (\s. read PC s = returnaddress /\
                 exists e2.
                   read events s = APPEND e2 e /\
                   e2 = f_events b r pc returnaddress /\
                   memaccess_inbounds e2 [r,1024; b,1024] [r,1024])
            (\s s'. true)`,
  ASSERT_CONCL_TAC full_spec THEN
  PROVE_SAFETY_SPEC_TAC ~public_vars:public_vars MLDSA_POLY_ADD_EXEC);;
