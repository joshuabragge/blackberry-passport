# Disclosure & Sanitization Policy (adopted 2026-11-29, PR #4 review H1)

This repo tells a research story in public. Details that are harmless
locally become permanently unrecoverable once published. Policy:

## What stays OUT of committed docs

1. **Home LAN topology**: full RFC1918 addresses are written as
   `192.168.1.x` in narrative docs. (Operational configs — runbook
   command lines with the live IP — are currently grandfathered;
   see audit clause below.)
2. **Hardware identifiers**: device USB serial truncated to first
   8 hex chars (`CF9A6956…`).
3. **Credentials**: no real credential, PIN, or password ever
   committed. Placeholder/example passwords must be visibly fake.
4. **Third-party contacts/handles** tied to exploitation channels
   (e.g. tool authors): refer by project name, not handle.

## Where operational specifics live

Live IPs, full serials, working passwords, and contact handles belong
in OUT-OF-REPO notes (owner's local store), not git. Runbook command
examples may use `x.x.x.x` or the sanitized form.

## History audit clause

Before this repo is publicized beyond its current audience, audit
full git history for the above categories (the grandfathered runbook
IPs are already flagged). Retrofitting later = history rewrites;
audit-first avoids them.

## Current known exposures (to fix at audit time)

- docs/runbooks/*: full `192.168.1.195` device IP in command lines
- session-2 journal: full USB serial once
- research note 05/06: t.me contact handle once
