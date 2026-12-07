# Windermere port — device tree and payload source (per ADR-0011)

windermere.dts — authored device tree for the BlackBerry Passport
(SQW100-1, board Windermere, SoC MSM8974AA-ES1.1).

Sourcing rule (ADR-0011 §3): every value cites its origin:
- [ML]    = mainline kernel qcom msm8974.dtsi (silicon truth; pin the
            exact kernel version when the DTB first compiles)
- [BB-*]  = BlackBerry's own files (board truth): board.tdf,
            hwinit2_qc8974.sh, startup.sh, acdb profiles, note 37
            eMMC map, note 38 IFS decode
- TODO(x) = unresolved; x names the probe that will settle it

No invented values. Unresolved nodes stay stubbed.
