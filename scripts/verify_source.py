#!/usr/bin/env python3
"""Verify local third-party artifacts against docs/sources/manifest.txt.

Usage: scripts/verify_source.py [manifest]
Exits nonzero on any missing or hash-mismatched artifact. Run BEFORE any
reference-source read (playbook v2 rung 2, trap 8).
"""
import hashlib
import os
import sys

manifest = sys.argv[1] if len(sys.argv) > 1 else "docs/sources/manifest.txt"


def fail(msg):
    print("VERIFY-SOURCE FAIL: " + msg)
    return 1


def main():
    if not os.path.exists(manifest):
        return fail("manifest {} not found".format(manifest))
    bad = missing = ok = 0
    with open(manifest, encoding="utf-8") as fh:
        for i, raw in enumerate(fh):
            line = raw.split("#", 1)[0].strip()
            if not line:
                continue
            parts = line.split()
            if len(parts) < 3 or len(parts[0]) != 64:
                print("  malformed entry at line {}: {!r}".format(i + 1, raw.rstrip()))
                bad += 1
                continue
            digest, path, url = parts[0], parts[1], parts[2]
            if not os.path.exists(path):
                print("  MISSING: {} ({})".format(path, url))
                missing += 1
                continue
            h = hashlib.sha256(open(path, "rb").read()).hexdigest()
            if h == digest:
                print("  OK: {}".format(path))
                ok += 1
            else:
                print("  HASH MISMATCH: {} recorded={} actual={}".format(
                    path, digest, h))
                bad += 1
    print("checked: {} ok, {} missing, {} bad".format(ok, missing, bad))
    if bad or missing:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
