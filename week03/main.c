#include <stdint.h>

// Initialized global
// Placed in .data
uint32_t g_seed = 0xA5A55A5A;

// Uninitialized globals
// Placed in .bss (must be zeroed by start.s)
uint32_t g_counter;
uint8_t g_scratch[128];

void accumulate(uint32_t x) {
    g_counter += x ;
}

int main(void) {
    for (int i = 0 ; i < 128 ; i++) {
        g_scratch[i] = i ;
    }
    for (int i = 0 ; i < 128 ; i++) {
        accumulate(g_scratch[i]) ;
    }
    return 0;
}