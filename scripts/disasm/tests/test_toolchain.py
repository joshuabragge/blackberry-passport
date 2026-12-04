"""Regression tests pinning the note-15 traps (ADR-0008 tooling).

Every fixture below encodes a REAL mistake made in session 14. A tool
change that silently re-enables one of these traps fails CI here.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from resolve_pool import resolve, parse_sections, classify  # noqa: E402
from signature_match import (classify_function, parse_dump,  # noqa: E402
                             find_loops)
from loop_census import census  # noqa: E402

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))


def test_pool_resolution_bss_not_rodata():
    """Trap 7 regression: pool 0x368da4 consumed at 0x1dece.

    Note 15 pass 2 proved via arithmetic that the r2 string annotation
    ("wkssvc.c:...") was nearest-string coloring: the true target is
    0x368da4 + (0x1dece + 4) = 0x386c76, which lands in .bss. A tool or
    edit that resolves this to .rodata re-opens the trap.
    """
    assert resolve(0x368DA4, 0x1DECE) == 0x386C76
    secs = parse_sections(
        "RODATA=0x100000-0x370000,BSS=0x380000-0x400000")
    assert classify(0x386C76, secs) == "BSS"
    assert classify(0x368DA4, secs) == "RODATA"  # raw value misleads


def test_vulnerable_gt_signature():
    """GT vuln loop tail (note15-gt-vuln-disasm committed pass 3):
    flat field load, no call in the loop -> VULNERABLE."""
    vuln_dump = """
0x1000  ldr   r0, [r5]
0x1002  adds  r6, #1
0x1004  cmp   r6, r0
0x1006  blo   #0x1000
"""
    verdict, per_loop = classify_function(vuln_dump)
    assert verdict == "VULNERABLE", per_loop
    assert per_loop == ["VULNERABLE"]


def test_patched_gt_signature():
    """GT patched loop tail: per-iteration bl ndr_get_array_size ->
    PATCHED."""
    patched_dump = """
0x2000  mov   r0, r4
0x2002  mov   r1, r6
0x2004  bl    #0x9000
0x2008  adds  r5, #1
0x200a  cmp   r5, r0
0x200c  blo   #0x2000
"""
    verdict, per_loop = classify_function(patched_dump)
    assert verdict == "PATCHED", per_loop


def test_mixed_function_reports_mixed():
    """0x2b5964 reality (commit 851abd8): loops 1/2 vulnerable-form,
    loops 3/4 patched-form -> MIXED, never silently one-sided."""
    mixed = """
0x1000  ldr   r0, [r5]
0x1002  adds  r6, #1
0x1004  cmp   r6, r0
0x1006  blo   #0x1000
0x2000  mov   r0, r4
0x2002  bl    #0x9000
0x2006  adds  r5, #1
0x2008  cmp   r5, r0
0x200a  blo   #0x2000
"""
    verdict, per_loop = classify_function(mixed)
    assert verdict == "MIXED", per_loop
    assert sorted(per_loop) == ["PATCHED", "VULNERABLE"]


def test_device_census_format():
    """Census output shape matches the committed note-15 format
    (note15-f2b5964-loops.txt): count line + per-branch rows."""
    # Minimal synthetic Thumb loop: cmp; bcc backward
    import struct
    # cmp r1, #1 ; blt back to 0x2b5962 (imm 0xDBFC), nop
    code = struct.pack("<HHH", 0x2901, 0xDBFC, 0xBF00)
    rows = census(code, 0x2B5964, 0x2B5964 + len(code), thumb=True,
                  base_addr=0x2B5964)
    assert rows, "backward branch not detected"
    assert rows[0]["backedge"] == 0x2B5966
    assert rows[0]["target"] == 0x2B5962
    assert rows[0]["span"] == 4


def test_probe_itself_not_counted_as_data():
    """Trap 10 regression (structural analogue): grep-probe outputs
    referencing the probe itself must not pass census-style checks —
    the census counts only actual backward branches in binary data,
    and parse_dump rejects non-disasm lines like shell transcript rows."""
    shell_noise = "127279350 grep -i smb\n(no output)\n"
    assert parse_dump(shell_noise) == []


if __name__ == "__main__":
    for name, fn in sorted(list(globals().items())):
        if name.startswith("test_") and callable(fn):
            fn()
            print("PASS " + name)
    print("ALL TESTS PASSED")
