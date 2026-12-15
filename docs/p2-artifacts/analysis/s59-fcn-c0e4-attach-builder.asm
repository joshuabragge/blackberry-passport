            ; CALL XREF from fcn.0000c7b0 @ 0xc7d4(x)
/ 260: fcn.0000c0e4 (int32_t arg1);
| `- args(r0) vars(2:sp[0x24..0x64])
|           0x0000c0e4      2de9f043       push.w {r4, r5, r6, r7, r8, sb, lr}
|           0x0000c0e8      3f4b           ldr r3, [0x0000c1e8]        ; [0xc1e8:4]=0xef10
|           0x0000c0ea      404a           ldr r2, [0x0000c1ec]        ; [0xc1ec:4]=0x24c
|           0x0000c0ec      7b44           add r3, pc
|           0x0000c0ee      9b58           ldr r3, [r3, r2]            ; 0x1b24c
|                                                                      ; reloc.__stack_chk_guard
|           ; DATA XREF from fcn.000096c4 @ 0x9728(r)
|           0x0000c0f0      b0f86660       ldrh.w r6, [r0, 0x66]       ; arg1
|           0x0000c0f4      1a68           ldr r2, [r3]
|           0x0000c0f6      93b0           sub sp, 0x4c
|           0x0000c0f8      16f48076       ands r6, r6, 0x100
|           0x0000c0fc      0546           mov r5, r0                  ; arg1
|           0x0000c0fe      1192           str r2, [var_44h]
|           0x0000c100      9946           mov sb, r3
|       ,=< 0x0000c102      66d0           beq 0xc1d2
|       |   0x0000c104      01ac           add r4, sp, 4
|       |   0x0000c106      2146           mov r1, r4
|       |   0x0000c108      fff7eafd       bl fcn.0000bce0
|       |   0x0000c10c      0646           mov r6, r0
|       |   0x0000c10e      0028           cmp r0, 0
|      ,==< 0x0000c110      5fd1           bne 0xc1d2
|      ||   0x0000c112      0346           mov r3, r0
|      ||   ; CODE XREF from fcn.0000c0e4 @ 0xc11e(x)
|     .---> 0x0000c114      e258           ldr r2, [r4, r3]
|     :||   0x0000c116      12ba           rev r2, r2
|     :||   0x0000c118      e250           str r2, [r4, r3]
|     :||   0x0000c11a      0433           adds r3, 4
|     :||   0x0000c11c      402b           cmp r3, 0x40                ; '@'
|     `===< 0x0000c11e      f9d1           bne 0xc114
|      ||   0x0000c120      2046           mov r0, r4
|      ||   0x0000c122      4ff40071       mov.w r1, 0x200
|      ||   0x0000c126      4ff4d672       mov.w r2, 0x1ac
|      ||   0x0000c12a      0423           movs r3, 4
|      ||   0x0000c12c      f8f7e8f8       bl fcn.00004300
|     ,===< 0x0000c130      98b3           cbz r0, 0xc19a
|     |||   0x0000c132      0123           movs r3, 1
|     |||   0x0000c134      0430           adds r0, 4
|     |||   0x0000c136      03fa00f0       lsl.w r0, r3, r0
|     |||   0x0000c13a      4ff40071       mov.w r1, 0x200
|     |||   0x0000c13e      1023           movs r3, 0x10
|     |||   0x0000c140      c5f8c000       str.w r0, [r5, 0xc0]
|     |||   0x0000c144      4ff4cc72       mov.w r2, 0x198
|     |||   0x0000c148      2046           mov r0, r4
|     |||   0x0000c14a      f8f7d9f8       bl fcn.00004300
|     |||   0x0000c14e      0223           movs r3, 2
|     |||   0x0000c150      0746           mov r7, r0
|     |||   0x0000c152      4ff40071       mov.w r1, 0x200
|     |||   0x0000c156      4ff4c872       mov.w r2, 0x190
|     |||   0x0000c15a      2046           mov r0, r4
|     |||   0x0000c15c      f8f7d0f8       bl fcn.00004300
|     |||   0x0000c160      0623           movs r3, 6
|     |||   0x0000c162      8046           mov r8, r0
|     |||   0x0000c164      4ff40071       mov.w r1, 0x200
|     |||   0x0000c168      2046           mov r0, r4
|     |||   0x0000c16a      4ff4c972       mov.w r2, 0x192
|     |||   0x0000c16e      f8f7c7f8       bl fcn.00004300
|     |||   0x0000c172      3b1c           adds r3, r7, 0
|     |||   0x0000c174      18bf           it ne
|     |||   0x0000c176      0123           movs r3, 1
|     |||   0x0000c178      0028           cmp r0, 0
|     |||   ; DATA XREF from fcn.00009660 @ 0x969e(r)
|     |||   0x0000c17a      0cbf           ite eq
|     |||   0x0000c17c      0023           movne r3, 0
|     |||   0x0000c17e      03f00103       and r3, r3, 1
|    ,====< 0x0000c182      53b1           cbz r3, 0xc19a
|    ||||   0x0000c184      4ff47a73       mov.w r3, 0x3e8
|    ||||   0x0000c188      5843           muls r0, r3, r0
|    ||||   0x0000c18a      03fb08f2       mul r2, r3, r8
|    ||||   0x0000c18e      b0fbf7f7       udiv r7, r0, r7
|    ||||   0x0000c192      c5f8cc20       str.w r2, [r5, 0xcc]
|    ||||   0x0000c196      c5f8c870       str.w r7, [r5, 0xc8]
|    ||||   ; CODE XREFS from fcn.0000c0e4 @ 0xc130(x), 0xc182(x)
|    ``---> 0x0000c19a      4ff40071       mov.w r1, 0x200
|      ||   0x0000c19e      4ff4c672       mov.w r2, 0x18c
|      ||   0x0000c1a2      0423           movs r3, 4
|      ||   0x0000c1a4      2046           mov r0, r4
|      ||   0x0000c1a6      f8f7abf8       bl fcn.00004300
|      ||   0x0000c1aa      4ff40071       mov.w r1, 0x200
|      ||   0x0000c1ae      4ff4dc72       mov.w r2, 0x1b8
|      ||   0x0000c1b2      0823           movs r3, 8
|      ||   0x0000c1b4      2046           mov r0, r4
|      ||   0x0000c1b6      f8f7a3f8       bl fcn.00004300
|      ||   0x0000c1ba      4ff40071       mov.w r1, 0x200
|      ||   0x0000c1be      c5f8b800       str.w r0, [r5, 0xb8]
|      ||   0x0000c1c2      4ff4c672       mov.w r2, 0x18c
