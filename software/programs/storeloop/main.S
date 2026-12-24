// SPDX-License-Identifier: MIT
// Question Q3 of T5: the cycles of a store to a device register (PUTC of
// SimCtrl) and of a store to the RAM. The two loops are the same instructions,
// 25 iterations with 8 stores each; only the address in t0 differs.
//
// Class privileged: reads mcycle.

    .option arch, +zicsr    // the programs are also built without Zicsr

    .equ    PUTC, 0x10001004

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    sw      s0, 8(sp)
    sw      s1, 4(sp)

    li      t0, PUTC            // the device
    li      t1, '.'
    li      t2, 25
    csrr    s0, mcycle
1:
    addi    t2, t2, -1          // far enough from the bnez to cause no stall
    .rept   8
    sw      t1, 0(t0)
    .endr
    bnez    t2, 1b
    csrr    t3, mcycle
    sub     s0, t3, s0          // cycles of the PUTC loop

    la      t0, word            // the RAM
    li      t2, 25
    csrr    s1, mcycle
1:
    addi    t2, t2, -1          // far enough from the bnez to cause no stall
    .rept   8
    sw      t1, 0(t0)
    .endr
    bnez    t2, 1b
    csrr    t3, mcycle
    sub     s1, t3, s1          // cycles of the RAM loop

    la      a0, result
    mv      a1, s0
    mv      a2, s1
    call    printf
    li      a0, 0
    lw      ra, 12(sp)
    lw      s0, 8(sp)
    lw      s1, 4(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
result:
    .string "\nperf: 200 stores to PUTC in %u cycles, to the RAM in %u\n"

    .bss
    .balign 4
word:
    .space 4
