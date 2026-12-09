/ 260: fcn.0000fe7c ();
| afv: vars(8:sp[0x1c..0x78])
|           0x0000fe7c      f0b5           push {r4, r5, r6, r7, lr}
|           0x0000fe7e      404b           ldr r3, [0x0000ff80]        ; [0xff80:4]=0xb17a
|           0x0000fe80      404a           ldr r2, [0x0000ff84]        ; [0xff84:4]=0x24c
|           0x0000fe82      7b44           add r3, pc
|           0x0000fe84      9e58           ldr r6, [r3, r2]
|           0x0000fe86      9db0           sub sp, 0x74
|           0x0000fe88      3368           ldr r3, [r6]
|           0x0000fe8a      3f4c           ldr r4, [0x0000ff88]        ; [0xff88:4]=0xb7b4
|           0x0000fe8c      1b93           str r3, [var_6ch]
|           0x0000fe8e      3f4b           ldr r3, [0x0000ff8c]        ; [0xff8c:4]=0xb642
|           0x0000fe90      7c44           add r4, pc
|           0x0000fe92      7b44           add r3, pc
|           0x0000fe94      0fcb           ldm r3, {r0, r1, r2, r3}
|           0x0000fe96      8de80f00       stm.w sp, {r0, r1, r2, r3}
|           0x0000fe9a      0021           movs r1, 0
|           0x0000fe9c      5c22           movs r2, 0x5c               ; '\\'
|           0x0000fe9e      04a8           add r0, sp, 0x10
|           ; DATA XREF from fcn.00004ec4 @ 0x511e(r)
|           0x0000fea0      f3f7baec       blx fcn.00003818
|           0x0000fea4      a369           ldr r3, [r4, 0x18]
|           0x0000fea6      0baf           add r7, sp, 0x2c
|           0x0000fea8      0793           str r3, [var_1ch]
|           ; DATA XREF from fcn.00004ec4 @ 0x513c(r)
|           0x0000feaa      e369           ldr r3, [r4, 0x1c]
|           0x0000feac      6d46           mov r5, sp
|           0x0000feae      0893           str r3, [var_20h]
|           0x0000feb0      9de80f00       ldm.w sp, {r0, r1, r2, r3}
|           0x0000feb4      87e80f00       stm.w r7, {r0, r1, r2, r3}
|           0x0000feb8      354b           ldr r3, [0x0000ff90]        ; [0xff90:4]=223
|           0x0000feba      04f12001       add.w r1, r4, 0x20
|           0x0000febe      7b44           add r3, pc
|           0x0000fec0      0c93           str r3, [var_30h]
|           0x0000fec2      4ff6ff73       movw r3, 0xffff
|           0x0000fec6      adf82430       strh.w r3, [var_24h]
|           0x0000feca      adf82630       strh.w r3, [var_24h]
|           0x0000fece      adf82830       strh.w r3, [var_28h]
|           0x0000fed2      adf82a30       strh.w r3, [var_28h]
|           0x0000fed6      a368           ldr r3, [r4, 8]
|           0x0000fed8      04a8           add r0, sp, 0x10
|           0x0000feda      43f00203       orr r3, r3, 2
|           ; DATA XREF from fcn.00004ec4 @ 0x5086(r)
|           0x0000fede      a360           str r3, [r4, 8]
|           0x0000fee0      f7f7c6fe       bl fcn.00007c70
|           ; DATA XREF from fcn.00004ec4 @ 0x4fca(r)
|           0x0000fee4      0028           cmp r0, 0
|           ; DATA XREF from fcn.00004ec4 @ 0x4fac(r)
|       ,=< 0x0000fee6      42d1           bne 0xff6e
|       |   ; DATA XREFS from fcn.00004ec4 @ 0x4f88(r), 0x4fe8(r)
|       |   0x0000fee8      a368           ldr r3, [r4, 8]
|       |   0x0000feea      d907           lsls r1, r3, 0x1f
|      ,==< 0x0000feec      1dd5           bpl 0xff2a
|      ||   ; DATA XREF from fcn.00004ec4 @ 0x500c(r)
|      ||   0x0000feee      43f00203       orr r3, r3, 2
|      ||   0x0000fef2      a360           str r3, [r4, 8]
|      ||   0x0000fef4      2468           ldr r4, [r4]
|      ||   0x0000fef6      0546           mov r5, r0
|     ,===< 0x0000fef8      24b9           cbnz r4, 0xff04
|     |||   ; CODE XREF from fcn.0000fe7c @ 0xff26(x)
|    .----> 0x0000fefa      fef74dfc       bl fcn.0000e798
|    :|||   0x0000fefe      0446           mov r4, r0
|    :|||   ; DATA XREFS from fcn.000111b0 @ 0xf7ce(r), 0xf970(r)
|    :|||   0x0000ff00      0028           cmp r0, 0
|   ,=====< 0x0000ff02      28d0           beq 0xff56
|   |:|||   ; CODE XREF from fcn.0000fe7c @ 0xfef8(x)
|   |:`---> 0x0000ff04      a268           ldr r2, [r4, 8]
|   |: ||   0x0000ff06      0023           movs r3, 0
|   |: ||   0x0000ff08      9361           str r3, [r2, 0x18]
|   |: ||   0x0000ff0a      224b           ldr r3, [0x0000ff94]        ; [0xff94:4]=0xb736
|   |: ||   0x0000ff0c      5561           str r5, [r2, 0x14]
|   |: ||   0x0000ff0e      7b44           add r3, pc
|   |: ||   ; DATA XREF from fcn.00004ec4 @ 0x4ef0(r)
|   |: ||   0x0000ff10      1432           adds r2, 0x14
|   |: ||   0x0000ff12      2046           mov r0, r4
|   |: ||   0x0000ff14      196a           ldr r1, [r3, 0x20]
|   |: ||   0x0000ff16      fff729ff       bl fcn.0000fd6c
|   |: ||   ; DATA XREF from fcn.00004ec4 @ 0x4ede(r)
|   |:,===< 0x0000ff1a      10b1           cbz r0, 0xff22
|   |:|||   0x0000ff1c      2046           mov r0, r4
|   |:|||   0x0000ff1e      fef781ff       bl fcn.0000ee24
|   |:|||   ; CODE XREF from fcn.0000fe7c @ 0xff1a(x)
|   |:`---> 0x0000ff22      0135           adds r5, 1
|   |: ||   0x0000ff24      0a2d           cmp r5, 0xa
|   |`====< 0x0000ff26      e8d1           bne 0xfefa
|   | ,===< 0x0000ff28      15e0           b 0xff56
|   | |||   ; CODE XREF from fcn.0000fe7c @ 0xfeec(x)
|   | |`--> 0x0000ff2a      1b4d           ldr r5, [0x0000ff98]        ; [0xff98:4]=0xb716
|   | | |   0x0000ff2c      2468           ldr r4, [r4]
|   | | |   0x0000ff2e      7d44           add r5, pc
|   | |,==< 0x0000ff30      0fe0           b 0xff52
|   | |||   ; CODE XREF from fcn.0000fe7c @ 0xff54(x)
|   |.----> 0x0000ff32      a268           ldr r2, [r4, 8]
|   |:|||   ; DATA XREF from fcn.00004bdc @ 0x4c4a(r)
|   |:|||   0x0000ff34      a369           ldr r3, [r4, 0x18]
|   |:|||   0x0000ff36      2768           ldr r7, [r4]
|   |:|||   0x0000ff38      1384           strh r3, [r2, 0x20]
|   |:|||   0x0000ff3a      1b0c           lsrs r3, r3, 0x10
|   |:|||   0x0000ff3c      5384           strh r3, [r2, 0x22]
|   |:|||   0x0000ff3e      2046           mov r0, r4
|   |:|||   0x0000ff40      1432           adds r2, 0x14
|   |:|||   0x0000ff42      296a           ldr r1, [r5, 0x20]
|   |:|||   0x0000ff44      fff712ff       bl fcn.0000fd6c
|  ,======< 0x0000ff48      10b1           cbz r0, 0xff50
|  ||:|||   0x0000ff4a      2046           mov r0, r4
|  ||:|||   0x0000ff4c      fef76aff       bl fcn.0000ee24
|  ||:|||   ; CODE XREF from fcn.0000fe7c @ 0xff48(x)
|  `------> 0x0000ff50      3c46           mov r4, r7
|   |:|||   ; CODE XREF from fcn.0000fe7c @ 0xff30(x)
|   |:|`--> 0x0000ff52      002c           cmp r4, 0
|   |`====< 0x0000ff54      edd1           bne 0xff32
|   | | |   ; CODE XREFS from fcn.0000fe7c @ 0xff02(x), 0xff28(x)
|   `-`---> 0x0000ff56      114b           ldr r3, [0x0000ff9c]        ; [0xff9c:4]=0xb6ea
|       |   0x0000ff58      0121           movs r1, 1
|       |   0x0000ff5a      7b44           add r3, pc
|       |   0x0000ff5c      9a68           ldr r2, [r3, 8]
|       |   0x0000ff5e      186a           ldr r0, [r3, 0x20]
|       |   0x0000ff60      22f00202       bic r2, r2, 2
|       |   0x0000ff64      9a60           str r2, [r3, 8]
|       |   0x0000ff66      f7f76dfe       bl fcn.00007c44
|       |   0x0000ff6a      0020           movs r0, 0
|      ,==< 0x0000ff6c      00e0           b 0xff70
|      ||   ; CODE XREF from fcn.0000fe7c @ 0xfee6(x)
|      |`-> 0x0000ff6e      0120           movs r0, 1
|      |    ; CODE XREF from fcn.0000fe7c @ 0xff6c(x)
|      `--> 0x0000ff70      1b9a           ldr r2, [var_6ch]
|           0x0000ff72      3368           ldr r3, [r6]
|           0x0000ff74      9a42           cmp r2, r3
|       ,=< 0x0000ff76      01d0           beq 0xff7c
|       |   0x0000ff78      f3f774eb       blx fcn.00003664
|       |   ; CODE XREF from fcn.0000fe7c @ 0xff76(x)
|       `-> 0x0000ff7c      1db0           add sp, 0x74
\           0x0000ff7e      f0bd           pop {r4, r5, r6, r7, pc}
