/* wp_suite.c — session-58 READ-ONLY WP observation suite (rebuilt from
 * committed decode notes; source now committed per convention).
 *
 * Fires ONLY read-flavored custom devctls on the internal eMMC nodes,
 * hexdumps the returned structures, and snapshots the slogger2 private
 * buffer names. Zero write-class devctls, zero raw I/O. The WP setter
 * (0xC0301a77) is deliberately absent — same discipline as wp_query.c
 * (session 50, note 28).
 *
 * Codes and struct layout (sources):
 *  - DEVINFO  0x41081a74, 264-B per-partition block (note 28)
 *  - HEALTH   0xC1481a7e, 328-B block, candidate state byte at +0x20 (note 28)
 *  - VQUERY   0x42001a75, 512-B RW vendor query; driver-selected sub-op
 *             (ctx[0xC0]); live result s55: sub-op 0x11 ran (note 40)
 *  - R1_CTXA8 0x40011a46, 16-B ctx+0xa8 snapshot (note 40)
 *  - R1_CTXB5 0x40001a45, 1-B ctx+0xb5 snapshot; rc=25 on this build (note 40)
 *  - R16      0x40101a44, 16-B chip-register readback, byte-swapped
 *             identity ("4EG230") (note 40)
 * devctl direction bits per QNX io-blk layer-1 encoding (0x1a7x family;
 * notes 27/29). All request buffers zero-filled; callers cannot and do
 * not steer sub-op selection (note 39 §sub-op).
 *
 * Usage: wp_suite [node]   (default /dev/emmc/uda0; also sweeps /dev/emmc/*)
 * Compile: qcc -Vgcc_ntoarmv7le -o wp_suite wp_suite.c
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/dcmd_blk.h>
#include <devctl.h>

#define DCMD_DEVINFO  0x41081a74
#define DCMD_HEALTH   0xC1481a7e
#define DCMD_VQUERY   0x42001a75
#define DCMD_R1_CTXA8 0x40011a46
#define DCMD_R1_CTXB5 0x40001a45
#define DCMD_R16      0x40101a44

static void hexdump(const char *tag, const unsigned char *b, int n) {
    int i, j;
    printf("%s: %d bytes\n", tag, n);
    for (i = 0; i < n; i += 16) {
        printf("  %04x  ", i);
        for (j = 0; j < 16; j++)
            printf("%02x ", (i+j < n) ? b[i+j] : 0);
        printf(" ");
        for (j = 0; j < 16 && i+j < n; j++)
            printf("%c", (b[i+j] >= 0x20 && b[i+j] < 0x7f) ? b[i+j] : '.');
        printf("\n");
    }
}

static void fire_read(const char *node, int code, const char *name, int buflen) {
    int fd, rc;
    fd = open(node, O_RDONLY);
    if (fd < 0) { printf("=== node %s: open FAILED errno=%d(%s)\n", node, errno, strerror(errno)); return; }
    unsigned char *buf = calloc(1, buflen ? buflen : 512);
    rc = devctl(fd, code, buf, buflen ? buflen : 512, NULL);
    printf("=== node %s ===\n%s rc=%d errno=%d\n", node, name, rc, errno);
    if (rc == 0) hexdump(name, buf, buflen);
    free(buf);
    close(fd);
}

int main(int argc, char **argv) {
    const char *nodes_default[] = { "/dev/emmc/uda0", "/dev/emmc/boot0", "/dev/emmc/boot1" };
    int i;

    printf("===[0] DEVINFO sweep (264 B, per-partition descriptor)\n");
    for (i = 0; i < 3; i++)
        fire_read(nodes_default[i], DCMD_DEVINFO, "DEVINFO", 264);

    printf("===[1] HEALTH on boot0 (328 B; watch +0x20 state byte)\n");
    fire_read("/dev/emmc/boot0", DCMD_HEALTH, "HEALTH", 328);

    printf("===[2] VQUERY on uda0 (512 B; driver-selected sub-op per ctx[0xC0])\n");
    fire_read("/dev/emmc/uda0", DCMD_VQUERY, "VQUERY", 512);

    printf("===[3] driver-context snapshots (R1_CTXA8, R1_CTXB5, R16)\n");
    fire_read("/dev/emmc/uda0", DCMD_R1_CTXA8, "R1_CTXA8", 16);
    fire_read("/dev/emmc/uda0", DCMD_R1_CTXB5, "R1_CTXB5", 1);
    fire_read("/dev/emmc/uda0", DCMD_R16, "R16", 16);

    printf("===[4] slogger2 private buffer enumeration (paths only)\n");
    {
        const char *dirs[] = { "/dev/shmem/slogger2", 0 };
        for (i = 0; dirs[i]; i++) {
            printf("ls %s\n", dirs[i]);
            /* system() avoids PATH quirks in ksh-launched root shells */
            char cmd[256];
            snprintf(cmd, sizeof(cmd), "ls -la %s 2>&1", dirs[i]);
            fflush(stdout);
            int rc = system(cmd);
            if (rc == -1) printf("system(ls) failed\n");
        }
    }
    printf("=== done (read-only WP observation suite; zero writes) ===\n");
    return 0;
}
