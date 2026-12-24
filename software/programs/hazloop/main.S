// SPDX-License-Identifier: MIT
// Question Q2 of T4: the sequence "ALU-store (address)" in a loop.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)

    // t1 is half the address of buffer, so that a1 = t1 + t1 is the address
    la      t0, buffer
    srli    t1, t0, 1
    li      t2, 100             // loops

1:
    addi    t2, t2, -1          // far enough from the bnez to cause no stall
    add     a1, t1, t1          // the assigned pair: a1 is made here,
    sw      t1, 4(a1)           // and is the address of this store
    bnez    t2, 1b

    la      a0, done
    call    puts
    li      a0, 0
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
done:
    .string "hazloop: done"

    .bss
    .balign 16
buffer:
    .space 16
