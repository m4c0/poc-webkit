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

static int cc(char * src, char * o) {
  char * args[] = { "clang", "-Wall", "-g", "-o", o, "-c", src, 0 };
  return run(args);
}

static int link_exe() {
  char * args[] = {
    "clang", "-Wall",
    "-framework", "AppKit",
    "-framework", "WebKit",
    "-o", "poc-webkit.app/Contents/MacOS/main", 
    "main.o",
    0 };
  return run(args);
}

int main(int argc, char ** argv) {
  if (argc != 1) return (usage(), 1);

  mkdir("poc-webkit.app", 0777);
  mkdir("poc-webkit.app/Contents", 0777);
  mkdir("poc-webkit.app/Contents/MacOS", 0777);

  if (cc("main.m", "main.o")) return 1;
  if (link_exe()) return 1;

  return 0;
}
