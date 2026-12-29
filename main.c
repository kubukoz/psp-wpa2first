/* wpa2first: lets a PSP on 6.61 join mixed WPA/WPA2 networks with WPA2.
 *
 * When a network offers AES under both WPA and WPA2, sceWlan_Driver discards
 * the WPA2 half and joins with WPA. The wpa2psp plugin then does a WPA2 key
 * exchange, so the two never agree and the PSP keeps reconnecting. Changing one
 * branch makes the driver discard the WPA half instead. Use it with wpa2psp.
 *
 * Only RAM is changed, and only if the exact instructions are found. */
#include <pspkernel.h>

PSP_MODULE_INFO("wpa2first", PSP_MODULE_KERNEL, 1, 0);

/* sceWlan_Driver 6.61, text offset 0x8414. Stored
 * inverted so that the scan cannot match this table itself. */
static const unsigned int signature[] = {
    0x6c5aff4f, 0x6c5dff57, 0xce1cfff7, 0xcf5bfff7, 0x5c5cff55, 0xefbf000b,
    0x5c5bff4f, 0x6c47ff51, 0xacff000d, 0x719bfe7b, 0xef9ffffb, 0xffffffff,
    0x5c5fff51,
};
#define SIGNATURE_WORDS (sizeof signature / sizeof signature[0])
#define BRANCH_INDEX 10

static int patch(void) {
    volatile unsigned int *found = 0;
    for (unsigned int a = 0x88000000; a < 0x88400000 - sizeof signature; a += 4) {
        volatile unsigned int *p = (volatile unsigned int *)a;
        unsigned int i = 0;
        while (i < SIGNATURE_WORDS && p[i] == ~signature[i]) i++;
        if (i < SIGNATURE_WORDS) continue;
        if (found) return -1;
        found = p;
    }
    if (!found) return 0;
    found += BRANCH_INDEX;
    *found = 0x10000004; /* beqz v1,+4 -> b +4 */
    __asm__ volatile("cache 0x1b, 0(%0)\n sync\n cache 0x08, 0(%0)\n sync\n nop\n nop" : : "r"(found));
    return 1;
}

static int retry(SceSize args, void *argp) {
    (void)args; (void)argp;
    for (int i = 0; i < 20 && patch() == 0; i++) sceKernelDelayThread(500 * 1000);
    return sceKernelExitDeleteThread(0);
}

int module_start(SceSize args, void *argp) {
    (void)args; (void)argp;
    if (patch() == 0) { /* driver not loaded yet */
        SceUID t = sceKernelCreateThread("wpa2first", retry, 0x30, 0x800, 0, 0);
        if (t >= 0) sceKernelStartThread(t, 0, 0);
    }
    return 0;
}
