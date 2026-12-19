#include <stdio.h>
int main(void){ uint32_t v; __asm__("mrs r0,cpsr":"=r"(v)); printf("CPSR=%#010x\n", v); return 0; }
