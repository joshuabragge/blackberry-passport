/* paint.c — Tier-A display probe: can devuser draw on the Passport screen?
 *
 * Escalating ladder with explicit stop-points (each step prints before
 * proceeding, so the output pinpoints the exact granted boundary):
 *   1. screen_create_context(APPLICATION)   — joins the screen service
 *   2. screen_create_window                  — a window object exists
 *   3. window buffers                        — CPU-addressable pixels
 *   4. magenta fill + post + visible         — pixels actually shown
 * Args: [hold_seconds] (default 25)
 */
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <string.h>
#include <unistd.h>
#include <screen/screen.h>

#define TAG(s) printf("[%d] %s\n", __LINE__, s)

int main(int argc, char **argv) {
    screen_context_t ctx;
    screen_window_t win;
    int rc, i;

    TAG("begin");

    rc = screen_create_context(&ctx, SCREEN_APPLICATION_CONTEXT);
    if (rc) { printf("CTX_FAIL rc=%d errno=%d(%s)\n", rc, errno, strerror(errno)); return 1; }
    TAG("context granted");

    rc = screen_create_window(&win, ctx);
    if (rc) { printf("WIN_FAIL rc=%d errno=%d(%s)\n", rc, errno, strerror(errno)); return 1; }
    TAG("window granted");

    int fmt = SCREEN_FORMAT_RGBA8888;
    screen_set_window_property_iv(win, SCREEN_PROPERTY_FORMAT, &fmt);

    int usage = SCREEN_USAGE_WRITE;
    screen_set_window_property_iv(win, SCREEN_PROPERTY_USAGE, &usage);

    int bufsize[2] = {1440, 1440};
    screen_set_window_property_iv(win, SCREEN_PROPERTY_BUFFER_SIZE, bufsize);

    rc = screen_create_window_buffers(win, 2);
    if (rc) { printf("BUF_FAIL rc=%d errno=%d(%s)\n", rc, errno, strerror(errno)); return 1; }
    TAG("buffers granted");

    screen_buffer_t buf[2];
    rc = screen_get_window_property_pv(win, SCREEN_PROPERTY_RENDER_BUFFERS, (void**)buf);
    if (rc) { printf("GETBUF_FAIL rc=%d\n", rc); return 1; }
    TAG("render buffer fetched");

    int stride = 0;
    screen_get_buffer_property_iv(buf[0], SCREEN_PROPERTY_STRIDE, &stride);
    void *ptr = NULL;
    screen_get_buffer_property_pv(buf[0], SCREEN_PROPERTY_POINTER, &ptr);
    printf("STRIDE=%d PTR=%p\n", stride, ptr);
    if (!ptr) { printf("NOPTR\n"); return 1; }

    unsigned int *px = (unsigned int*)ptr;
    unsigned int magenta = 0xFF00FFFF; /* R=FF G=00 B=FF A=FF in RGBA byte order */
    for (i = 0; i < (stride/4)*1440; i++) px[i] = magenta;
    TAG("magenta filled");

    int dirty[4] = {0, 0, 1440, 1440};
    rc = screen_post_window(win, buf[0], 1, dirty, 0);
    if (rc) { printf("POST_FAIL rc=%d errno=%d(%s)\n", rc, errno, strerror(errno)); return 1; }
    TAG("posted");

    int visible = 1;
    rc = screen_set_window_property_iv(win, SCREEN_PROPERTY_VISIBLE, &visible);
    printf("VISIBLE rc=%d errno=%d(%s)\n", rc, errno, strerror(errno));

    int hold = (argc > 1) ? atoi(argv[1]) : 25;
    printf("HOLDING_%dS_LOOK_NOW\n", hold);
    for (i = 0; i < hold; i++) sleep(1);

    int hide = 0;
    screen_set_window_property_iv(win, SCREEN_PROPERTY_VISIBLE, &hide);
    screen_flush_context(ctx, 0);
    TAG("hidden cleanly");
    printf("DONE_CLEAN_EXIT\n");
    return 0;
}
