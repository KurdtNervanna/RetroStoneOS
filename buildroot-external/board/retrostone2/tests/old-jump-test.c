/*
 * What does the processor do when a program changes one of its own jumps and does not say so?
 *
 * pcsx_rearmed did that on 32-bit ARM and crashed now and then on the A20 (docs/efficiency.md, "PlayStation: the rare
 * crash"). This program repeats it without a game: a jump leads to OLD, is run a few times, is changed to lead to NEW and is
 * run again. OLD and NEW are "r0 = pc, r1 = 1 (OLD) or 2 (NEW)", so a mix of both shows itself: OLD's number with NEW's pc.
 *
 *   arm-linux-gcc -O2 -marm -o old-jump-test old-jump-test.c
 *   old-jump-test [seconds per line, 6] [processor core, 0]        (needs no rights, writes nothing)
 */
#define _GNU_SOURCE
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <time.h>

typedef uint32_t u32;

enum { WORDS = 65536, BX_LR = 0xe12fff1e, MOV_R0_PC = 0xe1a0000f, MOV_R1_1 = 0xe3a01001, MOV_R1_2 = 0xe3a01002 };
enum { AS_THE_EMULATOR, ISB, CALL_AFTER_OLD, CALL_AT_CHANGE, WAYS };

static const char *const names[WAYS] = {
	"no cache call (as the emulator did it)",
	"isb after the change and after an old jump",
	"cache call after an old jump only",
	"cache call at the change (the repair)",
};

static volatile u32 *code;
static volatile u32 sink;

static void flush(int first, int words)
{
	__builtin___clear_cache((char *)(code + first), (char *)(code + first + words));
}

static void isb(void)
{
	__asm__ volatile("isb");
}

/* Always inlined: a call through a register, so that no other direct jump gets between two runs. */
static inline __attribute__((always_inline)) int run(u32 address, u32 *pc)
{
	register u32 r0 __asm__("r0"), r1 __asm__("r1");

	__asm__ volatile("blx %2" : "=r"(r0), "=r"(r1) : "r"(address) : "lr", "cc", "memory");
	*pc = r0;
	return (int)r1;
}

static u32 jump(int from, int to)
{
	return 0xea000000u | ((u32)(to - from - 2) & 0xffffff);
}

int main(int argc, char **argv)
{
	int seconds = argc > 1 ? atoi(argv[1]) : 6, core = argc > 2 ? atoi(argv[2]) : 0;
	u32 seed = 99 + (u32)core;
	cpu_set_t set;

	CPU_ZERO(&set);
	CPU_SET(core, &set);
	if (sched_setaffinity(0, sizeof(set), &set) != 0)
		perror("sched_setaffinity");
	code = mmap(NULL, WORDS * 4, PROT_READ | PROT_WRITE | PROT_EXEC, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
	if (code == MAP_FAILED) {
		perror("mmap");
		return 1;
	}
	for (int i = 0; i < WORDS; i++)
		code[i] = BX_LR;
	flush(0, WORDS);

	for (int way = 0; way < WAYS; way++) {
		unsigned changes = 0, old_jumps = 0, new_jumps = 0, mixed = 0, other = 0;
		time_t end = time(NULL) + seconds;

		while (time(NULL) < end) {
			for (int k = 0; k < 200; k++, changes++) {
				seed = seed * 1103515245 + 12345;
				u32 r = seed >> 8, pc;
				int site = 16 + (int)(r & 0x7ff);
				int old = 0x2040 + (int)((r >> 11) & 0x3ff), new = 0x2840 + (int)((r >> 3) & 0x3ff);
				u32 address = (u32)(code + site), old_pc = (u32)(code + old) + 8, new_pc = (u32)(code + new) + 8;

				code[old] = code[new] = MOV_R0_PC;
				code[old + 1] = MOV_R1_1;
				code[new + 1] = MOV_R1_2;
				code[site] = jump(site, old);
				flush(old, 2);
				flush(new, 2);
				flush(site, 1);
				for (int i = 0; i < 4; i++)
					run(address, &pc);

				code[site] = jump(site, new);
				if (way == ISB)
					isb();
				if (way == CALL_AT_CHANGE)
					flush(site, 1);
				for (int i = 0; i < 6; i++) {
					if (i == 2) {
						/* Push the jump out of the data cache and the instruction cache, without a
						 * loop: its jump would take the place of the one that is watched. */
						u32 t = 0;
#define READ(n) t += *(volatile u32 *)(address + 8192 * (n));
						READ(1) READ(2) READ(3) READ(4) READ(5) READ(6) READ(7) READ(8) READ(9) READ(10)
						sink = t;
#define RUN(n) run(address + 16384 * (n), &pc);
						RUN(3) RUN(4) RUN(5) RUN(6) RUN(7) RUN(8)
					}
					int id = run(address, &pc);

					if (id == 1 && pc == old_pc) {
						old_jumps++;
						if (way == ISB)
							isb();
						if (way == CALL_AFTER_OLD)
							flush(site, 1);
					} else if (id == 2 && pc == new_pc) {
						new_jumps++;
					} else if (pc == old_pc || pc == new_pc) {
						mixed++;
					} else {
						other++;
					}
				}
				code[old] = code[new] = code[old + 1] = code[new + 1] = code[site] = BX_LR;
				flush(old, 2);
				flush(new, 2);
				flush(site, 1);
			}
		}
		printf("core %d, %-42s %8u changes: old %u, new %u, MIXED %u, other %u\n", core, names[way], changes, old_jumps,
		       new_jumps, mixed, other);
		fflush(stdout);
	}
	return 0;
}
