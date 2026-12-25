/*
 * steam.h - Steam on a PC in the network: finding it, pairing with it (the
 * console shows a code, the player types it into Steam) and asking it for a
 * stream. Steam's own Remote Play, through ihslib: nothing runs on the PC but
 * Steam. No threads: everything happens in the calls below.
 *
 * What is kept, in one folder: who this console is ("console"), and a key for
 * each paired PC ("pc-<number>").
 */
#ifndef RSOS_STREAM_STEAM_H
#define RSOS_STREAM_STEAM_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include <ihslib.h>

struct steam_pc {
	IHS_HostInfo info;
	char addr[64];
	bool paired;             /* there is a key; Steam can still say no */
};

struct steam {
	char dir[200];
	uint64_t id;
	uint8_t key[32];         /* before a PC has given us its own */
	IHS_Client *cl;
	bool verbose;
	/* Called about 50 times a second while waiting; true = give up. */
	bool (*idle)(void *user);
	/* The code to type into Steam; NULL: Steam has taken it. */
	void (*code)(const char *code, const struct steam_pc *pc, void *user);
	void *user;
	void *job;               /* what the callbacks report to */
};

struct steam_wish {
	int w, h, pads;
	bool desktop;            /* the PC's desktop; else Big Picture */
	uint64_t game;           /* a Steam game's number, 0 = none */
};

/* What a stream needs: for IHS_SessionCreate(). */
struct steam_ticket {
	IHS_SessionInfo session;
	uint8_t key[32];
};

/* All of them: 0, or -1 with the reason in err (for the player to read). */
int steam_open(struct steam *s, const char *dir, char *err, size_t n);
void steam_close(struct steam *s);
/* The PCs that answer within ms. want: a name or an address, stops at that
 * one; NULL = all of them. How many, or -1. */
int steam_find(struct steam *s, const char *want, struct steam_pc *pc, int max, int ms, char *err, size_t n);
int steam_pair(struct steam *s, struct steam_pc *pc, char *err, size_t n);
/* Pairs first when Steam does not know the console. */
int steam_start(struct steam *s, struct steam_pc *pc, const struct steam_wish *w, struct steam_ticket *t, char *err,
		size_t n);
/* For IHS_SessionCreate(): valid as long as s and key. */
IHS_ClientConfig steam_config(const struct steam *s, const uint8_t *key);

#endif
