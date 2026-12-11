/* s57 chunk-walker: decompress the IFS imagefs LZO stream.
 * Format (per session-56 decode, to be re-verified against stock):
 *   stream = [BE16 len][lzo1x chunk]... [0000 terminator] [trailer]
 *   each chunk decompresses to exactly 65536 bytes except the last.
 * Usage: ifs_decomp <ifs-file> <stream-offset> <stored-len> <out>
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <lzo/lzo1x.h>

static unsigned char out[1<<22]; /* 4 MiB scratch per chunk */

int main(int argc, char **argv) {
    if (argc != 5) { fprintf(stderr, "usage: %s ifs soff slen out\n", argv[0]); return 2; }
    size_t soff = strtoul(argv[2], NULL, 0);
    size_t slen = strtoul(argv[3], NULL, 0);
    const char *outpath = argv[4];

    FILE *f = fopen(argv[1], "rb");
    if (!f) { fprintf(stderr, "open failed\n"); return 2; }
    fseek(f, 0, SEEK_END); size_t filesize = ftell(f); fseek(f, 0, SEEK_SET);
    unsigned char *filedata = malloc(filesize);
    if (fread(filedata, 1, filesize, f) != filesize) { fprintf(stderr, "read failed\n"); return 2; }
    fclose(f);

    if (lzo_init() != LZO_E_OK) { fprintf(stderr, "lzo_init failed\n"); return 2; }

    FILE *g = fopen(outpath, "wb");
    if (!g) { fprintf(stderr, "out open failed\n"); return 2; }

    size_t p = soff, end = soff + slen;
    unsigned long long total_out = 0;
    int nchunks = 0;
    while (p + 2 <= end) {
        unsigned len = (filedata[p] << 8) | filedata[p+1];
        p += 2;
        if (len == 0) { fprintf(stderr, "terminator at stream+%#zx after %d chunks\n", p-2, nchunks); break; }
        if (p + len > end) { fprintf(stderr, "chunk overruns stream: p=%#zx len=%u end=%#zx\n", p, len, end); return 3; }
        lzo_uint dn = sizeof out;
        int r = lzo1x_decompress_safe(filedata + p, len, out, &dn, NULL);
        if (r != LZO_E_OK) { fprintf(stderr, "chunk %d decompress failed rc=%d at stream+%#zx\n", nchunks, r, p); return 3; }
        fwrite(out, 1, dn, g);
        total_out += dn;
        p += len;
        nchunks++;
        if (nchunks > 5000) { fprintf(stderr, "runaway\n"); return 3; }
    }
    fclose(g);
    fprintf(stderr, "chunks=%d total_out=%llu (0x%llx) consumed=%#zx stream=%#zx..%#zx\n",
            nchunks, total_out, total_out, p - soff, soff, slen ? soff+slen : 0);
    fprintf(stderr, "bytes at p:");
    for (int i = 0; i < 8 && p+i < filesize; i++) fprintf(stderr, " %02x", filedata[p+i]);
    fprintf(stderr, "\n");
    return 0;
}
