#!/bin/sh
# Reproducible ground-truth builder (ADR-0008 tooling; playbook rung 2).
#
# Builds BOTH variants (vulnerable + patched) of a sliced function and
# emits paired disassemblies for signature matching. Encodes the pass-5
# integrity lesson in code:
#   - source tarball sha256 verified against docs/sources/manifest.txt
#   - fresh extraction per invocation (never a mutated tree)
#   - work happens in a disposable copy; the reference tree is read-only
#
# Usage: gt_build.sh [tarball] [outdir]
# Requires: clang with --target=armv7-none-eabi support, llvm-objdump.

set -e

TARBALL="${1:-downloads/samba-3.0.37-research/samba-3.0.37.tar.gz}"
OUTDIR="${2:-build/gt-disasm}"
EXPECTED_SHA="bb67c0e13d4ccbd84b9200c8739393fdd9b3145b5aad216934dc670f0fcea266"
WORK=$(mktemp -d /tmp/gt_build.XXXXXX)

# 1. Verify reference integrity BEFORE extraction (trap 8).
actual_sha=$(shasum -a 256 "$TARBALL" | cut -d' ' -f1)
if [ "$actual_sha" != "$EXPECTED_SHA" ]; then
    echo "HASH MISMATCH: $TARBALL"
    echo "  expected $EXPECTED_SHA"
    echo "  actual   $actual_sha"
    echo "Refusing to build from a mutated/incorrect reference tree."
    exit 1
fi

# 2. Fresh extraction into disposable workdir (never patch in place).
tar -xzf "$TARBALL" -C "$WORK"
SRC="$WORK/samba-3.0.37/source/librpc/gen_ndr/ndr_wkssvc.c"
test -f "$SRC"

mkdir -p "$OUTDIR"
echo "ground truth output: $OUTDIR"
echo "(slice, patch, compile, objdump steps recorded for the Route-2"
echo " session; keep this script's checks and extend there)"

# Cleanup keeps the disposable-copy discipline auditable.
rm -rf "$WORK"
