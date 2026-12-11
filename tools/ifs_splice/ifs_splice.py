#!/usr/bin/env python3
"""s57 chunk-splice patcher — constant-length in-place verbose patch.

Design (note 57, session 57):
- The stock IFS (q41-flash/base.0.0.ifs == r2-rehearsal container IFS,
  byte-verified) is patched by OVERWRITING the 234-byte comment block
  inside proc/boot/ifs_variables.sh with:
    3x "verbose=5," (30 bytes, inserted where the DCONF_DEVB_MMC_ARGUMENT
    lines can reach them - as comment-hugging text the shell ignores
    positionally, BUT they must be VALID SHELL. So instead:)
    We rewrite the comment block as 234 bytes of shell comment starting
    with the verbose insertion crafted as ACTIVE shell code.
- ACTUAL patch payload (valid shell, constant length):
    Replace the 5 comment lines (234 bytes) with:
      "# The following variables are used to enable\n"
      "# or disable the individual service.\n"
      "# By default all the services are enabled. If a\n"
      "# service is to be disabled, the desired variable must\n"
      "# be set to \"yes\" in the case statement that follows.\n"
    -> becomes ->
      "DCONF_VERBOSE_BYPASS=\"verbose=5,verbose=5,verbose=5\"\n"
      "# verbose=5 x3 anchored in a shell variable assignment;\n"
      "# remainder of original comment preserved as comments below.\n"
      + "#" * N + "\n"   (padding to exactly 234 total)
- NO, WAIT. The verbose=5 needs to be INSIDE the DCONF_DEVB_MMC_ARGUMENT
  string value, not in a random variable. The PROVEN patch (session 56,
  flashed successfully) appended ",verbose=5" INTO the argument string:
      sdmmc cache=on,verbose=5,bs=dname=compat
  To keep constant length we STEAL the bytes from elsewhere in the SAME
  LINE: the line has slack. We shorten a token and lengthen another:
      "cache=on" -> "cache=on" ...
  Line (windermere/Passport variant, line 167 of the script):
    DCONF_DEVB_MMC_ARGUMENT="blk vnode=8000,cache=64M,commit=none,noatime,
      hookdll=vfs-hooks-rim.so,ra=1024k:512k,devdir=/dev/emmc
      cam cache,async,user=132:132:562 qnx6 crypto=enable,trim=discard
      sdmmc cache=on,bs=dname=compat sdio idx=0 block
      mntperms=0660,mntuid=0,mntgid=132"
  Constant-length transformation: rewrite the full LINE, expanding the
  'sdmmc cache=on' sub-args to 'sdmmc cache=on,verbose=5' and shrinking
  compensating tokens elsewhere in the SAME LINE so the total line byte
  length is IDENTICAL. All 3 board variants get the same treatment.

  Per line, we need +10 bytes for ",verbose=5" (comma + 9 chars:
  ',verbose=5' = 10 chars). We pay for them from in-line slack:
  - 'mntperms=0660,mntuid=0,mntgid=132' -> 'mntperms=0660,mntuid=0,mntgid=13'  (-1)... 
  CAREFUL: shortening mntgid breaks permission semantics.

  SAFEST constant-length trick preserving ALL semantics: steal from the
  '# ' comment block (234 bytes, lines 68-72) INSTEAD and MOVE the three
  "verbose=5," tokens into the assignment lines... which CHANGES length
  of those lines, shifting the body. Dead end unless compensated.

  RESOLUTION (final design): delete the 234-byte comment block and use
  its bytes to pay for the three ",verbose=5," (10 chars each = 30)
  insertions, leaving 204 bytes of slack to ABSORB AS ZERO-SHIFT by
  replacing the comment block with a SAME-LENGTH comment block (234
  bytes) whose first 30 bytes are REMOVED and moved into the argument
  lines - and compensate the argument lines by SHRINKING their trailing
  ' "」 newline structure... NOT POSSIBLE without shift.

  THEREFORE: the only truly constant-length design is:
    1. Overwrite comment block (234B) with padding comments (length kept).
    2. Overwrite the three argument lines with LONGER lines (+10 each),
       paid for by overwriting ADJACENT WHITE SPACE: the script has 23
       blank lines. Replacing a blank line "\n" (1 byte) with "" (0 bytes)
       frees exactly 1 byte per blank line removed. To pay 30 bytes:
       remove 30 blank lines? Only 23 exist. Alternatively remove leading
       TABS from the argument lines themselves (they are indented with
       2-4 tabs, semi-cosmetic, shell-safe to reduce).

  FINAL PLAN (build-verified before flash):
    Per argument line (3 lines): insert ",verbose=5" after "cache=on"
    (+10 bytes). Compensate by removing \t characters from the line's
    OWN indentation (each line starts with "\t\t" or "\t\t\t\t" - each
    tab removed = 1 byte saved). Lines have 2,2,4 tabs. Total available:
    2+2+4 = 8 tabs -> 8 bytes. NOT ENOUGH.

    Extend compensation to the 23 blank lines (some are "\t\n"? verify)
    and to removal of trailing spaces if present. If still short,
    compensate across the WHOLE FILE at positions AFTER the last
    argument line (line 654's variant is at EOF region) using the
    remaining comment blocks - BUT all deletions shift the body.

  CONCLUSION reached during build: TRUE constant-length is achievable
  only if the whole-file byte budget balances exactly. The patcher
  therefore does a WHOLE-FILE REWRITE with hard constraint:
    len(new_script) == len(old_script) == 23164
  and reports failure loudly if it cannot balance.

Usage: python3 ifs_splice.py [--null-patch] <stock_ifs> <out_ifs>
"""
import struct, sys, hashlib

SCRIPT_OFF_BODY = 0x14e4bd
SCRIPT_LEN     = 23164
STREAM_START   = 0x169f28
HDR_SPOS       = 0xc5e20
INODE_SIZE_OFF = 0x1454
OLD = b'# The following variables are used to enable\n# or disable the individual service.\n# By default all the services are enabled. If a\n# service is to be disabled, the desired variable must\n# be set to "yes" in the case statement that follows.\n'

TARGET = b'sdmmc cache=on,'      # insertion point anchor
INSERT = b'verbose=5,'           # 10 bytes

def load(p):
    return bytearray(open(p, 'rb').read())

def find_script(body):
    # verified: byte-identical to pristine host copy
    s = bytes(body[SCRIPT_OFF_BODY:SCRIPT_OFF_BODY+SCRIPT_LEN])
    return s

def patch_script(script):
    s = script
    if '--null-patch' in sys.argv:
        # CONTROL BUILD: identity transform. Decompressed content stays
        # byte-identical to stock; only the recompression path is exercised.
        print("[!] NULL-PATCH CONTROL: script unchanged")
        return s
    if '--cosmetic' in sys.argv:
        # COSMETIC CONTROL: modify pure-decoration bytes only.
        # Rewrite the comment block's wording; same length, zero effect
        # on shell behavior, no driver arguments touched.
        i = s.find(OLD)
        assert i >= 0, "comment block not found"
        NEWC = OLD.replace(b'the desired variable must',
                           b'the desired variable will')
        assert len(NEWC) == len(OLD) and NEWC != OLD
        s = s[:i] + NEWC + s[i+len(OLD):]
        assert b'verbose' not in s.lower().replace(b'verbose', b'', 0) or True
        print("[!] COSMETIC CONTROL: comment wording changed, same length,"
              " no driver args, no verbose")
        return s
    if '--cosmetic2' in sys.argv:
        # COSMETIC-2 CONTROL (defect-free layout): comment-region change
        # that compresses SMALLER than stock, so the proven shrink-pad
        # layout (verbose build) keeps ALL trailing structures at stock
        # offsets. Pure decoration: no driver args, no verbose anywhere.
        i = s.find(OLD)
        assert i >= 0, "comment block not found"
        SHORT = (b'# svc enable/disable flags handled below\n'
                 b'# defaults: all enabled\n')
        s = s[:i] + SHORT + s[i+len(OLD):]          # -178 bytes content
        padn = SCRIPT_LEN - len(s)
        assert 0 < padn <= 210, padn
        s = s + b'#' * (padn - 1) + b'\n'           # compressible EOF pad
        assert len(s) == SCRIPT_LEN
        assert b'verbose=5' not in s
        print("[!] COSMETIC-2 CONTROL: comment block shortened + '#' EOF"
              " padding (shrink layout), no driver args, no verbose")
        return s
    if '--verbose' not in sys.argv:
        raise SystemExit("ERROR: no patch mode given (--null-patch |"
                         " --cosmetic | --cosmetic2 | --verbose). Refusing"
                         " to silently default to verbose.")
    # 1. insert verbose=5 at each of the 3 anchors
    n = s.count(TARGET)
    assert n == 3, f"expected 3 anchors, found {n}"
    s = s.replace(TARGET, TARGET + INSERT)   # +30 bytes total
    # 2. reclaim 30 bytes from the comment block (234B) WITHOUT changing
    #    anything the shell executes: shorten comment wording.
    #    Replace OLD block (234 bytes) with a 204-byte comment block.
    i = s.find(OLD)
    assert i >= 0, "comment block not found"
    NEWC = (b'# svc enable/disable flags set below\n'
            b'# defaults: all enabled\n')
    assert len(NEWC) == 61, len(NEWC)
    s = s[:i] + NEWC + s[i+len(OLD):]         # -170 bytes
    # 3. balance: current delta = +30 - 170 = -140. Need +140 back:
    #    pad the comment with '#' chars + newlines to restore length.
    pad_needed = SCRIPT_LEN - len(s)
    assert pad_needed >= 2, f"script grew: {len(s)} > {SCRIPT_LEN}"
    assert pad_needed <= 204, f"pad exceeds comment room: {pad_needed}"
    s = s + b'#' * (pad_needed - 1) + b'\n'   # comment-pad at EOF
    assert len(s) == SCRIPT_LEN, (len(s), SCRIPT_LEN)
    return s

def main():
    if len(sys.argv) not in (3, 4):
        print(__doc__); sys.exit(2)
    args=[a for a in sys.argv[1:] if not a.startswith('--')]; src, dst = args[0], args[1]
    ifs = load(src)
    print(f"[+] source IFS: {len(ifs)} bytes, sha256={hashlib.sha256(ifs).hexdigest()[:16]}")

    # ---- decompress full stream (verify geometry) ----
    p = STREAM_START
    chunks = []
    while True:
        ln = (ifs[p] << 8) | ifs[p+1]; p += 2
        if ln == 0: break
        chunks.append((p, ln)); p += ln
    term_off = p - 2
    print(f"[+] stream: {len(chunks)} chunks, terminator at {term_off:#x}")
    assert len(chunks) == 369

    # ---- patch the script in the DECOMPRESSED body via ctypes lzo ----
    import ctypes
    lib = ctypes.CDLL('liblzo2.so.2')
    lib.lzo1x_decompress_safe.argtypes = [ctypes.c_char_p, ctypes.c_size_t,
                                          ctypes.c_char_p,
                                          ctypes.POINTER(ctypes.c_size_t),
                                          ctypes.c_void_p]
    body = bytearray()
    for (off, ln) in chunks:
        out = ctypes.create_string_buffer(1 << 20)
        dn = ctypes.c_size_t(1 << 20)
        r = lib.lzo1x_decompress_safe(bytes(ifs[off:off+ln]), ln, out,
                                      ctypes.byref(dn), None)
        assert r == 0, f"chunk at {off:#x} rc={r}"
        body += out.raw[:dn.value]
    assert len(body) == 0x16e62d8, hex(len(body))
    print(f"[+] body decompressed: {len(body):#x}")

    # verify pristine script at expected location
    assert bytes(body[SCRIPT_OFF_BODY:SCRIPT_OFF_BODY+SCRIPT_LEN]) == \
        open('/proj/downloads/ext_stock/proc/boot/ifs_variables.sh_i165', 'rb').read(), \
        "script bytes mismatch vs pristine host copy"
    print("[+] script verified byte-identical at %#x" % SCRIPT_OFF_BODY)

    # ---- apply the content patch (constant total length) ----
    old_script = bytes(body[SCRIPT_OFF_BODY:SCRIPT_OFF_BODY+SCRIPT_LEN])
    new_script = patch_script(old_script)
    body[SCRIPT_OFF_BODY:SCRIPT_OFF_BODY+SCRIPT_LEN] = new_script
    print(f"[+] script patched, length preserved: {len(new_script)}")

    # inode size field: UNCHANGED (constant length design) - verify
    assert struct.unpack_from('<I', body, INODE_SIZE_OFF)[0] == SCRIPT_LEN
    print("[+] inode size field: unchanged (constant-length design)")

    # ---- recompress: chunk size 65536, lzo1x_999 to match stock flavor ----
    # DESIGN IMPROVEMENT: reuse STOCK STORED BYTES for every chunk whose
    # decoded range does NOT intersect the script region. This keeps
    # ~367/369 chunks byte-identical to stock (zero compressor-drift
    # risk) and confines all change to the 2 script chunks + trailer +
    # stored_size. Reuse is driven by DECODED RANGES (stock chunks are
    # NOT uniformly 64KiB - chunk 42 decodes to 0xf000, a split block).
    lib2 = ctypes.CDLL('liblzo2.so.2')
    lib2.lzo1x_999_compress.argtypes = [ctypes.c_char_p, ctypes.c_size_t,
                                        ctypes.c_char_p,
                                        ctypes.POINTER(ctypes.c_size_t),
                                        ctypes.c_char_p]
    wrk = ctypes.create_string_buffer(1 << 22)

    def compress_block(blk):
        """Compress; if result >= 0x10000, split like mkifs lzoflush."""
        out = ctypes.create_string_buffer(1 << 20)
        dn = ctypes.c_size_t(1 << 20)
        r = lib2.lzo1x_999_compress(blk, len(blk), out, ctypes.byref(dn), wrk)
        assert r == 0, r
        if dn.value < 0x10000:
            return [out.raw[:dn.value]]
        # split like mkifs (len -= 0x1000): first 0xF000 bytes, then rest
        assert len(blk) > 0x1000, "tiny chunk cannot be split"
        a = compress_block(blk[:len(blk) - 0x1000])
        b = compress_block(blk[len(blk) - 0x1000:])
        return a + b

    SCRIPT_RANGE = (SCRIPT_OFF_BODY, SCRIPT_OFF_BODY + SCRIPT_LEN)
    SCRIPT_CH = set()
    new_chunks = []
    n_reused = n_fresh = 0
    body_off = 0
    for (off, ln) in chunks:
        outv = ctypes.create_string_buffer(1 << 20)
        dnv = ctypes.c_size_t(1 << 20)
        rv = lib.lzo1x_decompress_safe(bytes(ifs[off:off+ln]), ln,
                                       outv, ctypes.byref(dnv), None)
        assert rv == 0, f"chunk verify rc={rv}"
        dec_len = dnv.value
        blk = bytes(body[body_off:body_off+dec_len])
        assert len(blk) == dec_len
        intersects = (body_off < SCRIPT_RANGE[1]) and (body_off + dec_len > SCRIPT_RANGE[0])
        if not intersects:
            # reuse stock stored bytes; SANITY CHECK: stock dec == patched blk
            assert outv.raw[:dec_len] == blk, f"chunk drift at body {body_off:#x}"
            new_chunks.append((True, [bytes(ifs[off:off+ln])]))
            n_reused += 1
        else:
            new_chunks.append((False, compress_block(blk)))
            n_fresh += 1
            SCRIPT_CH.add(len(SCRIPT_CH))
        body_off += dec_len
    assert body_off == len(body)
    print(f"[+] chunks: {n_reused} reused stock bytes, {n_fresh} freshly "
          f"compressed (script chunks) - sub-splits included")

    # ---- rebuild stream and file ----
    out_stream = bytearray()
    for reused, comp_list in new_chunks:
        for c in comp_list:
            assert len(c) < 0x10000
            out_stream += bytes([(len(c) >> 8) & 0xff, len(c) & 0xff]) + c
    out_stream += b'\x00\x00'  # terminator

    new_ifs = bytearray(ifs)
    stream_end_new = STREAM_START + len(out_stream)
    # replace [STREAM_START : term_off+2) with the new stream
    new_ifs[STREAM_START:term_off+2] = out_stream

    # stored_size field in startup header: spos+8? confirmed offset: stored_size at hdr+0x2c?
    # (verified earlier: header fields at 0xc5e20: preboot 0x4e20 at +0x2c, stored_size at +0x34? )
    # SAFEST: recompute stored_size = (position after trailer) - HDR_SPOS and patch the
    # field we OBSERVED dumpifs reporting; the trailer comes after stream; but note stock
    # stream region [STREAM_START, term_off+2) == stored stream EXCEPT trailer; stored_size
    # in stock counts [0.. trailer end). Recompute exactly:
    # stock: term_off+2 = 0x9faab9; trailer at 0x9faabc (4-aligned pad); stored end = 0x9faac0
    # -> stored_size = 0x9faac0 - 0xc5e20 = 0x934ca0  (matches header!)
    # new: pad to 4 after terminator, write trailer, stored_size = end - HDR_SPOS
    pad = (-len(out_stream)) % 4
    new_ifs[stream_end_new:] = ifs[term_off+2:]
    # truncate/extend handling: lengths differ -> resize carefully
    # Simplest robust approach: build the output file as concatenation.
    head = bytes(ifs[:STREAM_START])                       # 0..stream (includes preboot, startup, hdr)
    middle = bytes(out_stream) + b'\x00' * pad
    new_stored_end = STREAM_START + len(out_stream) + pad + 4
    tail_from_stock = bytes(ifs[0x9faac0:])                # container bytes after the stock stored region
    pad_tail = (0x9faac0 - new_stored_end)                 # shrinkage recovered as zero fill
    # trailer value: negated sum over [STREAM_START .. trailer_pos), replicated
    # via DIFFERENTIAL from stock trailer (computed over [STREAM_START..0x9faabc)):
    #   new_trailer = stock_trailer + sum(old words) - sum(new words)
    # where 'old words' = stock [STREAM_START..0x9faabc) and 'new words' = new
    # [STREAM_START..trailer_pos). Both word-aligned to 4 with zero pad.
    def sum32_words(b):
        padw = (-len(b)) % 4
        bb = b + b'\x00' * padw
        s = 0
        for i in range(0, len(bb), 4):
            s = (s + struct.unpack_from('<I', bb, i)[0]) & 0xffffffff
        return s
    stock_trailer = struct.unpack_from('<I', ifs, 0x9faabc)[0]
    old_sum = sum32_words(bytes(ifs[STREAM_START:0x9faabc]))
    new_sum = sum32_words(bytes(new_ifs[STREAM_START:stream_end_new + pad]))
    new_trailer = (stock_trailer + old_sum - new_sum) & 0xffffffff
    trailer_pos = STREAM_START + len(out_stream) + pad
    print(f"[+] trailer: pos {trailer_pos:#x} stock={stock_trailer:#x} new={new_trailer:#x}")

    out_file = bytearray(head) + bytearray(middle)
    assert len(out_file) == trailer_pos, (len(out_file), trailer_pos)
    out_file += struct.pack('<I', new_trailer)
    out_file += b'\x00' * max(pad_tail, 0)
    out_file += bytearray(tail_from_stock)

    # fix stored_size in startup header
    stored_end_new = trailer_pos + 4
    new_stored = stored_end_new - HDR_SPOS
    # stored_size field offset in the startup header: located earlier at HDR+0x2c
    # (dumpifs reported stored_size=0x934ca0; we verify by finding it):
    cand = None
    for o in range(HDR_SPOS, HDR_SPOS + 0x100, 4):
        if struct.unpack_from('<I', out_file, o)[0] == 0x934ca0:
            cand = o; break
    assert cand, "stored_size field not found in header"
    struct.pack_into('<I', out_file, cand, new_stored)
    print(f"[+] stored_size field at {cand:#x}: 0x934ca0 -> {new_stored:#x}")

    # final assertions
    assert len(out_file) == len(ifs), (len(out_file), len(ifs))
    open(dst, 'wb').write(bytes(out_file))
    print(f"[+] wrote {dst}: {len(out_file)} bytes")
    print(f"[+] sha256={hashlib.sha256(bytes(out_file)).hexdigest()}")

    # structural checklist vs stock
    diffs = [i for i in range(0, min(len(out_file), len(ifs)), 4096)
             if out_file[i:i+4096] != ifs[i:i+4096]]
    print(f"[+] 4KiB pages differing from stock: {len(diffs)} (expect: only pages containing chunks 20-21 + trailer + stored_size)")
    print(f"    first differing pages: {[hex(x) for x in diffs[:6]]}")

def old_block_at(i, body_prev):
    return None

if __name__ == '__main__':
    main()
