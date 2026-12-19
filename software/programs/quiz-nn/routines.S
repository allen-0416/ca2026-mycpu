// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.
// Every routine below returns zeros, so every check fails until you replace it.

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli t0, a0, 3
    add t0, t0, a0

    slli t1, t0, 7
    slli t2, t0, 2
    add t1, t1, t2
    add t1, t1, t0

    add a0, t1, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    lui t0, %hi(quiz_states)
    slli t1, a0, 7
    slli t2, a0, 1
    addi t0, t0, %lo(quiz_states)
    add t1, t1, t2
    add a0, t0, t1
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    lui t0, %hi(quiz_states)
    slli t1, a0, 7
    slli t5, a0, 1
    addi t0, t0, %lo(quiz_states)
    add t1, t1, t5
    slli t2, a1, 7
    slli t5, a1, 1
    add t1, t0, t1
    add t2, t2, t5
    add t2, t0, t2

    lw  a2,  0(t2)
    lw  a3,  4(t2)
    lw  a4,  8(t2)
    lw  a5, 12(t2)
    sw  a2,  0(t1)
    sw  a3,  4(t1)
    sw  a4,  8(t1)
    sw  a5, 12(t1)

    lw  a2, 16(t2)
    lw  a3, 20(t2)
    lw  a4, 24(t2)
    lw  a5, 28(t2)
    sw  a2, 16(t1)
    sw  a3, 20(t1)
    sw  a4, 24(t1)
    sw  a5, 28(t1)

    lw  a2, 32(t2)
    lw  a3, 36(t2)
    lw  a4, 40(t2)
    lw  a5, 44(t2)
    sw  a2, 32(t1)
    sw  a3, 36(t1)
    sw  a4, 40(t1)
    sw  a5, 44(t1)

    lw  a2, 48(t2)
    lw  a3, 52(t2)
    lw  a4, 56(t2)
    lw  a5, 60(t2)
    sw  a2, 48(t1)
    sw  a3, 52(t1)
    sw  a4, 56(t1)
    sw  a5, 60(t1)

    lw  a2, 64(t2)
    lw  a3, 68(t2)
    lw  a4, 72(t2)
    lw  a5, 76(t2)
    sw  a2, 64(t1)
    sw  a3, 68(t1)
    sw  a4, 72(t1)
    sw  a5, 76(t1)

    lw  a2, 80(t2)
    lw  a3, 84(t2)
    lw  a4, 88(t2)
    lw  a5, 92(t2)
    sw  a2, 80(t1)
    sw  a3, 84(t1)
    sw  a4, 88(t1)
    sw  a5, 92(t1)

    lw  a2, 96(t2)
    lw  a3, 100(t2)
    lw  a4, 104(t2)
    lw  a5, 108(t2)
    sw  a2, 96(t1)
    sw  a3, 100(t1)
    sw  a4, 104(t1)
    sw  a5, 108(t1)

    lw  a2, 112(t2)
    lw  a3, 116(t2)
    lw  a4, 120(t2)
    lw  a5, 124(t2)
    sw  a2, 112(t1)
    sw  a3, 116(t1)
    sw  a4, 120(t1)
    sw  a5, 124(t1)

    lh t4, 128(t2)
    sh t4, 128(t1)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    bgez a1, 1f
    sub a1, x0, a1
    sub a0, x0, a0

1:
    li t0, 0
    beqz a1, 3f

2:
    andi t1, a1, 0x1
    srli a1, a1, 1
    beqz t1, 4f
    add t0, t0, a0

4:
    slli a0, a0, 1
    bnez a1, 2b

3:
    mv a0, t0
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)
    sw s4, 8(sp)
    sw s5, 4(sp)
    sw s6, 0(sp)

    mv s0, a1
    mv s1, a0
    mv s2, s0
    addi s4, s0, 50
    addi s5, s0, 16
    lh t0, 48(s0)
    slli s3, t0, 12

1:
    lh a0, 0(s2)
    mv a1, s1
    call quiz_mul16
    srai a0, a0, 12
    lh t0, 16(s2)
    add a0, a0, t0
    li t1, 16384
    add t0, a0, t1
    bgez t0, 2f
    li t0, 0

2:
    li t1, 32767
    blt t0, t1, 3f
    mv t0, t1

3:
    srli t1, t0, 10
    andi a1, t0, 1023
    slli t1, t1, 1
    add t1, s4, t1
    lh s6, 0(t1)
    lh t2, 2(t1)
    sub a0, t2, s6
    call quiz_mul16
    srai a0, a0, 10
    add a0, a0, s6

    mv a1, a0
    lh a0, 32(s2)
    call quiz_mul16
    add s3, s3, a0

    addi s2, s2, 2
    bne s2, s5, 1b

    srai a0, s3, 12
    lw ra, 28(sp)
    lw s0, 24(sp)
    lw s1, 20(sp)
    lw s2, 16(sp)
    lw s3, 12(sp)
    lw s4, 8(sp)
    lw s5, 4(sp)
    lw s6, 0(sp)
    addi sp, sp, 32
    ret
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    beqz a0, 1f

    addi sp, sp, -16
    xor t0, a1, a0
    sw ra, 12(sp)
    sw t0, 8(sp)

    addi a0, a0, -1
    call quiz_dfs

    lw t0, 8(sp)
    lw ra, 12(sp)
    add a0, a0, t0
    addi sp, sp, 16
    ret

1:
    mv a0, a1
    ret
    .size quiz_dfs, .-quiz_dfs
