// SPDX-License-Identifier: MIT
// Question Q3 of T4: a loop that reads mcycle in every iteration.

    .option arch, +zicsr    // the programs are also built without Zicsr

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)

    li      t2, 100             // loops

1:
    addi    t2, t2, -1          // far enough from the bnez to cause no stall
    csrr    a1, mcycle          // the serializing read
    add     t3, a1, a1          // a younger instruction that uses its result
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
    .string "csrloop: done"
