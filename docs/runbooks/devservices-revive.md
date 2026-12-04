# Runbook: Post-reboot dev-services revive (4455-designed path)

Proven: session 5 (2026-11-28/29) and session 10 (2026-12-01). Use when the
Passport has rebooted and port 22 / 8000 refuse connections but 4455 answers.

Preconditions: device IP known (DHCP stable at 192.168.1.195 to date); device
password 1234; dev mode previously enabled; Mac link-local route available
(en7 169.254.99.99 per note 05) if USB networking is used; Wi-Fi works.

Steps:

1. Confirm reachability: `nc -z -G 3 192.168.1.195 4455` must succeed. If
   4455 is dead too, stop — this runbook does not apply (see note 05
   BootROM procedure instead).
2. `source tools/env.sh` (vendored dylibs for the patched binary).
3. Background the connect (it outlives short tool timeouts):

       cd tools/autoroot_v4
       (./bb10mt_aarch64_darwin_patched2 connect \
         -i 192.168.1.195 -p 1234 -k ~/.ssh/id_rsa.pub \
         > /tmp/bb10mt_connect_$(date +%s).log 2>&1 &)

4. Poll for up to 60 s: `nc -z 192.168.1.195 22 && nc -z 192.168.1.195 8000`.
   Expect both OPEN within ~30 s. 1337-1339 (Web Inspector) may stay closed;
   they are optional extras, not a failure signal.
5. Verify login: `python3 tools/ssh_key_login.py 192.168.1.195 devuser \
   ~/.ssh/id_rsa --cmd "id"` (expect devuser uid).
6. Proceed with session work.

Safety: the connect is the designed key-transfer + service-start function;
no novel writes. Single-device rule unaffected. Leave Wi-Fi Sharing and
USB MSC state notes in the session journal — MSC ON may suppress the SMB
listener (Q32 hypothesis, session 10).

**Session-14 addendum (2026-12-02): launching from AGENT TOOL CONTEXTS.**
The `nohup ... &` form above only survives when run from an interactive
terminal. Agent harnesses commonly kill the entire process group when a
tool call times out — the backgrounded connect dies with it (observed:
four consecutive "Successfully conne" mid-line deaths, ports 22/8000
never rising, while identical launches from a terminal worked in prior
sessions). Fix that worked first try: double-fork detach —

    python3 -c 'import os
    r=os.fork()
    if r==0:
        os.setsid()
        r2=os.fork()
        if r2==0:
            os.chdir("tools/autoroot_v4")
            fd=os.open("/tmp/bb10mt_connect.log",os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o644)
            os.dup2(fd,1);os.dup2(fd,2)
            os.execv("./bb10mt_aarch64_darwin_patched2",["./bb10mt_aarch64_darwin_patched2","connect","-i","192.168.1.195","-p","1234","-k",os.path.expanduser("~/.ssh/id_rsa.pub")])
        os._exit(0)
    os.waitpid(r,0)'

— the intermediate parent exits instantly, the grandchild lands in its
own session, and the connect outlives any single tool call. Poll 22/8000
in SEPARATE short tool calls afterwards; never inside the launch call.

Session-10 addendum (owner-confirmed): the 31 GB FAT32 "NO NAME" disk that
appears when USB MSC is ON IS the Passport's media card — if it mounts,
inspect it read-only first; expect occasional vanishing from the bus (note
06 regression). With MSC ON, expect SMB (445/139) to be unreachable even
with Wi-Fi Sharing ON — toggle MSC OFF before any SMB-dependent work.

Session-11 CONFIRMATION (2026-12-01): the Q32 discriminator fired positive
exactly as this addendum predicted — owner toggled MSC OFF, 445/139 went
OPEN within seconds, and the Samba banner was captured the same session
(Samba 3.0.37; see research note 11). Operational rule is now standing:
**SMB work requires MSC OFF.** Use impacket (bb_backup.py credential
pair in tools/bb_backup.py; password out-of-repo per sanitization policy) as the SMB client — raw hand-built
SMB1 NEGOTIATE packets receive zero bytes from this listener
(silent drop, sessions 10 and 11 both).
