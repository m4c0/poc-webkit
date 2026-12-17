#include <sys/stat.h>
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

static void usage() {
  fprintf(stderr, "just call 'build' without arguments\n");
}

static int run(char ** args) {
  assert(args && args[0]);

  pid_t pid = fork();
  if (pid == 0) {
    execvp(args[0], args);
    abort();
  } else if (pid > 0) {
    int sl = 0;
    assert(0 <= waitpid(pid, &sl, 0));
    if (WIFEXITED(sl)) return WEXITSTATUS(sl);
  }

  fprintf(stderr, "failed to run child process: %s\n", args[0]);
  return 1;
}
#define RUN(...) do { char * args[] = { __VA_ARGS__, 0 }; if (run(args)) return 1; } while (0)

#define EX(x) \
  mkdir("pwk-"x".app", 0777); \
  mkdir("pwk-"x".app/Contents", 0777); \
  mkdir("pwk-"x".app/Contents/MacOS", 0777); \
  RUN("cp", "info.plist", "pwk-"x".app/Contents/Info.plist"); \
  RUN("sed", "-i", "", "-e", "s/%APP%/"x"/g", "pwk-"x".app/Contents/Info.plist"); \
  RUN("clang", "-fmodules", "-Wall", "-framework", "AppKit", "-framework", "WebKit", "-framework", "Security", "-o", "pwk-"x".app/Contents/MacOS/main", x".m");

int main(int argc, char ** argv) {
  if (argc != 1) return (usage(), 1);

  EX("browser");
  EX("duck-ai");
  EX("instagram");
  EX("list-secrets");

  return 0;
}
