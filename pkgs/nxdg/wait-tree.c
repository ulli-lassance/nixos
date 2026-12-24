// Keep an ephemeral home alive even if the application forks and exits.
#include <errno.h>
#include <stdio.h>
#include <sys/prctl.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 2) return 1;
    if (prctl(PR_SET_CHILD_SUBREAPER, 1, 0, 0, 0) < 0) {
        perror("nxdg: prctl");
        return 1;
    }
    pid_t child = fork();
    if (child < 0) {
        perror("nxdg: fork");
        return 1;
    }
    if (child == 0) {
        execv(argv[1], argv + 1);
        perror(argv[1]);
        _exit(127);
    }

    int result = 1, status;
    for (;;) {
        pid_t pid = wait(&status);
        if (pid < 0) {
            if (errno == EINTR) continue;
            if (errno == ECHILD) return result;
            perror("nxdg: wait");
            return 1;
        }
        if (pid == child)
            result = WIFEXITED(status) ? WEXITSTATUS(status) : 128 + WTERMSIG(status);
    }
}
