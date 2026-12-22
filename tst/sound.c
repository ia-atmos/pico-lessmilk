// LD_PRELOAD: logs each sound a program plays, with the number of screens
// presented so far, for both sides of `compare.sh`.
//      <presents> <path>
// and, at the end, `<presents> end`.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct SDL_RWops SDL_RWops;
typedef struct Mix_Chunk Mix_Chunk;

static int  N = 0;
static char LAST[1024];
static struct { Mix_Chunk* c; char path[1024]; } CS[256];
static int  NCS = 0;

static void out (const char* s) {
    const char* p = getenv("SOUND_LOG");
    FILE* f = p ? fopen(p, "a") : NULL;
    if (f) {
        fprintf(f, "%d %s\n", N, s);
        fclose(f);
    }
}

void SDL_RenderPresent (void* r) {
    static void (*f)(void*);
    if (!f) f = dlsym(dlopen("libSDL2-2.0.so.0", RTLD_NOW), "SDL_RenderPresent");
    N++;
    f(r);
}

SDL_RWops* SDL_RWFromFile (const char* path, const char* mode) {
    static SDL_RWops* (*f)(const char*, const char*);
    if (!f) f = dlsym(dlopen("libSDL2-2.0.so.0", RTLD_NOW), "SDL_RWFromFile");
    snprintf(LAST, sizeof(LAST), "%s", path);
    return f(path, mode);
}

static void keep (Mix_Chunk* c) {
    if (c && NCS < 256) {
        CS[NCS].c = c;
        strcpy(CS[NCS++].path, LAST);
    }
}

Mix_Chunk* Mix_LoadWAV_RW (SDL_RWops* rw, int fr) {
    static Mix_Chunk* (*f)(SDL_RWops*, int);
    if (!f) f = dlsym(dlopen("libSDL2_mixer-2.0.so.0", RTLD_NOW), "Mix_LoadWAV_RW");
    Mix_Chunk* c = f(rw, fr);
    keep(c);
    return c;
}

Mix_Chunk* Mix_LoadWAV (const char* path) {
    static Mix_Chunk* (*f)(const char*);
    if (!f) f = dlsym(dlopen("libSDL2_mixer-2.0.so.0", RTLD_NOW), "Mix_LoadWAV");
    snprintf(LAST, sizeof(LAST), "%s", path);
    Mix_Chunk* c = f(path);
    if (NCS == 0 || CS[NCS-1].c != c) keep(c);
    return c;
}

static void play (Mix_Chunk* c) {
    for (int i=NCS-1; i>=0; i--) {
        if (CS[i].c == c) {
            out(CS[i].path);
            return;
        }
    }
    out("?");
}

int Mix_PlayChannel (int ch, Mix_Chunk* c, int loops) {
    static int (*f)(int, Mix_Chunk*, int);
    if (!f) f = dlsym(dlopen("libSDL2_mixer-2.0.so.0", RTLD_NOW), "Mix_PlayChannel");
    play(c);
    return f(ch, c, loops);
}

__attribute__((destructor)) static void end (void) {
    if (N > 0) out("end");
}
