/*
 * sakura-toggle.c — Sub-millisecond socket client for sakura-ui-daemon.
 * Symlinked as sakura-launcher and sakura-control for <5ms instant toggle.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>

static int send_cmd(const char *sock_path, const char *cmd) {
    int fd = socket(AF_UNIX, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    snprintf(addr.sun_path, sizeof(addr.sun_path), "%s", sock_path);
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(fd);
        return -1;
    }
    ssize_t len = (ssize_t)strlen(cmd);
    ssize_t wrote = write(fd, cmd, (size_t)len);
    close(fd);
    return (wrote == len) ? 0 : -1;
}

int main(int argc, char **argv) {
    const char *prog = strrchr(argv[0], '/');
    prog = prog ? prog + 1 : argv[0];

    const char *cmd = "toggle-launcher\n";
    if (argc > 1) {
        if (strcmp(argv[1], "control") == 0) cmd = "toggle-control\n";
        else if (strcmp(argv[1], "launcher") == 0) cmd = "toggle-launcher\n";
        else if (strcmp(argv[1], "hud-show") == 0) cmd = "show-hud\n";
        else if (strcmp(argv[1], "hud-hide") == 0) cmd = "hide-hud\n";
    } else if (strstr(prog, "control") != NULL) {
        cmd = "toggle-control\n";
    }

    const char *rt = getenv("XDG_RUNTIME_DIR");
    if (!rt || !rt[0]) rt = "/tmp";
    char sock_path[256];
    snprintf(sock_path, sizeof(sock_path), "%s/sakura-ui.sock", rt);

    if (send_cmd(sock_path, cmd) == 0) {
        return 0;
    }

    /* Fallback: start sakura-ui-daemon if not running yet, then send command */
    const char *home = getenv("HOME");
    if (!home) return 1;
    char daemon_path[512];
    snprintf(daemon_path, sizeof(daemon_path), "%s/.local/bin/sakura-ui-daemon", home);

    pid_t pid = fork();
    if (pid == 0) {
        setsid();
        execl(daemon_path, daemon_path, (strcmp(cmd, "hud-hide\n") == 0 ? "--no-hud" : "--bg"), NULL);
        _exit(1);
    }

    for (int i = 0; i < 40; i++) {
        usleep(50000);
        if (send_cmd(sock_path, cmd) == 0) {
            return 0;
        }
    }
    return 1;
}
