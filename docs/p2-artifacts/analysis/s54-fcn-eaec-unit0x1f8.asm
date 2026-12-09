            ; CALL XREF from fcn.0000fd6c @ 0xfdcc(x)
/ 124: fcn.0000eaec (int32_t arg1);
| `- args(r0)
|           0x0000eaec      70b5           push {r4, r5, r6, lr}
|           0x0000eaee      8468           ldr r4, [r0, 8]             ; arg1
|           0x0000eaf0      0546           mov r5, r0                  ; arg1
|           0x0000eaf2      d4f80c21       ldr.w r2, [r4, 0x10c]
|           0x0000eaf6      d4f81001       ldr.w r0, [r4, 0x110]
|           0x0000eafa      0023           movs r3, 0
|           0x0000eafc      4ff43271       mov.w r1, 0x2c8
|           ; CODE XREF from fcn.0000eaec @ 0xeb0c(x)
|       .-> 0x0000eb00      01fb0346       mla r6, r1, r3, r4
|       :   0x0000eb04      0133           adds r3, 1
|       :   0x0000eb06      082b           cmp r3, 8
|       :   0x0000eb08      c6f8cc01       str.w r0, [r6, 0x1cc]
|       `=< 0x0000eb0c      f8d1           bne 0xeb00
|           0x0000eb0e      d4f8bc30       ldr.w r3, [r4, 0xbc]
|           0x0000eb12      c4f8f821       str.w r2, [r4, 0x1f8]
|           0x0000eb16      d907           lsls r1, r3, 0x1f
|           0x0000eb18      48bf           it mi
|           0x0000eb1a      d4f8d031       ldr.w r3, [r4, 0x1d0]
|           0x0000eb1e      1249           ldr r1, [0x0000eb68]        ; [0xeb68:4]=0x7f9d
|           0x0000eb20      44bf           itt mi
|           0x0000eb22      43f00103       orrmi r3, r3, 1
|           0x0000eb26      c4f8d031       str.w r3, [r4, 0x1d0]
|           0x0000eb2a      0023           movs r3, 0
|           0x0000eb2c      013a           subs r2, 1
|           0x0000eb2e      c4f8d431       str.w r3, [r4, 0x1d4]
|           0x0000eb32      c4f8f031       str.w r3, [r4, 0x1f0]
|           0x0000eb36      c4f8f421       str.w r2, [r4, 0x1f4]
|           0x0000eb3a      04f5ec70       add.w r0, r4, 0x1d8
|           0x0000eb3e      1422           movs r2, 0x14
|           0x0000eb40      7944           add r1, pc
|           0x0000eb42      f4f7f6ed       blx fcn.00003730
|           0x0000eb46      a38c           ldrh r3, [r4, 0x24]
|           0x0000eb48      012b           cmp r3, 1
|       ,=< 0x0000eb4a      0bd1           bne 0xeb64
|       |   0x0000eb4c      2069           ldr r0, [r4, 0x10]
|       |   0x0000eb4e      f8f72efd       bl fcn.000075ae
|       |   0x0000eb52      90f8b330       ldrb.w r3, [r0, 0xb3]
|       |   0x0000eb56      2846           mov r0, r5
|       |   0x0000eb58      23f00703       bic r3, r3, 7
|       |   0x0000eb5c      c4f8d431       str.w r3, [r4, 0x1d4]
|       |   0x0000eb60      fff766fc       bl fcn.0000e430
|       |   ; CODE XREF from fcn.0000eaec @ 0xeb4a(x)
|       `-> 0x0000eb64      0020           movs r0, 0
\           0x0000eb66      70bd           pop {r4, r5, r6, pc}
