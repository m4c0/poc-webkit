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

static int ex(char * src, char * exe) {
  RUN("clang", "-Wall", "-framework", "AppKit", "-framework", "WebKit", "-o", exe, src);
  return 0;
}

int main(int argc, char ** argv) {
  if (argc != 1) return (usage(), 1);

  mkdir("poc-webkit.app", 0777);
  mkdir("poc-webkit.app/Contents", 0777);
  mkdir("poc-webkit.app/Contents/MacOS", 0777);

  if (ex("main.m", "poc-webkit.app/Contents/MacOS/main")) return 1;

  return 0;
}
