#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>

int main(void) {
    const char *home = getenv("HOME");
    if (home == NULL) return 127;
    char path[4096];
    if (snprintf(path, sizeof(path), "%s/cyberdeck-toolbox/standalone-offline-hotspot.sh", home) >= (int)sizeof(path)) return 127;
    execlp("gnome-terminal",
           "gnome-terminal",
           "--title=Standalone Offline Internet",
           "--",
           path,
           (char *)NULL);
    return 1;
}
