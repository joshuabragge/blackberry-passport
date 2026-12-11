#!/usr/bin/env python3
"""s57: splice the verbose-splice IFS into the r2-rehearsal container."""
import hashlib

CONTAINER = '/proj/downloads/r2-rehearsal/base.0.signed'
STOCK_IFS = '/proj/downloads/q41-flash/base.0.0.ifs'
NEW_IFS   = '/out/verbose_splice.ifs'
OUT       = '/out/os.0.verbose-splice.signed'

c = bytearray(open(CONTAINER, 'rb').read())
new_ifs = open(NEW_IFS, 'rb').read()
assert len(new_ifs) == 10485760, len(new_ifs)
assert bytes(c[0x188:0x188+10485760]) == open(STOCK_IFS, 'rb').read(), \
    "r2 embedded IFS != stock IFS"
c[0x188:0x188+10485760] = new_ifs
tail = bytes(c[0x188+10485760:0x188+10485760+16])
print('bytes right after IFS region:', tail.hex(), repr(tail[:8]))
out = bytes(c)
open(OUT, 'wb').write(out)
print('container len:', len(out))
print('sha256:', hashlib.sha256(out).hexdigest())
