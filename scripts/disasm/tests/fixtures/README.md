# Test fixtures

Fixtures are INLINE in test_toolchain.py where small, and read from the
committed note-15 research artifacts (docs/research/) where large. The
canonical regression pairs are:

- pool 0x368da4 @ consumer 0x1dece -> 0x386c76 (.bss) — trap 7
- GT vuln/patched loop-tail shapes — from note15-gt-*-disasm files
- 0x2b5964 mixed verdict — from commit 851abd8's route-2 invocation

No binary blobs are committed here; test data is either text synthesized
from the committed research artifacts or byte-for-byte pinned structures.
