#!/usr/bin/env python3
"""Literal-pool resolver with value+(pc+4) correction (ADR-0008 tooling).

Kills the nearest-string-coloring trap (note-15 trap 7): r2-style
annotations on literal pools are nearest-string coloring, NOT resolved
targets. This tool computes the true target of every pc-relative
literal-pool load:

    resolved = pool_value + (consumer_address + 4)

and classifies the target against supplied section boundaries so a .bss
slot is never cited as a .rodata string.

Pinned regression: pool 0x368da4 consumed at 0x1dece resolves to
0x386c76 (.bss) — NOT the string r2 colored it as. See tests.

Usage:
  resolve_pool.py <binary> <hex-consumer-addr> --base HEX [--sections RO=0x0-0x0,BSS=...]
"""
import argparse
import sys


def resolve(pool_value, consumer_addr):
    """True ARM pc-relative target: value + (consumer + 4)."""
    return pool_value + (consumer_addr + 4)


def parse_sections(spec):
    """'RODATA=0x1000-0x2000,BSS=0x380000-0x400000' -> [(name, lo, hi)]"""
    secs = []
    if not spec:
        return secs
    for part in spec.split(","):
        name, rng = part.split("=")
        lo, hi = rng.split("-")
        secs.append((name, int(lo, 16), int(hi, 16)))
    return secs


def classify(target, sections):
    for name, lo, hi in sections:
        if lo <= target < hi:
            return name
    return "unknown"


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("binary")
    ap.add_argument("consumer", help="hex address of the add Rx,pc consumer")
    ap.add_argument("pool_value", help="hex literal value at the pool slot")
    ap.add_argument("--sections", default=None,
                    help="NAME=lo-hi,NAME=lo-hi for target classification")
    args = ap.parse_args(argv)
    consumer = int(args.consumer, 16)
    pool_value = int(args.pool_value, 16)
    target = resolve(pool_value, consumer)
    secs = parse_sections(args.sections)
    print("consumer=0x{:x} pool=0x{:x} resolved=0x{:x} section={}".format(
        consumer, pool_value, target, classify(target, secs)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
