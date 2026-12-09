# Copyright (c) The mlkem-native project authors
# Copyright (c) The mldsa-native project authors
# SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT
{ buildEnv
, cbmc
, fetchFromGitHub
, callPackage
, bitwuzla
, cvc5
, ninja
, z3
}:

buildEnv {
  name = "pqcp-cbmc";
  paths =
    builtins.attrValues {
      cbmc = cbmc.overrideAttrs (old: {
        version = "6.11.0";
        patches = (old.patches or [ ]) ++ [ ./no-forall-skolemization.patch ];
        src = fetchFromGitHub {
          owner = "diffblue";
          repo = "cbmc";
          hash = "sha256-GHpgcGBE/AAhTVxGVzTPMdZ8BkuXa7/OgMumZJ8ENRc";
          tag = "cbmc-6.11.0";
        };
      });
      litani = callPackage ./litani.nix { }; # 1.29.0
      cbmc-viewer = callPackage ./cbmc-viewer.nix { }; # 3.12
      # TODO: take z3 from nixpkgs again once it has z3 5.5.0 or later
      z3 = z3.overrideAttrs (_: {
        version = "5.5.0";
        src = fetchFromGitHub {
          owner = "Z3Prover";
          repo = "z3";
          hash = "sha256-lsnYwFLk2yDBCRCSi2YcfSO9STM3FKK8QYBbZdHi/sE=";
          tag = "z3-5.5.0";
        };
      });
      inherit
        bitwuzla# 0.9.1
        cvc5# 1.4.2
        ninja; # 1.13.2
    };
}
