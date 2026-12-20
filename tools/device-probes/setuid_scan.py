#!/usr/bin/env python3
"""setuid_scan.py — walk the Passport FS via SFTP, flag setuid/setgid
binaries and directory-permission anomalies. Read-only. Classic QNX
local-privesc surface enumeration per BlackHat-Asia-18 QNX methodology.
"""
import sys
import stat
import paramiko
from paramiko.kex_group14 import KexGroup14SHA256
from hashlib import sha1
from cryptography.hazmat.primitives.asymmetric import rsa as _rsa
from cryptography.hazmat.primitives.hashes import SHA1

paramiko.RSAKey.HASHES["ssh-rsa"] = SHA1
def _loader(m):
    m.get_string(); e = m.get_mpint(); n = m.get_mpint()
    return paramiko.RSAKey(key=_rsa.RSAPublicNumbers(e, n).public_key())
paramiko.Transport._key_info["ssh-rsa"] = _loader
class KexG14SHA1(KexGroup14SHA256):
    name = "diffie-hellman-group14-sha1"; hash_algo = sha1

ip, user, keyfile = sys.argv[1], sys.argv[2], sys.argv[3]
roots = sys.argv[4:] or ["/"]
pkey = paramiko.RSAKey.from_private_key_file(keyfile)
import socket as sk
sock = sk.socket(); sock.settimeout(30); sock.connect((ip, 22))
t = paramiko.Transport(sock)
t._preferred_keys = ("ssh-rsa",)
t._preferred_pubkeys = ("ssh-rsa",)
t._preferred_kex = ("diffie-hellman-group14-sha1",)
t._kex_info = {"diffie-hellman-group14-sha1": KexG14SHA1}
t._preferred_macs = ("hmac-sha1",)
t.start_client(timeout=25)
t.auth_publickey(user, pkey)
sftp = paramiko.SFTPClient.from_transport(t)

SKIP = ("/proc/", "/sys/", "/dev/", "/accounts/1000/appdata/")
seen_dirs = 0
hits = []

def walk(path, depth=0):
    global seen_dirs
    if depth > 8:
        return
    try:
        entries = sftp.listdir_attr(path)
    except IOError as e:
        return
    seen_dirs += 1
    for a in entries:
        m = a.st_mode & 0o7777  # QNX modes: keep perm+setid bits only
        mt = a.st_mode & 0xF0000000 if a.st_mode & 0xF0000000 else (a.st_mode & 0o170000)
        # classify via raw high bits, defensively
        raw = a.st_mode
        if raw & 0x40000000 or (raw & 0o170000) == 0o040000:
            is_dir = True
        else:
            is_dir = False
        full = (path.rstrip("/") + "/" + a.filename)
        if is_dir:
            if not any(full.startswith(s) or full + "/" == s for s in SKIP):
                walk(full, depth + 1)
        elif not is_dir and (m & 0o6000):
            kind = "setuid" if (m & 0o4000) else "setgid"
            hits.append((kind, oct(m & 0o7777), a.st_size, full))
            print(f"HIT {kind} {oct(m & 0o7777)[:5]:>6} {a.st_size:>9} {full}", flush=True)

for r in roots:
    walk(r)
print(f"SCANNED_DIRS={seen_dirs} HITS={len(hits)}")
sftp.close(); t.close()
