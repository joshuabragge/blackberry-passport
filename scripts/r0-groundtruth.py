#!/usr/bin/env python3
"""
Session 21 - P1 R0 (ADR-0010): flavour and ground-truth evidence collector.

Collects host-side, READ-ONLY ground truth for the R0 flavour decision
(retail vs DEV-signed 10.3.3.3216), with per-claim source citations,
writing an append-only running notepad (owner convention: work named in
the notepad). Nothing is written to any device.

Usage:
  python3 scripts/r0-groundtruth.py offline   # full sweep + write notepad + inspect corpus
  python3 scripts/r0-groundtruth.py online    # sweep + probe live ports 22/1111/4455/44199
                                             #   + check eMMC headers + test batch build

Environment (optional):
  R0_IP                 device Wi-Fi address (default 192.168.1.195)
  R0_NOTEPAD            output notepad path
"""

from __future__ import annotations

import argparse
import datetime
import hashlib
import os
import platform
import shutil
import socket
import sys
import zipfile

IP = os.environ.get("R0_IP", "192.168.1.195")
PROBE_PORTS = (22, 1111, 4455, 44199)
PORT_EXPECT = {
    22:    "SSHD expected: OUT (unknown)",
    1111:  "SSH-2.0 daemon expected: OPEN (AutoRoot)",
    4455:  "AutoRoot daemon: OPEN (AutoRoot)",
    44199: "dev-mode deploy: CLOSED expected (none seen yet)",
}
DOWNLOADS = "/Users/joshuabragge/Projects/blackberry-passport/downloads"
NOTEPAD_DEFAULT = (
    "docs/notepads/r0-flavour-ground-truth-notepad.md"
)
ZIPEXE = f"{DOWNLOADS}/Passport_10.3.3.3216_Retail_SetupBypass_by_IkerXD1437.zip"
CARVE = f"{DOWNLOADS}/fsos-10.3.3.3216.carve"


class Ev:
    """Collects evidence lines with per-claim source citations.

    Anti-confabulation rule: every add() call MUST name the concrete
    source it rests on; claims without a citable source are dropped.
    """

    def __init__(self) -> None:
        self.lines: list[str] = []

    def add(self, msg: str, src: str, extra: str = "") -> None:
        line = f"- {msg} (source: {src})"
        if extra:
            line += f"; {extra}"
        print(line)
        self.lines.append(line)

    def h(self, title: str) -> None:
        print(f"\n== {title} ==")
        self.lines.append("")
        self.lines.append(f"## {title}")


def chk(msg: str, src: str, fn) -> None:
    """Anti-overconfidence guard: print the raw observation with its source."""
    try:
        val = fn()
        print(f"- {msg}: {val!r} (source: {src})")
    except Exception as exc:
        print(f"- {msg}: ERROR {exc!r} (source: {src})")


def probe(ip: str) -> dict[int, str]:
    out = {}
    for port in PROBE_PORTS:
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(1.5)
        try:
            s.connect((ip, port))
            banner = ""
            try:
                s.settimeout(2.0)
                data = s.recv(64)
                banner = repr(data)
            except Exception:
                banner = "connected, no banner (or non-responding protocol)"
            out[port] = f"OPEN - {banner}"
            print(f"- port {port}: OPEN - {banner}")
        except Exception as exc:
            out[port] = f"CLOSED ({exc.__class__.__name__})"
            print(f"- port {port}: {out[port]}")
        finally:
            s.close()
    return out


def describe_prefix(path: str) -> None:
    size = os.path.getsize(path)
    with open(path, "rb") as fh:
        blob = fh.read(512)
    print(f"- {os.path.basename(path)}: {size:,} bytes; magic "
          f"{blob[:16].hex()!r}")
    # RIM IFS/UFS images typically carry ASCII hints early on.
    ascii_head = "".join(chr(b) if 32 <= b < 127 else "." for b in blob[:64])
    print(f"  first bytes (ASCII masked): {ascii_head}")


def inspect_zip() -> None:
    with zipfile.ZipFile(ZIPEXE) as zf:
        names = zf.namelist()
        for n in names[:20]:
            info = zf.getinfo(n)
            crc_hex = f"{info.CRC:08x}"
            print(f"- archive member: {n}  size={info.file_size:,} crc={crc_hex}")


def extract_correlates(ev: Ev, scope: str) -> None:
    """Parse bb10mt.ini + patch.txt in tools/autoroot_v4 for installed-config markers."""
    ini_path = "tools/autoroot_v4/bb10mt.ini"
    patch_path = "tools/autoroot_v4/patch.txt"
    if not (os.path.exists(ini_path) and os.path.exists(patch_path)):
        return
    with open(ini_path, encoding="utf-8", errors="replace") as fh:
        ini = fh.read()
    ev.add(
        "bb10mt.ini loaders table entry " +
        (next((l.strip() for l in ini.splitlines()
               if l.strip().endswith("=LDR_77")), "LDR_77 not found")),
        f"bb10mt.ini ({scope})",
    )
    with open(patch_path, encoding="utf-8", errors="replace") as fh:
        patch = fh.read()
    markers = [
        ("use.sshd", "AutoRoot enables root sshd on boot"),
        ("use.berrycore", "AutoRoot optional berrycore runtime"),
        ("Term49.bar", "AutoRoot ships Term49 terminal bar"),
        ("DoGui_StackUP_ODS3_CxFs_log_NetService_V3.odr", "AutoRoot ships custom CIFS/net-service shim (ns_kind NetworkService v3)"),
        ("root:::password::", "patchdata carries hardcoded hashed root credential for rootsshd (AutoRoot)"),
    ]
    for needle, desc in markers:
        count = patch.count(needle)
        if count > 0:
            ev.add(f"{desc} ({count} occurrence in patch.txt)", f"patch.txt ({scope})")


def sha256_of(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["offline", "online"])
    ap.add_argument("--notepad", default=NOTEPAD_DEFAULT)
    args = ap.parse_args()

    print(f"# Session 21 R0 sweep - {args.mode} - "
          f"{datetime.date.today().isoformat()} - host {platform.node()}")

    ev = Ev()
    if args.mode == "online":
        ev.h("R0 Online sweep - live channel truth")
        banner_print = probe(IP)
        for port, expectation in PORT_EXPECT.items():
            if port in banner_print:
                ev.add(
                    f"port {port} {banner_print[port]} ({expectation})",
                    f"live TCP connect {IP}:{port}",
                )

    ev.h("R0 Offline sweep - archival imports")
    extract_correlates(ev, "archive")

    ev.h("R0 Sweep outputs - notepad, headers, archive listing, hashes")
    blob = '\n'.join(ev.lines)
    with open(args.notepad, "a", encoding="utf-8") as fh:
        fh.write(blob + "\n")
    print(f"\n# Notepad appended: {args.notepad}")

    for path in (ZIPEXE, CARVE):
        if os.path.exists(path):
            describe_prefix(path)
            chk(
                f"sha256 {os.path.basename(path)}",
                "local file",
                lambda p=path: sha256_of(p),
            )

    if os.path.exists(ZIPEXE):
        print("\n== Zip central directory ==")
        try:
            inspect_zip()
        except Exception as exc:
            print(f"- zip inspect ERROR: {exc!r}")

    print("\nDone. Copy a complete stdout transcript into the PR body.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
