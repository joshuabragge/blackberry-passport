# Research note 34: The v4 wire protocol — recovered from the author's released source; handshake working through negotiation; auth-challenge divergence identified

Date: 2026-12-06
Branch: sessions/session-34-v4-client
Method: protocol archaeology from github.com/bb10root/bb10mt
(mainnet.pas + ucrypto.pas), validated live against the fresh
device's 4455 daemon. Deliverable: tools/v4client/bb_connect.py
(pure-Python v4 client). Raw session logs /tmp/bb-*.log (mirrored
out-of-repo).

## 1. The breakthrough: the client protocol source is PUBLIC

The author open-sourced bb10mt (Pascal) on GitHub. mainnet.pas
contains the complete v4 connect client: frame layout
(len16|version=2|code16, all BE except noted), the command enum
(hello=1, feedback=2, startRequest=3, encChallengeResp=4,
decChallengeResp=5, keepAlive=6, sendSSHKey=7,
authChallengeReq=8, authChallengeResp=9, authenticate=10,
startServices=11, close=12), the RSA-1024 ephemeral-key
negotiation, the AES-CBC encrypted channel (session key = challenge
item id 2), the raw PKCS#1 v1.5 signature over a 35-byte blob
(challenge[:30] ++ QCONNDOOR_PERMISSIONS 03 04 76 83 01) hashed
SHA-1 with an explicit EMSA DigestInfo prefix — signed AS-IS, no
library re-hash — and HashPassV2 (iterative SHA-512: counter LE u32
|| salt || running-hash, then challenge prepended once mid-stream).

## 2. Live validation (working!)

Our Python port negotiates SUCCESSFULLY with the flashed device:
- HELLO accepted (feedback 0)
- START REQUEST accepted: server returns RSA-encrypted challenge
  (frame: src_len and cont_len fields are LITTLE-ENDIAN at offsets
  10/16 — LEtoN in source; we initially mis-read as BE)
- Challenge decrypts to a TLV list: items id=1 (PIN, blank ff),
  id=2 (16-byte AES session key), id=3 (BSN, blank), and —
  IMPORTANT — id=18 (16 bytes, UNDOCUMENTED in the public source)
- DecryptedChallengeResponse accepted: **challenge feedback 0** —
  the daemon verifies our raw RSA signature and approves

So: framing, negotiation, session-key derivation, and challenge
response are all CORRECT and PROVEN against the live device.

## 3. The remaining gap: post-challenge authenticate divergence

After challenge acceptance, the public-source state machine has the
client send tcAuthenticateChallengeRequest (code 8) and await code
9 (iterations/salt/challenge). The flashed daemon returns SILENCE
(verified across 4 clean attempts, 45-120s patience, graceful
tcClose, spaced retries; combo test also tried code 10 directly —
also silence).

Conclusion: the flashed daemon is a NEWER revision than the
published source (consistent with the extra challenge item id=18,
absent from the repo's CHALLENGE_ITEM_* constants). Its
authenticate step differs — possibly gated on the id=18 token
(an anti-replay device identifier? a second-stage key?), or it
expects a different next command after the challenge response.

Candidate explanations (to test next session):
a) The id=18 item must be echoed/included in the challenge response
   (the DecryptedChallengeResponse plain-payload layout may carry
   an additional field in the newer protocol revision).
b) The newer daemon expects a different code than 8/10 post-
   challenge (revision drift).
c) Dev-mode auth caching on the phone requires a toggle-off/on
   between attempts (server-side state).
d) Ask the author (t.me/bb10root) about id=18 — one message now
   has a precise technical question behind it.

## 4. Tactical assets recovered (bonus)

While carving the flashed ufs (/var/rootdata region) we also
extracted, byte-complete: the sys.data.getroot package (the
4455/1111 service BAR) containing a full OpenSSH suite
(ssh/scp/sftp/ssh-keygen/mksh), the sshd_config with
AuthorizedKeysFile=/etc/ssh/authorized_keys2
/accounts/devuser/.ssh/authorized_keys2 and AllowUsers=root, and
the MASTER PUBLIC KEY of the provisioning pipeline
(root@BLACKBERRY-C0E6). The u_root/__root SUID helpers
(procmgr_ability unlock + setuid + system(argv)) were confirmed
inside the root-trigger RCFS. These are the on-device building
blocks for the root SSH channel once the protocol lands.

## 5. Where this leaves the board

- Wire protocol: SOLVED through challenge acceptance (live-proven)
- Authenticate stage: ONE divergence left (id=18 token /
  revision drift) — with the author's repo as ground truth plus a
  byte-complete image to diff against, this is a bounded problem
- Everything else (R5 flash, on-device root, dev-deploy surface
  map) — done per notes 31-33
