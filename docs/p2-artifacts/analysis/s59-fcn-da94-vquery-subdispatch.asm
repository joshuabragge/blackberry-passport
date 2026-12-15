|           ; CODE XREF from fcn.0000e340 @ 0xe39a(x)
|           0x0000da94      2de9f04f       push.w {r4, r5, r6, r7, r8, sb, sl, fp, lr}
|           0x0000da98      864b           ldr r3, [0x0000dcb4]        ; [0xdcb4:4]=0xd55a
|           0x0000da9a      adf50f7d       sub.w sp, sp, 0x23c
|           0x0000da9e      864a           ldr r2, [0x0000dcb8]        ; [0xdcb8:4]=0x24c
|           0x0000daa0      0991           str r1, [var_24h]           ; arg2
|           0x0000daa2      7b44           add r3, pc
|           0x0000daa4      9f58           ldr r7, [r3, r2]            ; 0x1b24c
|                                                                      ; reloc.__stack_chk_guard
|           0x0000daa6      0c6b           ldr r4, [r1, 0x30]          ; arg2
|           0x0000daa8      8668           ldr r6, [r0, 8]             ; arg1
|           0x0000daaa      3b68           ldr r3, [r7]
|           0x0000daac      0021           movs r1, 0
|           0x0000daae      4ff40072       mov.w r2, 0x200
|           0x0000dab2      2046           mov r0, r4
|           0x0000dab4      8d93           str r3, [var_234h]
|           0x0000dab6      f5f7b0ee       blx fcn.00003818
|           0x0000daba      3069           ldr r0, [r6, 0x10]
|           0x0000dabc      d6f8d411       ldr.w r1, [r6, 0x1d4]
|           0x0000dac0      f9f71afe       bl fcn.000076f8
|           0x0000dac4      0b97           str r7, [var_2ch]
|           0x0000dac6      0546           mov r5, r0
|       ,=< 0x0000dac8      68b1           cbz r0, 0xdae6
|       |   0x0000daca      7c4b           ldr r3, [0x0000dcbc]        ; [0xdcbc:4]=0x8cc6
|       |   0x0000dacc      0122           movs r2, 1
|       |   0x0000dace      7b44           add r3, pc
|       |   0x0000dad0      0093           str r3, [sp]                ; 0x178000
|       |                                                              ; r13
|       |   0x0000dad2      7b4b           ldr r3, [0x0000dcc0]        ; [0xdcc0:4]=0x8b72
|       |   0x0000dad4      0221           movs r1, 2
|       |   0x0000dad6      7b44           add r3, pc
|       |   0x0000dad8      5e33           adds r3, 0x5e
|       |   0x0000dada      0193           str r3, [var_4h]
|       |   0x0000dadc      7248           ldr r0, [0x0000dca8]        ; [0xdca8:4]=0x70800013
|       |   0x0000dade      1346           mov r3, r2
|       |   0x0000dae0      f5f7a0ee       blx fcn.00003824
|       |   ; CODE XREF from fcn.0000d30c @ +0x1d8(x)
|      ,==< 0x0000dae4      68e3           b 0xe1b8
|      ||   ; CODE XREF from fcn.0000e340 @ 0xdac8(x)
|      |`-> 0x0000dae6      d6f8b830       ldr.w r3, [r6, 0xb8]
|      |    0x0000daea      012b           cmp r3, 1
|      |,=< 0x0000daec      40f06483       bne.w 0xe1b8
|      ||   0x0000daf0      d6f8c030       ldr.w r3, [r6, 0xc0]
|      ||   0x0000daf4      112b           cmp r3, 0x11
|      ||   0x0000daf6      2360           str r3, [r4]
|     ,===< 0x0000daf8      09d0           beq 0xdb0e
|    ,====< 0x0000dafa      01d8           bhi 0xdb00
|    ||||   0x0000dafc      022b           cmp r3, 2
|   ,=====< 0x0000dafe      03e0           b 0xdb08
|   |||||   ; CODE XREF from fcn.0000e340 @ 0xdafa(x)
|   |`----> 0x0000db00      152b           cmp r3, 0x15
|   |,====< 0x0000db02      00f0df80       beq.w 0xdcc4
|   |||||   0x0000db06      452b           cmp r3, 0x45                ; 'E'
|   |||||   ; CODE XREF from fcn.0000e340 @ 0xdafe(x)
|  ,`-----> 0x0000db08      40f05683       bne.w 0xe1b8
|  |,=====< 0x0000db0c      b6e0           b 0xdc7c
|  ||||||   ; CODE XREF from fcn.0000e340 @ 0xdaf8(x)
|  |||`---> 0x0000db0e      3069           ldr r0, [r6, 0x10]
|  ||| ||   0x0000db10      0521           movs r1, 5
|  ||| ||   0x0000db12      664a           ldr r2, [0x0000dcac]        ; [0xdcac:4]=0x175063
|  ||| ||   0x0000db14      0dab           add r3, sp, 0x34
|  ||| ||   0x0000db16      fff70fff       bl fcn.0000d938
|  |||,===< 0x0000db1a      40b9           cbnz r0, 0xdb2e
|  ||||||   0x0000db1c      9df83830       ldrb.w r3, [var_38h_2]
|  ||||||   0x0000db20      6360           str r3, [r4, 4]
|  ||||||   0x0000db22      9df83930       ldrb.w r3, [var_38h_2]
|  ||||||   0x0000db26      a360           str r3, [r4, 8]
|  ||||||   0x0000db28      9df83a30       ldrb.w r3, [var_38h_2]
|  ||||||   0x0000db2c      e360           str r3, [r4, 0xc]
|  ||||||   ; CODE XREF from fcn.0000e340 @ 0xdb1a(x)
|  |||`---> 0x0000db2e      3069           ldr r0, [r6, 0x10]
|  ||| ||   0x0000db30      0721           movs r1, 7
|  ||| ||   0x0000db32      5f4a           ldr r2, [0x0000dcb0]        ; [0xdcb0:4]=0xe0662d6e
|  ||| ||   0x0000db34      0dab           add r3, sp, 0x34
|  ||| ||   0x0000db36      fff7fffe       bl fcn.0000d938
|  ||| ||   0x0000db3a      0546           mov r5, r0
|  ||| ||   0x0000db3c      0028           cmp r0, 0
|  |||,===< 0x0000db3e      40f03b83       bne.w 0xe1b8
|  ||||||   0x0000db42      9df84030       ldrb.w r3, [var_40h]
|  ||||||   0x0000db46      9df84130       ldrb.w r3, [var_40h]
|  ||||||   0x0000db4a      9df84230       ldrb.w r3, [var_40h]
|  ||||||   0x0000db4e      9df84320       ldrb.w r2, [var_40h]
|  ||||||   0x0000db52      9df84030       ldrb.w r3, [var_40h]
|  ||||||   0x0000db56      9df84130       ldrb.w r3, [var_40h]
|  ||||||   0x0000db5a      9df84200       ldrb.w r0, [var_40h]
|  ||||||   0x0000db5e      9df84330       ldrb.w r3, [var_40h]
|  ||||||   0x0000db62      9df84030       ldrb.w r3, [var_40h]
|  ||||||   0x0000db66      9df84130       ldrb.w r3, [var_40h]
|  ||||||   0x0000db6a      9df84210       ldrb.w r1, [var_40h]
|  ||||||   0x0000db6e      1b04           lsls r3, r3, 0x10
|  ||||||   0x0000db70      9df84310       ldrb.w r1, [var_40h]
|  ||||||   0x0000db74      9df84010       ldrb.w r1, [var_40h]
|  ||||||   0x0000db78      43ea0023       orr.w r3, r3, r0, lsl 8
|  ||||||   0x0000db7c      43ea0163       orr.w r3, r3, r1, lsl 24
|  ||||||   0x0000db80      1343           orrs r3, r2
|  ||||||   0x0000db82      9df84160       ldrb.w r6, [var_40h]
|  ||||||   0x0000db86      a361           str r3, [r4, 0x18]
|  ||||||   0x0000db88      9df84260       ldrb.w r6, [var_40h]
|  ||||||   0x0000db8c      9df84360       ldrb.w r6, [var_40h]
|  ||||||   0x0000db90      9df84430       ldrb.w r3, [var_44h]
|  ||||||   0x0000db94      9df84530       ldrb.w r3, [var_44h]
|  ||||||   0x0000db98      9df84630       ldrb.w r3, [var_44h]
|  ||||||   0x0000db9c      9df84720       ldrb.w r2, [var_44h]
|  ||||||   0x0000dba0      9df84430       ldrb.w r3, [var_44h]
|  ||||||   0x0000dba4      9df84530       ldrb.w r3, [var_44h]
|  ||||||   0x0000dba8      9df84600       ldrb.w r0, [var_44h]
|  ||||||   0x0000dbac      9df84730       ldrb.w r3, [var_44h]
|  ||||||   0x0000dbb0      9df84430       ldrb.w r3, [var_44h]
|  ||||||   0x0000dbb4      9df84530       ldrb.w r3, [var_44h]
|  ||||||   0x0000dbb8      9df84610       ldrb.w r1, [var_44h]
|  ||||||   0x0000dbbc      1b04           lsls r3, r3, 0x10
|  ||||||   0x0000dbbe      9df84710       ldrb.w r1, [var_44h]
|  ||||||   0x0000dbc2      9df84410       ldrb.w r1, [var_44h]
|  ||||||   0x0000dbc6      43ea0023       orr.w r3, r3, r0, lsl 8
|  ||||||   0x0000dbca      43ea0163       orr.w r3, r3, r1, lsl 24
|  ||||||   0x0000dbce      1343           orrs r3, r2
|  ||||||   0x0000dbd0      9df84560       ldrb.w r6, [var_44h]
|  ||||||   0x0000dbd4      9df84660       ldrb.w r6, [var_44h]
|  ||||||   0x0000dbd8      9df84760       ldrb.w r6, [var_44h]
|  ||||||   0x0000dbdc      e361           str r3, [r4, 0x1c]
|  ||||||   0x0000dbde      9df83830       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbe2      9df83930       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbe6      9df83a30       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbea      9df83b20       ldrb.w r2, [var_38h]
|  ||||||   0x0000dbee      9df83830       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbf2      9df83930       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbf6      9df83a00       ldrb.w r0, [var_38h]
|  ||||||   0x0000dbfa      9df83b30       ldrb.w r3, [var_38h]
|  ||||||   0x0000dbfe      9df83830       ldrb.w r3, [var_38h]
|  ||||||   0x0000dc02      9df83930       ldrb.w r3, [var_38h]
|  ||||||   0x0000dc06      9df83a10       ldrb.w r1, [var_38h]
|  ||||||   0x0000dc0a      1b04           lsls r3, r3, 0x10
|  ||||||   0x0000dc0c      9df83b10       ldrb.w r1, [var_38h]
|  ||||||   0x0000dc10      9df83810       ldrb.w r1, [var_38h]
|  ||||||   0x0000dc14      43ea0023       orr.w r3, r3, r0, lsl 8
|  ||||||   0x0000dc18      43ea0163       orr.w r3, r3, r1, lsl 24
|  ||||||   0x0000dc1c      1343           orrs r3, r2
|  ||||||   0x0000dc1e      9df83960       ldrb.w r6, [var_38h]
|  ||||||   0x0000dc22      2361           str r3, [r4, 0x10]
|  ||||||   0x0000dc24      9df83a60       ldrb.w r6, [var_38h]
|  ||||||   0x0000dc28      9df83b60       ldrb.w r6, [var_38h]
|  ||||||   0x0000dc2c      9df83c30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc30      9df83d30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc34      9df83e30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc38      9df83f20       ldrb.w r2, [var_3ch]
|  ||||||   0x0000dc3c      9df83c30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc40      9df83d30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc44      9df83e00       ldrb.w r0, [var_3ch]
|  ||||||   0x0000dc48      9df83f30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc4c      9df83c30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc50      9df83d30       ldrb.w r3, [var_3ch]
|  ||||||   0x0000dc54      9df83e10       ldrb.w r1, [var_3ch]
|  ||||||   0x0000dc58      1b04           lsls r3, r3, 0x10
|  ||||||   0x0000dc5a      9df83f10       ldrb.w r1, [var_3ch]
|  ||||||   0x0000dc5e      9df83c10       ldrb.w r1, [var_3ch]
|  ||||||   0x0000dc62      43ea0023       orr.w r3, r3, r0, lsl 8
|  ||||||   0x0000dc66      43ea0163       orr.w r3, r3, r1, lsl 24
|  ||||||   0x0000dc6a      1343           orrs r3, r2
|  ||||||   0x0000dc6c      9df83d60       ldrb.w r6, [var_3ch]
|  ||||||   0x0000dc70      9df83e60       ldrb.w r6, [var_3ch]
|  ||||||   0x0000dc74      9df83f60       ldrb.w r6, [var_3ch]
|  ||||||   0x0000dc78      6361           str r3, [r4, 0x14]
|  ||||||   0x0000dc7a      9de2           b 0xe1b8
|  ||||||   ; CODE XREF from fcn.0000e340 @ 0xdb0c(x)
|  |`-----> 0x0000dc7c      3069           ldr r0, [r6, 0x10]
|  | ||||   0x0000dc7e      0da9           add r1, sp, 0x34
|  | ||||   0x0000dc80      f9f7befd       bl fcn.00007800
|  | ||||   0x0000dc84      0546           mov r5, r0
|  | ||||   0x0000dc86      0028           cmp r0, 0
|  | ||||   0x0000dc88      40f09682       bne.w 0xe1b8
|  | ||||   0x0000dc8c      9df89430       ldrb.w r3, [var_84h]
|  | ||||   0x0000dc90      2371           strb r3, [r4, 4]
|  | ||||   0x0000dc92      9df88b30       ldrb.w r3, [var_78h]
|  | ||||   0x0000dc96      6371           strb r3, [r4, 5]
|  | ||||   0x0000dc98      9df88c30       ldrb.w r3, [var_7ch]
|  | ||||   0x0000dc9c      a371           strb r3, [r4, 6]
|  | ||||   0x0000dc9e      9df89230       ldrb.w r3, [var_80h]
|  | ||||   0x0000dca2      e371           strb r3, [r4, 7]
|  | ||||   0x0000dca4      88e2           b 0xe1b8
   | ||||   0x0000dca6      00bf           nop
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xdadc(r)
   | ||||   0x0000dca8      1300           movs r3, r2
   | ||||   0x0000dcaa      8070           strb r0, [r0, 2]
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xdb12(r)
   | ||||   0x0000dcac      6350           str r3, [r4, r1]
   | ||||   0x0000dcae      1700           movs r7, r2
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xdb32(r)
   | ||||   0x0000dcb0      6e2d           cmp r5, 0x6e                ; 'n'
   | ||||   0x0000dcb2      66e0           b 0xdd82                    ; fcn.0000e340-0x5be
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xda98(r)
   | ||||   0x0000dcb4      5ad5           bpl 0xdd6c                  ; fcn.0000e340-0x5d4
   | ||||   0x0000dcb6      0000           movs r0, r0
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xda9e(r)
   | ||||   0x0000dcb8      4c02           lsls r4, r1, 9
   | ||||   0x0000dcba      0000           movs r0, r0
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xdaca(r)
   | ||||   0x0000dcbc      c68c           ldrh r6, [r0, 0x26]
   | ||||   0x0000dcbe      0000           movs r0, r0
   | ||||   ; DATA XREF from fcn.0000e340 @ 0xdad2(r)
   | ||||   0x0000dcc0      728b           ldrh r2, [r6, 0x1a]
   | ||||   0x0000dcc2      0000           movs r0, r0
|  | ||||   ; CODE XREF from fcn.0000e340 @ 0xdb02(x)
|  | `----> 0x0000dcc4      3069           ldr r0, [r6, 0x10]
|  |  |||   0x0000dcc6      0da9           add r1, sp, 0x34
|  |  |||   0x0000dcc8      fff774fc       bl fcn.0000d5b4
|  |  |||   0x0000dccc      0546           mov r5, r0
|  |  |||   0x0000dcce      0028           cmp r0, 0
|  |  |||   0x0000dcd0      40f07282       bne.w 0xe1b8
|  |  |||   0x0000dcd4      9df84410       ldrb.w r1, [var_44h_2]
|  |  |||   0x0000dcd8      9df84500       ldrb.w r0, [var_44h_2]
|  |  |||   0x0000dcdc      9df84630       ldrb.w r3, [var_44h_2]
|  |  |||   0x0000dce0      9df84720       ldrb.w r2, [var_44h_2]
|  |  |||   0x0000dce4      1b04           lsls r3, r3, 0x10
|  |  |||   0x0000dce6      43ea0023       orr.w r3, r3, r0, lsl 8
|  |  |||   0x0000dcea      0b43           orrs r3, r1
|  |  |||   0x0000dcec      43ea0263       orr.w r3, r3, r2, lsl 24
|  |  |||   0x0000dcf0      9df85010       ldrb.w r1, [var_50h]
|  |  |||   0x0000dcf4      0693           str r3, [var_18h]
