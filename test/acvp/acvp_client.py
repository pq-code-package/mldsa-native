#!/usr/bin/env python3
# Copyright (c) The mlkem-native project authors
# Copyright (c) The mldsa-native project authors
# SPDX-License-Identifier: Apache-2.0 OR ISC OR MIT

# ACVP client for ML-DSA
# See https://pages.nist.gov/ACVP/draft-celi-acvp-ml-dsa.html and
# https://github.com/usnistgov/ACVP-Server/tree/master/gen-val/json-files
# Invokes `acvp_mldsa{lvl}` under the hood.

import argparse
import hashlib
import os
import json
import sys
import subprocess
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

# Check if we need to use a wrapper for execution (e.g. QEMU)
exec_prefix = os.environ.get("EXEC_WRAPPER", "")
exec_prefix = exec_prefix.split(" ") if exec_prefix != "" else []

# Number of test cases to run concurrently; set from --jobs.
jobs = 1

# Path of the ACVP binary for parameter set {level}; set from --binary.
binary = "./test/build/mldsa{level}/bin/acvp_mldsa{level}"


def download_file(url, dest, token):
    """Fetch url to dest via the authenticated contents API, retrying on failure.

    Using api.github.com with a token raises the rate limit (per-user, not
    per-IP), which avoids throttling when many CI jobs share an egress IP.
    """
    headers = {"Accept": "application/vnd.github.raw"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    for attempt in range(5):
        try:
            req = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(req) as resp:
                dest.write_bytes(resp.read())
            return
        except Exception as e:
            if attempt == 4:
                raise
            wait = 2**attempt
            if isinstance(e, urllib.error.HTTPError):
                wait = min(int(e.headers.get("Retry-After") or wait), 60)
            print(f"Download failed ({e}); retrying in {wait}s", file=sys.stderr)
            time.sleep(wait)


# Commit of each ACVP-Server release tag that we test against. We download
# by commit rather than by tag, because tags have been moved after their
# release: v1.1.0.43 was moved to include hotfix patches. Other refs are
# used as given.
ACVP_TAG_COMMITS = {
    "v1.1.0.41": "b121fee031dc65d32c96f4109a42a10dacbe2076",
    "v1.1.0.42": "15c0f3deeefbfa8cb6cd32a99e1ca3b738c66bf0",
    "v1.1.0.43": "975de31eb83d87039ec88934fdc47d8c312b892d",
    "v1.1.0.44": "c719d09ba78c58c8a2083f0967c23fafb2e088bc",
}


def acvp_ref(version):
    """The ACVP-Server git ref to download `version` from."""
    return ACVP_TAG_COMMITS.get(version, version)


def acvp_version_has_tr1(version):
    """Whether `version` ships the FIPS204-tr1 sigGen vectors (v1.1.0.43+)."""
    try:
        parts = tuple(int(x) for x in version.lstrip("v").split("."))
    except ValueError:
        # Non-numeric ref (branch or commit); assume the vectors are present.
        return True
    return parts >= (1, 1, 0, 43)


def download_acvp_files(version):
    """Download ACVP test files for the specified version if not present."""
    api_base = (
        "https://api.github.com/repos/usnistgov/ACVP-Server/contents/gen-val/json-files"
    )

    # Files we need to download for ML-DSA
    files_to_download = [
        "ML-DSA-keyGen-FIPS204/prompt.json",
        "ML-DSA-keyGen-FIPS204/expectedResults.json",
        "ML-DSA-sigGen-FIPS204/prompt.json",
        "ML-DSA-sigGen-FIPS204/expectedResults.json",
        "ML-DSA-sigVer-FIPS204/prompt.json",
        "ML-DSA-sigVer-FIPS204/expectedResults.json",
    ]

    # The FIPS204-tr1 sigGen vectors add seed/expanded key-format groups.
    if acvp_version_has_tr1(version):
        files_to_download += [
            "ML-DSA-sigGen-FIPS204-tr1/prompt.json",
            "ML-DSA-sigGen-FIPS204-tr1/expectedResults.json",
        ]

    # Create directory structure
    data_dir = Path(f"test/acvp/.acvp-data/{acvp_ref(version)}/files")
    data_dir.mkdir(parents=True, exist_ok=True)

    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN")
    auth = "authenticated" if token else "anonymous"
    for file_path in files_to_download:
        local_file = data_dir / file_path
        local_file.parent.mkdir(parents=True, exist_ok=True)

        if not local_file.exists():
            url = f"{api_base}/{file_path}?ref={acvp_ref(version)}"
            print(f"Downloading {file_path} ({auth})...", file=sys.stderr)
            try:
                download_file(url, local_file, token)
                # Verify the file is valid JSON
                with open(local_file, "r") as f:
                    json.load(f)
            except json.JSONDecodeError as e:
                print(
                    f"Error: Downloaded file {file_path} is not valid JSON: {e}",
                    file=sys.stderr,
                )
                if local_file.exists():
                    local_file.unlink()
                return False
            except Exception as e:
                print(f"Error downloading {file_path}: {e}", file=sys.stderr)
                if local_file.exists():
                    local_file.unlink()
                return False

    return True


def loadAcvpData(prompt, expectedResults):
    with open(prompt, "r") as f:
        promptData = json.load(f)
    expectedResultsData = None
    if expectedResults is not None:
        with open(expectedResults, "r") as f:
            expectedResultsData = json.load(f)

    return (prompt, promptData, expectedResults, expectedResultsData)


def detect_supported_modes():
    """Run acvp_mldsa44 --info to detect which modes are supported."""
    acvp_bin = binary.format(level=44)
    acvp_call = exec_prefix + [acvp_bin, "--info"]
    try:
        result = subprocess.run(acvp_call, encoding="utf-8", capture_output=True)
    except FileNotFoundError:
        err(f"Error: {acvp_call[0]} not found")
        sys.exit(1)
    if result.returncode != 0:
        err(f"Error: {acvp_call} failed (rc={result.returncode})")
        sys.exit(1)
    modes = set()
    for line in result.stdout.splitlines():
        line = line.strip()
        if line in ("keyGen", "sigGen", "sigVer"):
            modes.add(line)
    return modes


def loadDefaultAcvpData(version, supported_modes):
    data_dir = f"test/acvp/.acvp-data/{acvp_ref(version)}/files"
    acvp_jsons_for_version = [
        (
            "keyGen",
            f"{data_dir}/ML-DSA-keyGen-FIPS204/prompt.json",
            f"{data_dir}/ML-DSA-keyGen-FIPS204/expectedResults.json",
        ),
        (
            "sigGen",
            f"{data_dir}/ML-DSA-sigGen-FIPS204/prompt.json",
            f"{data_dir}/ML-DSA-sigGen-FIPS204/expectedResults.json",
        ),
        (
            "sigVer",
            f"{data_dir}/ML-DSA-sigVer-FIPS204/prompt.json",
            f"{data_dir}/ML-DSA-sigVer-FIPS204/expectedResults.json",
        ),
    ]

    # FIPS204-tr1 sigGen vectors (seed/expanded key formats) exist from v1.1.0.43.
    if acvp_version_has_tr1(version):
        acvp_jsons_for_version.append(
            (
                "sigGen",
                f"{data_dir}/ML-DSA-sigGen-FIPS204-tr1/prompt.json",
                f"{data_dir}/ML-DSA-sigGen-FIPS204-tr1/expectedResults.json",
            )
        )

    acvp_data = []
    for mode, prompt, expectedResults in acvp_jsons_for_version:
        if mode not in supported_modes:
            info(f"Skipping {mode} tests (mode not supported in this build)")
            continue
        acvp_data.append(loadAcvpData(prompt, expectedResults))
    return acvp_data


def err(msg, **kwargs):
    print(msg, file=sys.stderr, **kwargs)


def info(msg, **kwargs):
    print(msg, **kwargs)


def get_acvp_binary(tg):
    """Convert JSON dict for ACVP test group to suitable ACVP binary."""
    parameterSetToLevel = {
        "ML-DSA-44": 44,
        "ML-DSA-65": 65,
        "ML-DSA-87": 87,
    }
    level = parameterSetToLevel[tg["parameterSet"]]
    return binary.format(level=level)


def run_keyGen_test(tg, tc):
    results = {"tcId": tc["tcId"]}
    acvp_bin = get_acvp_binary(tg)
    assert tg["testType"] == "AFT"
    acvp_call = exec_prefix + [
        acvp_bin,
        "keyGen",
        f"seed={tc['seed']}",
    ]
    result = subprocess.run(acvp_call, encoding="utf-8", capture_output=True)
    if result.returncode != 0:
        err("FAIL!")
        err(f"{acvp_call} failed with error code {result.returncode}")
        err(result.stderr)
        exit(1)
    # Extract results
    for line in result.stdout.splitlines():
        (k, v) = line.split("=")
        results[k] = v
    return results


# ACVP hashAlg -> (hashlib name, XOF output length in bytes or None).
HASH_ALG_TO_HASHLIB = {
    "SHA2-224": ("sha224", None),
    "SHA2-256": ("sha256", None),
    "SHA2-384": ("sha384", None),
    "SHA2-512": ("sha512", None),
    "SHA2-512/224": ("sha512_224", None),
    "SHA2-512/256": ("sha512_256", None),
    "SHA3-224": ("sha3_224", None),
    "SHA3-256": ("sha3_256", None),
    "SHA3-384": ("sha3_384", None),
    "SHA3-512": ("sha3_512", None),
    "SHAKE-128": ("shake_128", 32),
    "SHAKE-256": ("shake_256", 64),
}


def compute_hash(msg, alg):
    if alg not in HASH_ALG_TO_HASHLIB:
        raise ValueError(f"Unsupported hash algorithm: {alg}")
    name, xof_len = HASH_ALG_TO_HASHLIB[alg]
    h = hashlib.new(name, bytes.fromhex(msg))
    return h.hexdigest() if xof_len is None else h.hexdigest(xof_len)


def _available_hash_algs():
    """Determine hashes supported by the underlying hashlib implementation"""
    available = set()
    for alg, (name, _) in HASH_ALG_TO_HASHLIB.items():
        try:
            hashlib.new(name)
            available.add(alg)
        except (ValueError, TypeError):
            pass
    return available


AVAILABLE_HASH_ALGS = _available_hash_algs()


def hashlib_can_compute(hashAlg):
    # SHAKE-256 pre-hash is computed inside the ACVP binary, not via hashlib.
    if hashAlg in (None, "none", "SHAKE-256"):
        return True
    return hashAlg in AVAILABLE_HASH_ALGS


def unwrap_acvts(data):
    # ACVTS files wrap the payload as [{"acvVersion": ...}, {...}].
    return data[1] if isinstance(data, list) else data


def unsupported_hash(tg, tc):
    # Drop pre-hash cases whose hashAlg this hashlib can't compute (Python 3.7).
    if tg.get("preHash") != "preHash":
        return None
    hashAlg = tc.get("hashAlg")
    if hashlib_can_compute(hashAlg):
        return None
    return f"hash algorithm {hashAlg} unavailable in this Python's hashlib"


def seed_key_format(tg, tc):
    # keyFormat 'seed' cases need keyGen to expand the key into the private key.
    if tg.get("keyFormat") == "seed":
        return "seed key format requires the keyGen API"
    return None


def prehash_interface(tg, tc):
    if tg.get("preHash") == "preHash":
        return "HashML-DSA excluded by --no-prehash"
    return None


def internal_interface(tg, tc):
    # Cases with an external mu also use the external ML-DSA API.
    if tg.get("signatureInterface") == "internal" and not tg["externalMu"]:
        return "internal interface excluded by --no-internal"
    return None


def filter_test_cases(acvp_data, should_drop):
    # Drop cases for which should_drop(tg, tc) returns a reason (None keeps).
    # Reasons come from the prompt but are applied to expected data too.
    reasons = []
    for _, promptData, _, expectedData in acvp_data:
        drop = {}
        for tg in unwrap_acvts(promptData).get("testGroups", []):
            for tc in tg["tests"]:
                reason = should_drop(tg, tc)
                if reason is not None:
                    drop[tg["tgId"], tc["tcId"]] = reason
        for data in (promptData, expectedData):
            if data is None:
                continue
            for tg in unwrap_acvts(data).get("testGroups", []):
                tg["tests"] = [
                    tc for tc in tg["tests"] if (tg["tgId"], tc["tcId"]) not in drop
                ]
        reasons += drop.values()
    return reasons


def run_sigGen_test(tg, tc):
    results = {"tcId": tc["tcId"]}
    acvp_bin = get_acvp_binary(tg)

    assert tg["testType"] == "AFT"

    # keyFormat 'seed' passes a seed for the binary to expand into the private
    # key; 'expanded' (or absent) passes the expanded sk directly.
    if tg.get("keyFormat") == "seed":
        sk_arg = f"seed={tc['seed']}"
    else:
        sk_arg = f"sk={tc['sk']}"

    is_deterministic = tg["deterministic"] is True
    if "preHash" in tg and tg["preHash"] == "preHash":
        assert len(tc["context"]) <= 2 * 255

        # Use specialized SHAKE256 function that computes hash internally
        if tc["hashAlg"] == "SHAKE-256":
            target = (
                "sigGenPreHashShake256Deterministic"
                if is_deterministic
                else "sigGenPreHashShake256"
            )
            acvp_call = exec_prefix + [
                acvp_bin,
                target,
                f"message={tc['message']}",
                f"context={tc['context']}",
                sk_arg,
            ]
        else:
            ph = compute_hash(tc["message"], tc["hashAlg"])
            target = (
                "sigGenPreHashDeterministic" if is_deterministic else "sigGenPreHash"
            )
            acvp_call = exec_prefix + [
                acvp_bin,
                target,
                f"ph={ph}",
                f"context={tc['context']}",
                sk_arg,
                f"hashAlg={tc['hashAlg']}",
            ]
    elif tg["signatureInterface"] == "external":
        assert "hashAlg" not in tc or tc["hashAlg"] == "none"
        assert len(tc["context"]) <= 2 * 255
        assert len(tc["message"]) <= 2 * 8192

        target = "sigGenDeterministic" if is_deterministic else "sigGen"
        acvp_call = exec_prefix + [
            acvp_bin,
            target,
            f"message={tc['message']}",
            sk_arg,
            f"context={tc['context']}",
        ]
    else:  # signatureInterface=internal
        assert "hashAlg" not in tc or tc["hashAlg"] == "none"
        externalMu = 0
        if tg["externalMu"] is True:
            externalMu = 1
            assert len(tc["mu"]) == 2 * 64
            msg = tc["mu"]
        else:
            assert len(tc["message"]) <= 2 * 8192
            msg = tc["message"]

        target = "sigGenInternalDeterministic" if is_deterministic else "sigGenInternal"
        acvp_call = exec_prefix + [
            acvp_bin,
            target,
            f"message={msg}",
            sk_arg,
            f"externalMu={externalMu}",
        ]

    # Append rnd argument for randomized (non-deterministic) variant
    if not is_deterministic:
        acvp_call.append(f"rnd={tc['rnd']}")

    result = subprocess.run(acvp_call, encoding="utf-8", capture_output=True)
    if result.returncode != 0:
        err("FAIL!")
        err(f"{acvp_call} failed with error code {result.returncode}")
        err(result.stderr)
        exit(1)
    # Extract results
    for line in result.stdout.splitlines():
        (k, v) = line.split("=")
        results[k] = v
    return results


def run_sigVer_test(tg, tc):
    results = {"tcId": tc["tcId"]}
    acvp_bin = get_acvp_binary(tg)

    if "preHash" in tg and tg["preHash"] == "preHash":
        assert len(tc["context"]) <= 2 * 255

        # Use specialized SHAKE256 function that computes hash internally
        if tc["hashAlg"] == "SHAKE-256":
            acvp_call = exec_prefix + [
                acvp_bin,
                "sigVerPreHashShake256",
                f"message={tc['message']}",
                f"context={tc['context']}",
                f"signature={tc['signature']}",
                f"pk={tc['pk']}",
            ]
        else:
            ph = compute_hash(tc["message"], tc["hashAlg"])
            acvp_call = exec_prefix + [
                acvp_bin,
                "sigVerPreHash",
                f"ph={ph}",
                f"context={tc['context']}",
                f"signature={tc['signature']}",
                f"pk={tc['pk']}",
                f"hashAlg={tc['hashAlg']}",
            ]
    elif tg["signatureInterface"] == "external":
        assert "hashAlg" not in tc or tc["hashAlg"] == "none"
        assert len(tc["context"]) <= 2 * 255
        assert len(tc["message"]) <= 2 * 8192

        acvp_call = exec_prefix + [
            acvp_bin,
            "sigVer",
            f"message={tc['message']}",
            f"context={tc['context']}",
            f"signature={tc['signature']}",
            f"pk={tc['pk']}",
        ]
    else:  # signatureInterface=internal
        assert "hashAlg" not in tc or tc["hashAlg"] == "none"
        externalMu = 0
        if tg["externalMu"] is True:
            externalMu = 1
            assert len(tc["mu"]) == 2 * 64
            msg = tc["mu"]
        else:
            assert len(tc["message"]) <= 2 * 8192
            msg = tc["message"]

        acvp_call = exec_prefix + [
            acvp_bin,
            "sigVerInternal",
            f"message={msg}",
            f"signature={tc['signature']}",
            f"pk={tc['pk']}",
            f"externalMu={externalMu}",
        ]

    result = subprocess.run(acvp_call, encoding="utf-8", capture_output=True)
    if result.returncode != 0:
        err("FAIL!")
        err(f"{acvp_call} failed with error code {result.returncode}")
        err(result.stderr)
        exit(1)
    # Extract results
    out = dict(line.split("=") for line in result.stdout.splitlines())
    results["testPassed"] = out["valid"] == "1"
    return results


RUN_TEST = {
    "keyGen": run_keyGen_test,
    "sigGen": run_sigGen_test,
    "sigVer": run_sigVer_test,
}


def runTestSingle(promptName, prompt, expectedResultName, expectedResult, output):
    info(f"Running ACVP tests for {promptName}")

    assert expectedResult is not None or output is not None

    # The ACVTS data structure is very slightly different from the sample files
    # in the usnistgov/ACVP-Server Github repository:
    # The prompt consists of a 2-element list, where the first element is
    # solely consisting of {"acvVersion": "1.0"} and the second element is
    # the usual prompt containing the test values.
    # See https://pages.nist.gov/ACVP/draft-celi-acvp-ml-dsa.txt for details.
    # We automatically detect that case here and extract the second element
    isAcvts = False
    if type(prompt) is list:
        isAcvts = True
        assert len(prompt) == 2
        acvVersion = prompt[0]
        assert len(acvVersion) == 1
        prompt = prompt[1]

    assert prompt["algorithm"] == "ML-DSA"
    assert (
        prompt["mode"] == "keyGen"
        or prompt["mode"] == "sigGen"
        or prompt["mode"] == "sigVer"
    )

    # copy top level fields into the results
    results = prompt.copy()

    mode = prompt["mode"]
    results["testGroups"] = []
    work = []
    for tg in prompt["testGroups"]:
        tgResult = {
            "tgId": tg["tgId"],
            "tests": [],
        }
        results["testGroups"].append(tgResult)
        work += [(tgResult, tg, tc) for tc in tg["tests"]]

    # Collect in prompt order, not completion order: the comparison is strict.
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        futures = [pool.submit(RUN_TEST[mode], tg, tc) for _, tg, tc in work]
        try:
            for (tgResult, _, tc), future in zip(work, futures):
                tgResult["tests"].append(future.result())
                info(f"Running {mode} test case {tc['tcId']} ... done")
        except BaseException:
            for future in futures:
                future.cancel()
            raise

    # In case the testvectors are from the ACVTS server, it is expected
    # that the acvVersion is included in the output results.
    # See note on ACVTS data structure above.
    if isAcvts is True:
        results = [acvVersion, results]

    # Compare to expected results
    if expectedResult is not None:
        info(f"Comparing results with {expectedResultName}")
        # json.dumps() is guaranteed to preserve insertion order (since Python 3.7)
        # Enforce strictly the same order as in the expected Result
        if json.dumps(results) != json.dumps(expectedResult):
            err("FAIL!")
            err(f"Mismatching result for {promptName}")
            exit(1)
        info("OK")
    else:
        info(
            "Results could not be validated as no expected resulted were provided to --expected"
        )

    # Write results to file
    if output is not None:
        info(f"Writing results to {output}")
        with open(output, "w") as f:
            json.dump(results, f)


def runTest(data, output):
    # if output is defined we expect only one input
    assert output is None or len(data) == 1

    cases = sum(
        len(tg["tests"]) for _, p, _, _ in data for tg in unwrap_acvts(p)["testGroups"]
    )
    info(f"Running {cases} test case(s) with {jobs} job(s)")
    start = time.time()
    for promptName, prompt, expectedResultName, expectedResult in data:
        runTestSingle(promptName, prompt, expectedResultName, expectedResult, output)
    info(f"ALL GOOD! ({cases} cases in {time.time() - start:.1f}s)")


def test(
    prompt,
    expected,
    output,
    version,
    supported_modes,
    skip_unsupported=False,
    excluded=(),
):
    assert prompt is not None or output is None, (
        "cannot produce output if there is no input"
    )

    assert prompt is None or (output is not None or expected is not None), (
        "if there is a prompt, either output or expectedResult required"
    )

    # if prompt is passed, use it
    if prompt is not None:
        data = [loadAcvpData(prompt, expected)]
    else:
        # load data from downloaded files
        data = loadDefaultAcvpData(version, supported_modes)

    if len(data) == 0:
        info("No test data to run (all modes disabled in this build)")
        return

    # Seed key-format cases require keyGen to expand the key; drop them when the
    # build does not provide it (unconditionally, unlike --skip-unsupported).
    if "keyGen" not in supported_modes:
        seed_reasons = filter_test_cases(data, seed_key_format)
        if seed_reasons:
            summary = ", ".join(sorted(set(seed_reasons)))
            info(f"Skipping {len(seed_reasons)} test case(s): {summary}")

    for should_drop in excluded:
        reasons = filter_test_cases(data, should_drop)
        if reasons:
            info(f"Skipping {len(reasons)} test case(s): {reasons[0]}")

    reasons = filter_test_cases(data, unsupported_hash)
    if reasons:
        summary = ", ".join(sorted(set(reasons)))
        if not skip_unsupported:
            err(f"Error: test data contains unsupported cases: {summary}.")
            err("Re-run with --skip-unsupported to skip the affected test cases.")
            exit(1)
        info(f"Skipping {len(reasons)} test case(s): {summary}")

    runTest(data, output)


parser = argparse.ArgumentParser()
parser.add_argument(
    "-p", "--prompt", help="Path to prompt file in json format", required=False
)
parser.add_argument(
    "-e",
    "--expected",
    help="Path to expectedResults file in json format",
    required=False,
)
parser.add_argument(
    "-o", "--output", help="Path to output file in json format", required=False
)
parser.add_argument(
    "--version",
    "-v",
    default="v1.1.0.44",
    help="ACVP test vector version (default: v1.1.0.44)",
)
parser.add_argument(
    "--no-keygen",
    action="store_true",
    help="Skip keyGen tests",
)
parser.add_argument(
    "--no-sign",
    action="store_true",
    help="Skip sigGen tests",
)
parser.add_argument(
    "--no-verify",
    action="store_true",
    help="Skip sigVer tests",
)
parser.add_argument(
    "--no-prehash",
    action="store_true",
    help="Skip HashML-DSA test cases",
)
parser.add_argument(
    "--no-internal",
    action="store_true",
    help="Skip test cases that sign or verify a message through the internal "
    "interface; those with an external mu still run",
)
parser.add_argument(
    "--auto-detect",
    action="store_true",
    default=True,
    help="Auto-detect supported modes by running acvp_mldsa44 --info (default: True)",
)
parser.add_argument(
    "-j",
    "--jobs",
    type=int,
    default=1,
    help="Number of test cases to run concurrently (default: 1)",
)
parser.add_argument(
    "--skip-unsupported",
    action="store_true",
    help="Skip test cases whose hash algorithm is unavailable in this Python's "
    "hashlib (e.g. SHA2-512/224, SHA2-512/256) instead of failing",
)
parser.add_argument(
    "--binary",
    default=binary,
    help="Path of the ACVP binary, with {level} for the parameter set "
    "(default: %(default)s)",
)
args = parser.parse_args()
jobs = args.jobs
binary = args.binary

# Determine supported modes
if args.auto_detect and args.prompt is None:
    supported_modes = detect_supported_modes()
    info(f"Auto-detected supported modes: {sorted(supported_modes)}")
else:
    supported_modes = {"keyGen", "sigGen", "sigVer"}

# Apply explicit --no-* flags
if args.no_keygen:
    supported_modes.discard("keyGen")
if args.no_sign:
    supported_modes.discard("sigGen")
if args.no_verify:
    supported_modes.discard("sigVer")

excluded = []
if args.no_prehash:
    excluded.append(prehash_interface)
if args.no_internal:
    excluded.append(internal_interface)

if args.prompt is None:
    print(f"Using ACVP test vectors version {args.version}", file=sys.stderr)

    # Download files if needed
    if not download_acvp_files(args.version):
        print("Failed to download ACVP test files", file=sys.stderr)
        sys.exit(1)

test(
    args.prompt,
    args.expected,
    args.output,
    args.version,
    supported_modes,
    args.skip_unsupported,
    excluded,
)
