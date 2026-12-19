/*
 * marker_payload.c — v3 "boot probe" payload (note 65 / whitelist primitive test)
 *
 * Placed at the pathtrust-whitelisted sysmond path via whitelist_swap.sh.
 * Writes a report NEXT TO ITSELF first (that fs must be mounted + readable
 * for the launcher to exec from it — highest-value evidence), then /tmp,
 * then /accounts (first success wins; best-effort, never fatal). Then
 * SLEEPS — a visible sleeper in pidin proves execution; instant-exit
 * payloads are indistinguishable from never-spawned.
 *
 * No launcher registration attempted (that's the next problem, not this one).
 */
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <time.h>

static const char *DIRS[] = {
    "/apps/sys.sysmon.gYABgB0kStA2fqDfeIFBK.Bhe34/native/boot_report.txt",
    "/tmp/marker_boot.txt",
    "/accounts/1000/shared/downloads/marker.txt"
};

static void write_report(const char *path)
{
    int fd;
    char buf[512];
    int len;
    time_t t;
    FILE *mf;

    t = time(NULL);
    fd = open(path, O_CREAT | O_WRONLY | O_TRUNC, 0644);
    if (fd < 0)
        return;
    mf = fopen("/proc/mounts", "r");
    len = snprintf(buf, sizeof buf,
                   "BOOT_REPORT ts=%ld pid=%d uid=%d euid=%d ppid=%d\n",
                   (long)t, (int)getpid(), (int)getuid(), (int)geteuid(),
                   (int)getppid());
    (void)write(fd, buf, len);
    if (mf != NULL) {
        char line[256];
        (void)write(fd, "--- mounts at payload time ---\n", 31);
        while (fgets(line, sizeof line, mf) != NULL)
            (void)write(fd, line, strlen(line));
        (void)fclose(mf);
    } else {
        (void)write(fd, "(no /proc/mounts)\n", 18);
    }
    (void)fsync(fd);
    (void)close(fd);
}

int main(void)
{
    int i;
    for (i = 0; i < 3; i++)
        write_report(DIRS[i]);
    sleep(3600);   /* visible sleeper — pidin must show it if we ran */
    return 0;
}
