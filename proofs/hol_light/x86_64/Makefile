#############################################################################
# Copyright (c) The mldsa-native project authors
# Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
# SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT-0
#############################################################################

#
# This Makefile is derived from the Makefile x86/Makefile in s2n-bignum.
# - Remove all s2n-bignum proofs and tutorial, add mldsa-native proofs
# - Minor path modifications to support base theories from s2n-bignum
#   to reside in a separate read-only directory
#

.DEFAULT_GOAL := run_proofs

OSTYPE_RESULT=$(shell uname -s)
ARCHTYPE_RESULT=$(shell uname -m)

SRC ?= $(S2N_BIGNUM_DIR)
SRC_X86 ?= $(SRC)/x86

# If actually on an x86_64 machine, just use the assembler (as). Otherwise
# use a cross-assembling version so that the code can still be assembled
# and the proofs checked against the object files (though you won't be able
# to run code without additional emulation infrastructure).
ifeq ($(filter $(ARCHTYPE_RESULT),x86_64),)
CROSS_PREFIX=x86_64-unknown-linux-gnu-
ifeq ($(shell command -v $(ASSEMBLE) >/dev/null 2>&1 && echo yes || echo no),no)
$(error Cross-toolchain not found. Please run in the 'hol_light-cross-x86_64' nix shell via: nix develop .#hol_light-cross-x86_64)
endif
endif
ASSEMBLE=$(CROSS_PREFIX)as $(ARCHFLAGS)
OBJDUMP=$(CROSS_PREFIX)objdump -d

# Add explicit language input parameter to cpp, otherwise the use of #n for
# numeric literals in x86 code is a problem when used inside #define macros
# since normally that means stringization.
#
# Some clang-based preprocessors seem to behave differently, and get confused
# by single-quote characters in comments, so we eliminate // comments first.

ifeq ($(OSTYPE_RESULT),Darwin)
PREPROCESS=sed -e 's/\/\/.*//' | $(CC) -E -xassembler-with-cpp -
else
PREPROCESS=$(CC) -E -xassembler-with-cpp -
endif

# Generally GNU-type assemblers are happy with multiple instructions on
# a line, but we split them up anyway just in case.

SPLIT=tr ';' '\n'

OBJ = mldsa/mldsa_ntt_avx2_asm.o \
      mldsa/mldsa_intt_avx2_asm.o \
      mldsa/mldsa_rej_uniform_avx2_asm.o \
      mldsa/mldsa_nttunpack_avx2_asm.o \
      mldsa/mldsa_poly_caddq_avx2_asm.o \
      mldsa/mldsa_poly_chknorm_avx2_asm.o \
      mldsa/mldsa_poly_decompose_32_avx2_asm.o \
      mldsa/mldsa_poly_decompose_88_avx2_asm.o \
      mldsa/mldsa_polyz_unpack_17_avx2_asm.o \
      mldsa/mldsa_polyz_unpack_19_avx2_asm.o \
      mldsa/mldsa_poly_use_hint_32_avx2_asm.o \
      mldsa/mldsa_poly_use_hint_88_avx2_asm.o \
      mldsa/mldsa_pointwise_avx2_asm.o \
      mldsa/mldsa_pointwise_acc_l4_avx2_asm.o \
      mldsa/mldsa_pointwise_acc_l5_avx2_asm.o \
      mldsa/mldsa_pointwise_acc_l7_avx2_asm.o \
      mldsa/mldsa_small_ntt_avx2_asm.o \
      mldsa/mldsa_small_intt_avx2_asm.o \
      mldsa/mldsa_small_narrow_avx2_asm.o \
      mldsa/mldsa_small_widen_avx2_asm.o \
      mldsa/mldsa_small_basemul_avx2_asm.o \
      mldsa/keccak_f1600_x4_avx2_asm.o \
      mldsa/keccak_f1600_x1_avx512_asm.o \
      mldsa/keccak_f1600_x4_avx512_asm.o \
      mldsa/mldsa_rej_uniform_eta4_avx2_asm.o \
      mldsa/mldsa_rej_uniform_eta2_avx2_asm.o

# Build object files from assembly sources
$(OBJ): %.o : %.S
	@echo "Preparing $@ ..."
	@echo "AS: `$(ASSEMBLE) --version`"
	@echo "OBJDUMP: `$(OBJDUMP) --version`"
	$(Q)[ -d $(@D) ] || mkdir -p $(@D)
	cat $< | $(PREPROCESS) | $(SPLIT) | $(ASSEMBLE) -o $@ -
	# MacOS may generate relocations in non-text sections that break
	# the object file parser in HOL-Light. Keep the function's symbol,
	# which check-binary looks for; strips without --keep-symbol drop it.
	strip $(patsubst %,--keep-symbol=%,$(shell sed -n 's/^\.global //p' $<)) $@ 2>/dev/null || strip $@

clean:; rm -f */*.o */*/*.o */*.correct */*.native

# Proof-related parts
#
# The proof files are all independent, though each one loads the
# same common infrastructure "base.ml". So you can potentially
# run the proofs in parallel for more speed, e.g.
#
#    nohup make -j 16 proofs &
#
# If you build hol-light yourself (see https://github.com/jrh13/hol-light)
# in your home directory, and do "make" inside the subdirectory hol-light,
# then the following HOLDIR setting should be right:

HOLDIR?=$(HOLLIGHTDIR)
HOLLIGHT:=$(HOLDIR)/hol.sh

# The proofs run on stock HOL Light. A build with HOLTrace installed (see
# ../hol_trace) changes the library and is for `hol-trace` only.
ifneq ($(wildcard $(HOLDIR)/INSTALLED-HOLTrace),)
$(error HOLDIR=$(HOLDIR) has HOLTrace installed; use stock HOL Light)
endif

BASE?=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

PROOF_BINS = $(OBJ:.o=.native)
PROOF_LOGS = $(OBJ:.o=.correct)

# Build precompiled binary for dumping bytecodes
proofs/dump_bytecode.native: proofs/dump_bytecode.ml $(OBJ)
	./proofs/build-proof.sh $(BASE)/$< "$(HOLLIGHT)" "$@"

# Build precompiled native binaries of HOL Light proofs

.SECONDEXPANSION:
%.native: proofs/$$(*F).ml %.o ; ./proofs/build-proof.sh $(BASE)/$< "$(HOLLIGHT)" "$@"

# Run them and print the standard output+error at *.correct
# The pipe hides the proof's exit status, so also require the completion
# marker that build-proof.sh prints after check_axioms.
%.correct: %.native
	cd .. ; ./x86_64/$< 2>&1 | tee ./x86_64/$@
	@if (grep -i "error:\|exception:" "$@" >/dev/null); then  \
		echo "$< had errors!";			          \
		exit 1;					          \
	elif ! (grep -q "Running time:" "$@"); then		  \
		echo "$< did not run to completion!";		  \
		exit 1;					          \
	else							  \
		echo "$< OK";					  \
	fi

build_proofs: $(PROOF_BINS);
run_proofs: build_proofs $(PROOF_LOGS);

proofs: run_proofs ; $(SRC)/tools/count-proofs.sh .

dump_bytecode: proofs/dump_bytecode.native
	cd .. ; ./x86_64/$<

.PHONY: proofs build_proofs run_proofs clean dump_bytecode
