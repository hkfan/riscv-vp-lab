#include <stdint.h>

/* Placed in .rodata */
const uint32_t kMagicConstant = 0xCAFEBABE;

/* Placed in .data */
uint32_t g_initialized_var = 0x12345678;

/* Placed in .bss (must be zeroed by start.s) */
uint32_t g_uninitialized_var;
uint8_t  g_buffer[64];

int main(void) {
    if (g_uninitialized_var != 0 || g_buffer[63] != 0) {
        return -1;  /* .bss was not properly cleared */
    }

    g_uninitialized_var = kMagicConstant + g_initialized_var;
    g_buffer[0] = (uint8_t)(g_uninitialized_var & 0xFF);

    while (1) {
        /* Spin cleanly for debugger / QEMU inspection */
    }
    return 0;
}