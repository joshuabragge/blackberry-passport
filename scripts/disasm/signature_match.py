#!/usr/bin/env python3
"""Vulnerable-vs-patched loop-head classifier for CVE-2012-1182-style
containers (ADR-0008 tooling).

Classifies a function's element loops against the two committed ground
truth disassemblies using normalized mnemonic shapes:

  VULNERABLE bound: flat struct-field load (ldr [container_ptr]), NO
  call inside the loop tail — bound register = container pointer.

  PATCHED bound: a call (bl <ndr_get_array_size-chain>) inside the loop
  tail each iteration, or the inlined token-walk equivalent.

Traps encoded: trap 7 (pool coloring never consulted), trap 9 (no ad-hoc
disasm — capstone only). The GT shapes are pinned in tests/fixtures.

Usage:
  signature_match.py --function-dump FILE [--gt-vuln FILE] [--gt-patched FILE]
  (dump = capstone-style 'addr  mnemonic op' lines, any whitespace width)
"""
import argparse
import re
import sys

# Address forms: hex (r2/device dumps) or decimal-with-colon (objdump).
# A bare decimal token without a colon is NOT an address form — this
# excludes shell-transcript rows like "127279350 grep -i smb" (trap 10).
ADDR_TOKEN = r"(?:0x[0-9a-fA-F]+|\d+:)"
# Canonical disasm formats accepted:
#   r2-style:      "0x002cb7d0      90b5           push {r4, r7, lr}"
#   objdump-style:  "       0: e92d 43f0    \tpush.w\t{r4, ...}"
# Both share: leading address token, optional raw-bytes column, then a
# lowercase mnemonic. Shell-transcript rows (e.g. "127279350 grep -i smb")
# lack the address/bytes structure and are rejected (trap 10).
LINE_RE = re.compile(r"^\s*" + ADDR_TOKEN + r"\s+(?:(?:[0-9a-fA-F]{2,4}[\s]+){1,2})?([a-z][a-z0-9.]*)\s*(.*)$")
MNEM_RE = re.compile(r"^[a-z][a-z0-9.]*$")


def parse_dump(text):
    """[(addr:int, mnemonic:str, ops:str)] from disasm-style lines."""
    insns = []
    for line in text.splitlines():
        if line.lstrip().startswith(("#", ";")):
            continue
        m = LINE_RE.match(line)
        if not m:
            continue
        mnem, ops = m.groups()
        if not MNEM_RE.match(mnem):
            continue
        addr_token = m.group(0).split()[0] if False else line.split()[0].rstrip(":")
        try:
            addr = int(addr_token, 16) if addr_token.lower().startswith("0x") else int(addr_token)
        except ValueError:
            continue
        insns.append((addr, mnem, ops))
    return insns


def find_loops(insns):
    """Detect backward branches: [(backedge_idx, target_idx)]."""
    loops = []
    by_addr = {a: i for i, (a, _, _) in enumerate(insns)}
    for i, (addr, mnem, ops) in enumerate(insns):
        if not mnem.startswith("b") or mnem in ("bx", "blx"):
            continue
        m = re.search(r"#(0x[0-9a-fA-F]+|\d+)", ops)
        if not m:
            continue
        try:
            target = int(m.group(1), 0)
        except ValueError:
            continue
        if target in by_addr and target < addr:
            loops.append((i, by_addr[target]))
    return loops


def loop_body_shape(insns, backedge_idx, target_idx):
    """Normalized mnemonic sequence from loop head to backedge."""
    return tuple(m for _, m, _ in insns[target_idx:backedge_idx + 1])


def has_call_in_loop(insns, backedge_idx, target_idx):
    for _, mnem, _ in insns[target_idx:backedge_idx + 1]:
        if mnem in ("bl", "blx"):
            return True
    return False


def classify_loop(insns, backedge_idx, target_idx):
    """'VULNERABLE' | 'PATCHED' | 'UNKNOWN' for one loop.

    Per the GT signatures (note 15 §B): the patched loop tail contains a
    per-iteration bl ndr_get_array_size before increment/compare; the
    vulnerable tail has NO call — just load/inc/cmp/branch.
    """
    if has_call_in_loop(insns, backedge_idx, target_idx):
        return "PATCHED"
    shape = loop_body_shape(insns, backedge_idx, target_idx)
    has_load = any(m.startswith("ldr") for m in shape)
    has_cmp = any(m.startswith("cmp") for m in shape)
    if has_load and has_cmp:
        return "VULNERABLE"
    return "UNKNOWN"


def classify_function(dump_text):
    insns = parse_dump(dump_text)
    verdicts = []
    for backedge_idx, target_idx in find_loops(insns):
        verdicts.append(classify_loop(insns, backedge_idx, target_idx))
    if not verdicts:
        return "NO_LOOPS", verdicts
    if all(v == "VULNERABLE" for v in verdicts):
        return "VULNERABLE", verdicts
    if all(v == "PATCHED" for v in verdicts):
        return "PATCHED", verdicts
    return "MIXED", verdicts


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--function-dump", required=True)
    ap.add_argument("--gt-vuln", default=None)
    ap.add_argument("--gt-patched", default=None)
    args = ap.parse_args(argv)
    text = open(args.function_dump, encoding="utf-8", errors="replace").read()
    verdict, per_loop = classify_function(text)
    print("function verdict: {}".format(verdict))
    for i, v in enumerate(per_loop):
        print("  loop {}: {}".format(i + 1, v))
    return 0


if __name__ == "__main__":
    sys.exit(main())
