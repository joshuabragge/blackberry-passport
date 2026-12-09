            ; CODE XREF from fcn.0000d30c @ +0x1f4(x)
            ; CALL XREFS from fcn.0000e340 @ 0xdb16(x), 0xdb36(x)
/ 318: fcn.0000d938 (int32_t arg1, int32_t arg2, int32_t arg3, int32_t arg4, int32_t arg_0h);
| `- args(r0, r1, r2, r3, sp[0x6..0x6]) vars(17:sp[0x16..0x50])
|           0x0000d938      2de9f04f       push.w {r4, r5, r6, r7, r8, sb, sl, fp, lr}
|           0x0000d93c      9b46           mov fp, r3                  ; arg4
|           0x0000d93e      4f4b           ldr r3, [0x0000da7c]        ; [0xda7c:4]=0xd6b8
|           0x0000d940      1546           mov r5, r2                  ; arg3
|           ; DATA XREF from fcn.0000d6ac @ 0xd6b0(r)
|           0x0000d942      4f4a           ldr r2, [0x0000da80]        ; [0xda80:4]=0x24c
|           0x0000d944      7b44           add r3, pc
|           0x0000d946      9c58           ldr r4, [r3, r2]            ; 0x1b24c
|                                                                      ; reloc.__stack_chk_guard
|           0x0000d948      8bb0           sub sp, 0x2c
|           0x0000d94a      2368           ldr r3, [r4]
|           0x0000d94c      8246           mov sl, r0                  ; arg1
|           0x0000d94e      0f46           mov r7, r1                  ; arg2
|           0x0000d950      0993           str r3, [var_24h]
|           0x0000d952      f9f73afe       bl fcn.000075ca
|           0x0000d956      0594           str r4, [var_14h]
|           0x0000d958      0646           mov r6, r0
|           0x0000d95a      0028           cmp r0, 0
|       ,=< 0x0000d95c      7fd0           beq 0xda5e
|       |   0x0000d95e      4ff40070       mov.w r0, 0x200
|       |   0x0000d962      f6f753fb       bl sub.gpio_get_input
|       |   0x0000d966      0446           mov r4, r0
|      ,==< 0x0000d968      18b9           cbnz r0, 0xd972
|      ||   0x0000d96a      3046           mov r0, r6
|      ||   0x0000d96c      f9f756fe       bl fcn.0000761c
|      ||   ; CODE XREF from fcn.0000d30c @ +0x1e8(x)
|     ,===< 0x0000d970      75e0           b 0xda5e
|     |||   ; CODE XREF from fcn.0000d938 @ 0xd968(x)
|     |`--> 0x0000d972      4ff40078       mov.w r8, 0x200
|     | |   0x0000d976      0021           movs r1, 0
|     | |   0x0000d978      4246           mov r2, r8
|     | |   0x0000d97a      f5f74eef       blx fcn.00003818
|     | |   0x0000d97e      2b0a           lsrs r3, r5, 8
|     | |   0x0000d980      2571           strb r5, [r4, 4]
|     | |   0x0000d982      6371           strb r3, [r4, 5]
|     | |   0x0000d984      2b0c           lsrs r3, r5, 0x10
|     | |   0x0000d986      2d0e           lsrs r5, r5, 0x18
|     | |   0x0000d988      2770           strb r7, [r4]
|     | |   0x0000d98a      a371           strb r3, [r4, 6]
|     | |   0x0000d98c      e571           strb r5, [r4, 7]
|     | |   0x0000d98e      0df12809       add.w sb, sp, 0x28
|     | |   0x0000d992      4ff4a871       mov.w r1, 0x150
|     | |   0x0000d996      3822           movs r2, 0x38               ; '8'
|     | |   0x0000d998      0023           movs r3, 0
|     | |   0x0000d99a      0127           movs r7, 1
|     | |   0x0000d99c      3046           mov r0, r6
|     | |   0x0000d99e      0025           movs r5, 0
|     | |   0x0000d9a0      49f80c4d       str r4, [sb, -0xc]!
|     | |   0x0000d9a4      cdf82080       str.w r8, [var_20h]
|     | |   0x0000d9a8      f9f75ffe       bl fcn.0000766a
|     | |   0x0000d9ac      4ff40061       mov.w r1, 0x800
|     | |   0x0000d9b0      3a46           mov r2, r7
|     | |   0x0000d9b2      4346           mov r3, r8
|     | |   0x0000d9b4      3046           mov r0, r6
|     | |   0x0000d9b6      0295           str r5, [var_8h]
|     | |   0x0000d9b8      cdf80090       str.w sb, [sp]
|     | |   0x0000d9bc      0197           str r7, [var_4h]
|     | |   0x0000d9be      f9f759fe       bl fcn.00007674
|     | |   0x0000d9c2      2a46           mov r2, r5
|     | |   0x0000d9c4      5046           mov r0, sl
|     | |   0x0000d9c6      3146           mov r1, r6
|     | |   0x0000d9c8      4ff47a73       mov.w r3, 0x3e8
|     | |   0x0000d9cc      0095           str r5, [sp]
|     | |   0x0000d9ce      f9f75ffe       bl fcn.00007690
|     | |   0x0000d9d2      0546           mov r5, r0
|     | |   0x0000d9d4      0028           cmp r0, 0
|     |,==< 0x0000d9d6      2ad1           bne 0xda2e
|     |||   0x0000d9d8      4ff4a871       mov.w r1, 0x150
|     |||   0x0000d9dc      3822           movs r2, 0x38               ; '8'
|     |||   0x0000d9de      3b46           mov r3, r7
|     |||   0x0000d9e0      3046           mov r0, r6
|     |||   0x0000d9e2      f9f742fe       bl fcn.0000766a
|     |||   0x0000d9e6      4ff48061       mov.w r1, 0x400
|     |||   0x0000d9ea      3a46           mov r2, r7
|     |||   0x0000d9ec      4346           mov r3, r8
|     |||   0x0000d9ee      3046           mov r0, r6
|     |||   ; CODE XREF from fcn.0000d938 @ +0x144(x)
|     |||   0x0000d9f0      0295           str r5, [var_8h_2]
|     |||   0x0000d9f2      cdf80090       str.w sb, [sp]
|     |||   0x0000d9f6      0197           str r7, [var_28h]
|     |||   0x0000d9f8      f9f73cfe       bl fcn.00007674
|     |||   0x0000d9fc      2a46           mov r2, r5
|     |||   0x0000d9fe      5046           mov r0, sl
|     |||   0x0000da00      3146           mov r1, r6
|     |||   0x0000da02      4ff47a73       mov.w r3, 0x3e8
|     |||   0x0000da06      0095           str r5, [sp]
|     |||   0x0000da08      f9f742fe       bl fcn.00007690
|     |||   0x0000da0c      0546           mov r5, r0
|    ,====< 0x0000da0e      40b9           cbnz r0, 0xda22
|    ||||   0x0000da10      e378           ldrb r3, [r4, 3]
|    ||||   0x0000da12      a02b           cmp r3, 0xa0
|   ,=====< 0x0000da14      19d1           bne 0xda4a
|   |||||   0x0000da16      5846           mov r0, fp
|   |||||   0x0000da18      2146           mov r1, r4
|   |||||   0x0000da1a      4246           mov r2, r8
|   |||||   0x0000da1c      f5f7daed       blx fcn.000035d4
|  ,======< 0x0000da20      14e0           b 0xda4c
|  ||||||   ; CODE XREF from fcn.0000d938 @ 0xda0e(x)
|  ||`----> 0x0000da22      184b           ldr r3, [0x0000da84]        ; [0xda84:4]=0x8d8f
|  || |||   0x0000da24      7b44           add r3, pc
|  || |||   0x0000da26      0093           str r3, [sp]
|  || |||   0x0000da28      174b           ldr r3, [0x0000da88]        ; [0xda88:4]=0x8c1e
|  || |||   0x0000da2a      7b44           add r3, pc
|  ||,====< 0x0000da2c      04e0           b 0xda38
|  ||||||   ; CODE XREF from fcn.0000d938 @ 0xd9d6(x)
|  ||||`--> 0x0000da2e      174b           ldr r3, [0x0000da8c]        ; [0xda8c:4]=0x8d83
|  |||| |   0x0000da30      7b44           add r3, pc
|  |||| |   0x0000da32      0093           str r3, [sp]
|  |||| |   0x0000da34      164b           ldr r3, [0x0000da90]        ; [0xda90:4]=0x8c12
|  |||| |   0x0000da36      7b44           add r3, pc
|  |||| |   ; CODE XREF from fcn.0000d938 @ 0xda2c(x)
|  ||`----> 0x0000da38      4e33           adds r3, 0x4e
|  || | |   0x0000da3a      0193           str r3, [var_28h]
|  || | |   0x0000da3c      0221           movs r1, 2
|  || | |   0x0000da3e      3a46           mov r2, r7
|  || | |   ; DATA XREF from fcn.0000d5b4 @ 0xd5b8(r)
|  || | |   0x0000da40      3b46           mov r3, r7
|  || | |   0x0000da42      0d48           ldr r0, [0x0000da78]        ; [0xda78:4]=0x70800013
|  || | |   0x0000da44      f5f7eeee       blx fcn.00003824
|  || |,==< 0x0000da48      00e0           b 0xda4c
|  || |||   ; CODE XREF from fcn.0000d938 @ 0xda14(x)
|  |`-----> 0x0000da4a      0525           movs r5, 5
|  |  |||   ; CODE XREFS from fcn.0000d938 @ 0xda20(x), 0xda48(x)
|  `---`--> 0x0000da4c      2046           mov r0, r4
|     | |   0x0000da4e      4ff40071       mov.w r1, 0x200
|     | |   0x0000da52      f6f7e0fa       bl fcn.00004016
|     | |   0x0000da56      3046           mov r0, r6
|     | |   0x0000da58      f9f7e0fd       bl fcn.0000761c
|     |,==< 0x0000da5c      00e0           b 0xda60
|     |||   ; CODE XREFS from fcn.0000d938 @ 0xd95c(x), 0xd970(x)
|     `-`-> 0x0000da5e      0c25           movs r5, 0xc
|      |    ; CODE XREF from fcn.0000d938 @ 0xda5c(x)
|      `--> 0x0000da60      0599           ldr r1, [var_14h]
|           0x0000da62      099a           ldr r2, [var_24h]
|           0x0000da64      0b68           ldr r3, [r1]
|           0x0000da66      2846           mov r0, r5
|           0x0000da68      9a42           cmp r2, r3
|       ,=< 0x0000da6a      01d0           beq 0xda70
|       |   0x0000da6c      f5f7faed       blx fcn.00003664
|       |   ; CODE XREF from fcn.0000d30c @ +0x1dc(x)
|       |   ; CODE XREF from fcn.0000d938 @ 0xda6a(x)
|       `-> 0x0000da70      0bb0           add sp, 0x2c
\           0x0000da72      bde8f08f       pop.w {r4, r5, r6, r7, r8, sb, sl, fp, pc}
