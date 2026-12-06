# Session 27 (2026-12-06): R2 residual closed — permission-tail root-caused and retired

Branch: sessions/session-27-r2-permtail (worktree wt-session27-permtail),
after PR #35 merged. Host-only; disposable /tmp copies; zero device
contact.

## Executive summary (plain English)

We ran the experiment to close the one remaining question mark in the
flash-image pipeline rehearsal — the "permissions don't get applied"
wrinkle from the first rehearsal. The experiment turned into a
whodunit with a twist ending: the tool was innocent all along. The
patch recipe looks for its payload folder by a short name relative to
wherever you run the command from; our earlier rehearsal had renamed
that folder, so the recipe quietly placed nothing and then complained
it couldn't set permissions on files that didn't exist. Run it from
the right directory with the folder named right, and every single step
of the recipe — including the previously-failing permission fixes —
executes perfectly on the first try, and the resulting image passes
the integrity check.

That closes the pipeline gate entirely: every stage from taking the
official image apart, through applying the full root/SSH patch set,
to reassembling a flash-ready image, is now proven on our own
equipment. What remains before any actual flash decision is pinning
down a pristine copy of the official image (the one we rehearsed on
has a third party's single setup-bypass byte in it) and presenting you
the complete go/no-go package.

## What was done

1. Re-ran qnx6 script (one pass) with correctly-named patchdata at the
   cwd: full success, exit 0.
2. fsck clean; payload markers verified; autorun byte intact.
3. Root-caused session-24's errors to cwd-relative push resolution;
   retired candidate causes (a)-(c) from note 26.
4. Docs: note 27, notepad, this journal, README milestone.
