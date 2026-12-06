# autoteste.asm -- teste AUTOVERIFICÁVEL das 40 instruções do RV32I.
# Cada teste grava seu número em t6, executa a instrução e compara o
# resultado com o valor esperado (calculado à mão). Em caso de erro, imprime
# "FALHOU no teste N" e encerra com ecall 93 (código de saída = N).
.data
ok_msg:    .asciz "AUTOTESTE OK\n"
falha_msg: .asciz "FALHOU no teste "
           .align 2
buffer:    .space 32

.text
        li   t1, -7             # 0xFFFFFFF9
        li   t2, 3
        li   t3, 0x80000000
# ---- tipo R ----------------------------------------------------------------
        li   t6, 1
        add  t0, t1, t2
        li   t5, -4
        bne  t0, t5, falha
        li   t6, 2
        sub  t0, t1, t2
        li   t5, -10
        bne  t0, t5, falha
        li   t6, 3
        sub  t0, t2, t1
        li   t5, 10
        bne  t0, t5, falha
        li   t6, 4
        add  t0, t3, t3
        li   t5, 0
        bne  t0, t5, falha
        li   t6, 5
        and  t0, t1, t2
        li   t5, 1
        bne  t0, t5, falha
        li   t6, 6
        or   t0, t1, t2
        li   t5, -5
        bne  t0, t5, falha
        li   t6, 7
        xor  t0, t1, t2
        li   t5, -6
        bne  t0, t5, falha
        li   t6, 8
        sll  t0, t2, t2
        li   t5, 24
        bne  t0, t5, falha
        li   t6, 9
        li   t4, 35
        sll  t0, t2, t4
        li   t5, 24
        bne  t0, t5, falha
        li   t6, 10
        srl  t0, t1, t2
        li   t5, 0x1FFFFFFF
        bne  t0, t5, falha
        li   t6, 11
        sra  t0, t1, t2
        li   t5, -1
        bne  t0, t5, falha
        li   t6, 12
        slt  t0, t1, t2
        li   t5, 1
        bne  t0, t5, falha
        li   t6, 13
        sltu t0, t1, t2
        li   t5, 0
        bne  t0, t5, falha
# ---- tipo I aritmeticas -----------------------------------------------------
        li   t6, 14
        addi t0, t1, -1
        li   t5, -8
        bne  t0, t5, falha
        li   t6, 15
        addi t0, zero, 2047
        li   t5, 2047
        bne  t0, t5, falha
        li   t6, 16
        addi t0, zero, -2048
        li   t5, -2048
        bne  t0, t5, falha
        li   t6, 17
        slti t0, t1, -6
        li   t5, 1
        bne  t0, t5, falha
        li   t6, 18
        slti t0, t2, 3
        li   t5, 0
        bne  t0, t5, falha
        li   t6, 19
        sltiu t0, t2, -1
        li   t5, 1
        bne  t0, t5, falha
        li   t6, 20
        xori t0, t1, -1
        li   t5, 6
        bne  t0, t5, falha
        li   t6, 21
        ori  t0, t2, 0x70
        li   t5, 0x73
        bne  t0, t5, falha
        li   t6, 22
        andi t0, t1, 0xF0
        li   t5, 0xF0
        bne  t0, t5, falha
        li   t6, 23
        slli t0, t2, 31
        li   t5, 0x80000000
        bne  t0, t5, falha
        li   t6, 24
        srli t0, t3, 31
        li   t5, 1
        bne  t0, t5, falha
        li   t6, 25
        srai t0, t3, 31
        li   t5, -1
        bne  t0, t5, falha
        li   t6, 26
        srai t0, t1, 1
        li   t5, -4
        bne  t0, t5, falha
# ---- x0 ----------------------------------------------------------------------
        li   t6, 27
        addi zero, zero, 5
        add  t0, zero, zero
        li   t5, 0
        bne  t0, t5, falha
# ---- tipo U ----------------------------------------------------------------
        li   t6, 28
        lui  t0, 0xABCDE
        li   t5, 0xABCDE000
        bne  t0, t5, falha
        li   t6, 29
        auipc t0, 1
        auipc t4, 0
        sub  t0, t0, t4
        li   t5, 0xFFC
        bne  t0, t5, falha
# ---- saltos ------------------------------------------------------------------
        li   t6, 30
        auipc t4, 0
        jal  t0, j1
        j    falha
j1:     sub  t0, t0, t4
        li   t5, 8
        bne  t0, t5, falha
        li   t6, 31
        auipc t4, 0
        addi t4, t4, 17       # alvo impar: jalr zera o bit 0
        jalr t0, 0(t4)
        j    falha
        sub  t0, t0, t4
        li   t5, -5
        bne  t0, t5, falha
        li   t6, 32
        auipc t4, 0
        addi t4, t4, 16
        jalr t4, 0(t4)        # rd == rs1: alvo calculado antes de escrever rd
        j    falha
        nop
# ---- desvios (tomados e nao tomados) ---------------------------------------
        li   t6, 33
        beq  t2, t2, ok33
        j    falha
ok33:
        li   t6, 34
        beq  t1, t2, falha
        li   t6, 35
        bne  t1, t2, ok35
        j    falha
ok35:
        li   t6, 36
        bne  t2, t2, falha
        li   t6, 37
        blt  t1, t2, ok37
        j    falha
ok37:
        li   t6, 38
        blt  t2, t1, falha
        li   t6, 39
        bge  t2, t1, ok39
        j    falha
ok39:
        li   t6, 40
        bge  t2, t2, ok40
        j    falha
ok40:
        li   t6, 41
        bge  t1, t2, falha
        li   t6, 42
        bltu t2, t1, ok42
        j    falha
ok42:
        li   t6, 43
        bltu t1, t2, falha
        li   t6, 44
        bgeu t1, t2, ok44
        j    falha
ok44:
        li   t6, 45
        bgeu t2, t1, falha
        li   t6, 46       # laco com desvio para tras: soma 1..5
        li   t0, 0
        li   t4, 5
laco:   add  t0, t0, t4
        addi t4, t4, -1
        bne  t4, zero, laco
        li   t5, 15
        bne  t0, t5, falha
# ---- loads e stores ----------------------------------------------------------
        la   s0, buffer
        li   t6, 47
        sw   t1, 0(s0)
        lw   t0, 0(s0)
        li   t5, -7
        bne  t0, t5, falha
        li   t6, 48
        li   t4, 0x80
        sb   t4, 4(s0)
        lb   t0, 4(s0)
        li   t5, -128
        bne  t0, t5, falha
        li   t6, 49
        lbu  t0, 4(s0)
        li   t5, 128
        bne  t0, t5, falha
        li   t6, 50
        li   t4, 0x8001
        sh   t4, 8(s0)
        lh   t0, 8(s0)
        li   t5, -32767
        bne  t0, t5, falha
        li   t6, 51
        lhu  t0, 8(s0)
        li   t5, 32769
        bne  t0, t5, falha
        li   t6, 52
        li   t4, 0x11223344
        sw   t4, 12(s0)
        lbu  t0, 12(s0)
        li   t5, 0x44
        bne  t0, t5, falha
        li   t6, 53
        lbu  t0, 15(s0)
        li   t5, 0x11
        bne  t0, t5, falha
        li   t6, 54
        lhu  t0, 14(s0)
        li   t5, 0x1122
        bne  t0, t5, falha
        li   t6, 55
        addi s1, s0, 16
        lw   t0, -4(s1)
        li   t5, 0x11223344
        bne  t0, t5, falha
        li   t6, 56
        li   t4, 0x55
        sb   t4, 13(s0)
        lw   t0, 12(s0)
        li   t5, 0x11225544
        bne  t0, t5, falha
# ---- fence --------------------------------------------------------------------
        fence
# ---- sucesso ------------------------------------------------------------------
        la   a0, ok_msg
        li   a7, 4
        ecall
        li   a7, 10
        ecall

falha:  la   a0, falha_msg
        li   a7, 4
        ecall
        mv   a0, t6
        li   a7, 1
        ecall
        li   a0, 10
        li   a7, 11
        ecall
        mv   a0, t6
        li   a7, 93
        ecall
