#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>

int main(void) {
    const char *home = getenv("HOME");
    if (home == NULL) return 127;
    char path[4096];
    if (snprintf(path, sizeof(path), "%s/cyberdeck-toolbox/restore-normal-wifi.sh", home) >= (int)sizeof(path)) return 127;
    execlp("gnome-terminal",
           "gnome-terminal",
           "--title=Restore Normal Wi-Fi",
           "--",
           path,
           (char *)NULL);
    return 1;
}
