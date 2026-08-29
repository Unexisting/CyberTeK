#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>

int main(void) {
    const char *home = getenv("HOME");
    if (home == NULL) return 127;
    char path[4096];
    if (snprintf(path, sizeof(path), "%s/cyberdeck-toolbox/cyber-frame.sh", home) >= (int)sizeof(path)) return 127;
    setenv("CYBER_FRAME_LAUNCHER", "1", 1);
    execl(path, path, (char *)NULL);
    return 127;
}
