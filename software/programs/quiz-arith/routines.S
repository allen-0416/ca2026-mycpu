// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    li   t0, 0
    beqz a1, 2f

1:
    andi t1, a1, 0x1
    srli a1, a1, 1
    beqz t1, 3f
    add t0, t0, a0

3:
    slli a0, a0, 1
    bnez a1, 1b

2:
    mv a0, t0
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    li t0, 0
    srai t3, a0, 31
    xor t2, a0, a1
    xor a0, a0, t3
    sub a0, a0, t3
    srai t3, a1, 31
    xor a1, a1, t3
    sub a1, a1, t3

1:
    andi t1, a1, 0x1
    srli a1, a1, 1
    beqz t1, 3f
    add t0, t0, a0

3:
    slli a0, a0, 1
    bnez a1, 1b

    li t1, 0x4000
    add t0, t0, t1
    srli t0, t0, 15

    srai t3, t2, 31
    xor t0, t0, t3
    sub a0, t0, t3
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    li t0, 0
    bltu a0, a1, 4f
    srli t4, a0, 1
    li t2, 1
    bltu t4, a1, 2f

1:
    slli a1, a1, 1
    slli t2, t2, 1
    bgeu t4, a1, 1b

2:
    bltu a0, a1, 3f
    sub a0, a0, a1
    or t0, t0, t2

3:
    srli t2, t2, 1
    srli a1, a1, 1
    bnez t2, 2b

4:
    mv a1, a0
    mv a0, t0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    li t0, 0
    li t1, 0x40000000
    bgeu a0, t1, 1f

0:
    srli t1, t1, 2
    bltu a0, t1, 0b

1:
    add t2, t0, t1
    srli t0, t0, 1
    srli t3, t1, 2
    bltu a0, t2, 2f
    sub a0, a0, t2
    add t0, t0, t1

2:
    mv t1, t3
    bnez t3, 1b
    mv a1, a0
    mv a0, t0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt a0, a1, 1f
    mv a0, a1
1:
    ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    li t0, 1
    srli t1, a0, 16
    bnez t1, 1f
    addi t0, t0, 16
    slli a0, a0, 16

1:
    srli t1, a0, 24
    bnez t1, 2f
    addi t0, t0, 8
    slli a0, a0, 8

2:
    srli t1, a0, 28
    bnez t1, 3f
    addi t0, t0, 4
    slli a0, a0, 4

3:
    srli t1, a0, 30
    bnez t1, 4f
    addi t0, t0, 2
    slli a0, a0, 2

4:
    srli t1, a0, 31
    sub a0, t0, t1
    ret
    .size quiz_clz5, .-quiz_clz5
