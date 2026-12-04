#!/usr/bin/env python3
"""Doc-lint for the blackberry-passport repo. Rules keyed to ADR-0008.

Exit 0 = clean; exit 1 with violations listed. Runs in CI on every PR;
fast and dependency-free (stdlib only). Forward-only: notes opened
before 2026-12-04 are exempt from format rules (amnesty, ADR-0008).
"""
import hashlib
import os
import re
import subprocess
import sys

ERRORS = []
NOTE_RE = re.compile(r"^docs/research/(\d\d)-.*\.md$")
RAW_DIR = "docs/research/raw"
EXEMPT_NOTES = {
    # Pre-rule notes (amnesty, ADR-0008). The decisive-observation
    # header requirement applies forward-only.
    "docs/research/13-samba-30137-source-audit-and-fingerprints.md",
    "docs/research/14-q34-carve-smbd-extraction.md",
    "docs/research/15-note15-cve-2012-1182-verdict-partial.md",
    "docs/research/15-note15-cve-2012-1182-verdict-ROUTE2-INVOKED.md",
}
MANIFEST = "docs/sources/manifest.txt"


def err(msg):
    ERRORS.append(msg)


def changed_files(base="origin/main"):
    """Files added/changed in this PR vs the base branch.

    Uses the MERGE BASE with the base branch, so stacked PRs only
    lint the delta they themselves introduce (ADR-0008 T4-friendly).
    """
    try:
        out = subprocess.run(["git", "merge-base", "HEAD", base],
                             capture_output=True, text=True, check=True)
        base_sha = out.stdout.strip()
        out = subprocess.run(
            ["git", "diff", "--name-only", "--diff-filter=ACMR", base_sha],
            capture_output=True, text=True, check=True)
        return [l.strip() for l in out.stdout.splitlines() if l.strip()]
    except Exception:
        return []


def rule_milestone(files):
    """R1. README milestone/tracker diff present when docs change."""
    if any(f.startswith("docs/") for f in files) and not any(
            f == "README.md" for f in files):
        err("[R1] docs/ changed without a README.md milestone/tracker "
            "update (standing per-PR convention)")


def rule_decisive_header(files):
    """R2. New research notes declare a Decisive observation section."""
    for f in files:
        m = NOTE_RE.match(f)
        if not m:
            continue
        if f in EXEMPT_NOTES or not os.path.exists(f):
            continue
        try:
            head = open(f, encoding="utf-8", errors="replace").read(4000)
        except OSError:
            continue
        if "## Decisive observation" not in head:
            err("[R2] {}: missing '## Decisive observation' header "
                "(ADR-0008 T2; declare measurement + interpretation "
                "table + route B before analysis)".format(f))


def rule_raw_placement(files):
    """R3. New raw captures go under docs/research/raw/."""
    for f in files:
        if f.startswith("docs/research/") and not NOTE_RE.match(f) \
                and not f.endswith(".md") and not f.startswith(RAW_DIR + "/"):
            err("[R3] raw capture {} outside docs/research/raw/ "
                "(move it, or record amnesty in the PR)".format(f))


def rule_manifest_consistency():
    """R4. Manifest exists and entries parse; local hash spot-verify."""
    if not os.path.exists(MANIFEST):
        err("[R4] missing {} (sha256 source manifest, ADR-0008)".format(
            MANIFEST))
        return
    ok = 0
    for i, line in enumerate(open(MANIFEST, encoding="utf-8")):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if not re.match(r"^[0-9a-f]{64}  \S+  https?://\S+", line):
            err("[R4] {}:{}: malformed entry "
                "(expected: <sha256>  <local-path>  <url>)".format(
                    MANIFEST, i + 1))
        else:
            ok += 1
    if ok == 0:
        err("[R4] {}: no valid entries".format(MANIFEST))


def rule_next_command_has_home(files):
    """R5. A changed note declaring an unexecuted 'next command' should
    carry a matching open-questions row. Lightweight heuristic; the real
    T1/T4 audit is the reviewer's skeptic question, CI just nudges."""
    oq = "docs/open-questions.md"
    for f in files:
        if not f.endswith(".md") or not os.path.exists(f):
            continue
        try:
            body = open(f, encoding="utf-8", errors="replace").read().lower()
        except OSError:
            continue
        if "next command" in body and "inherited" not in body \
                and not os.path.exists(oq):
            err("[R5] {}: declares a next command but "
                "docs/open-questions.md is missing".format(f))


def verify_manifest_hashes_locally():
    """Local-only spot verification (CI runners lack gitignored
    artifacts). Catches reference-tree mutation (playbook trap 8)."""
    if not os.path.exists(MANIFEST) or os.environ.get("CI"):
        return
    for line in open(MANIFEST, encoding="utf-8"):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        m = re.match(r"^([0-9a-f]{64})  (\S+)", line)
        if not m:
            continue
        digest, path = m.groups()
        if os.path.exists(path):
            h = hashlib.sha256(open(path, "rb").read()).hexdigest()
            if h != digest:
                err("[R4-local] {}: hash mismatch -- reference-tree "
                    "mutation? (playbook trap 8)".format(path))


def main():
    base = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
    files = changed_files(base)
    rule_milestone(files)
    rule_decisive_header(files)
    rule_raw_placement(files)
    rule_manifest_consistency()
    rule_next_command_has_home(files)
    verify_manifest_hashes_locally()
    if ERRORS:
        print("DOC-LINT FAILURES:")
        for e in ERRORS:
            print("  " + e)
        sys.exit(1)
    print("doc-lint clean ({} changed files checked)".format(len(files)))


if __name__ == "__main__":
    main()
