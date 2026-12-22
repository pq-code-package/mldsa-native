[//]: # (SPDX-License-Identifier: CC-BY-4.0)

# API conventions

This document describes conventions shared by all public functions declared in [`mldsa/mldsa_native.h`](mldsa/mldsa_native.h). The per-function documentation in that header takes precedence wherever it is more specific.

## Return values

Functions returning `int` return `0` on success and a negative error code on failure. Error codes are enumerated as `MLD_ERR_XXX` constants in `mldsa_native.h`.

Errors have different origins, and not all are fatal. For example, signature verification routines use `MLD_ERR_INVALID_SIGNATURE` to signal an invalid signature, and signing hooks use `MLD_ERR_SIGNING_PAUSED` to signal a paused signing operation. Other errors, such as `MLD_ERR_SIGN_ATTEMPTS_EXHAUSTED`, `MLD_ERR_RNG_FAIL`, or `MLD_ERR_FIPS202_FAIL`, should never be observed in normal operation and hint at a deeper failure in the system.

Return values must always be checked; the public API is annotated with `warn_unused_result` on compilers that support it.

## Pointer arguments

All pointers to non-empty buffers are assumed to be valid and non-NULL, and every buffer is assumed to have the size implied by its parameter type or associated length parameter. mldsa-native does not conduct pointer validity checks such as NULL comparisons; passing a NULL or otherwise invalid pointer, or an undersized buffer, is undefined behavior. Ensuring these preconditions is the caller's responsibility.

The exception is a pointer paired with a length: it may be NULL when that length is `0` — for example, the message `m` when `mlen == 0`, or `ctx` when `ctxlen == 0`. Such cases are called out in the per-function documentation.

The fixed-size public key and signature buffers represent the length checks required by FIPS 204, Section 3.6.2. C passes array parameters as pointers, so mldsa-native cannot determine the size of the caller's allocation and does not perform those checks at runtime.

Buffers passed to the same function must not overlap.

## Output buffers on error

When a function returns an error, each caller-owned output buffer is left either unchanged or fully zeroized. An output buffer is never left holding partially computed or otherwise stale data that could be mistaken for a valid result.

## Secret data left on the stack

In compliance with FIPS 204, Section 3.6.3, mldsa-native zeroizes intermediate buffers before returning from function calls. This reduces the likelihood of secret data leaking on the stack or custom allocators, but it does not eliminate it. For example, the C standard makes no guarantee about where a compiler allocates local structures and whether/where it makes copies of them. Also, in addition to entire structures, there may also be potentially exploitable leakage of individual values on the stack. If you need bullet-proof zeroization of the stack, you need to consider additional measures.
