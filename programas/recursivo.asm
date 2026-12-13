# =============================================================================
#  labirinto.asm -- Resolvedor de labirinto por busca em profundidade RECURSIVA
#  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
#  Autor: Ábian Machado   Matrícula: 202500032413
#  Tradução manual para RV32I do programa labirinto.c
#
#  ENUNCIADO: dado um labirinto 8x8 ('#' parede, '.' livre, 'S' entrada,
#  'E' saída), encontrar um caminho de S até E andando na horizontal e na
#  vertical. Imprime o labirinto resolvido ('*' = caminho, 'x' = beco
#  explorado e abandonado) e o número de chamadas recursivas.
#
#  RARS: Settings > Memory Configuration > "Compact, Text at Address 0"
#        (.text em 0x0000, .data em 0x2000, sp = 0x3FFC)
#
#  Convenção de chamada de resolve(lin, col):
#     entrada: a0 = lin, a1 = col      saída: a0 = 1 (achou E) ou 0
#     s0 = lin, s1 = col, s2 = endereço da casa (preservados na pilha)
#  Códigos ASCII usados: '#'=35  '*'=42  '.'=46  'E'=69  'S'=83  'x'=120
# =============================================================================

        .data                           # segmento de dados (começa em 0x2000)
chamadas:
        .word   0                       # contador global de chamadas de resolve
lab:                                    # labirinto: 8 linhas de 8 chars + '\n'
        .ascii  "########\n"            # linha 0 (índices  0..8 )
        .ascii  "#S..#..#\n"            # linha 1 (índices  9..17), S em (1,1)
        .ascii  "#.#.#.##\n"            # linha 2 (índices 18..26)
        .ascii  "#.#...##\n"            # linha 3 (índices 27..35)
        .ascii  "#.####.#\n"            # linha 4 (índices 36..44)
        .ascii  "#...#..#\n"            # linha 5 (índices 45..53)
        .ascii  "###...E#\n"            # linha 6 (índices 54..62), E em (6,6)
        .asciz  "########\n"            # linha 7 (índices 63..71) + '\0' final
msg_lab:
        .asciz  "Labirinto:\n"          # título do mapa original
msg_ok:
        .asciz  "\nCaminho encontrado:\n"   # título quando há solução
msg_falha:
        .asciz  "\nSem saida:\n"        # título quando não há solução
msg_cham:
        .asciz  "Chamadas recursivas: " # rótulo do contador

        .text                           # segmento de código (começa em 0x0000)
# -----------------------------------------------------------------------------
#  main: imprime o labirinto, chama resolve(1, 1) e imprime o resultado
# -----------------------------------------------------------------------------
main:
        la      a0, msg_lab             # a0 = endereço de "Labirinto:\n"
        li      a7, 4                   # serviço 4 = imprimir string
        ecall                           # printf("Labirinto:\n")
        la      a0, lab                 # a0 = endereço do labirinto
        li      a7, 4                   # serviço 4 = imprimir string
        ecall                           # imprime o mapa inteiro de uma vez

        la      t0, lab                 # t0 = &lab[0]
        li      t1, 46                  # t1 = '.'
        sb      t1, 10(t0)              # lab[1*9+1] = '.' (S vira casa livre)

        li      a0, 1                   # a0 = lin de S
        li      a1, 1                   # a1 = col de S
        jal     ra, resolve             # a0 = resolve(1, 1)
        mv      s0, a0                  # s0 = achou (guarda o resultado)

        la      t0, lab                 # t0 = &lab[0]
        li      t1, 83                  # t1 = 'S'
        sb      t1, 10(t0)              # lab[1*9+1] = 'S' (devolve a entrada)

        beq     s0, zero, sem_saida     # se achou == 0, vai para "sem saída"
        la      a0, msg_ok              # a0 = "\nCaminho encontrado:\n"
        j       imprime                 # pula para a impressão
sem_saida:
        la      a0, msg_falha           # a0 = "\nSem saida:\n"
imprime:
        li      a7, 4                   # serviço 4 = imprimir string
        ecall                           # imprime o título escolhido
        la      a0, lab                 # a0 = labirinto (agora resolvido)
        li      a7, 4                   # serviço 4 = imprimir string
        ecall                           # imprime o mapa com '*' e 'x'

        la      a0, msg_cham            # a0 = "Chamadas recursivas: "
        li      a7, 4                   # serviço 4 = imprimir string
        ecall                           # imprime o rótulo
        la      t0, chamadas            # t0 = &chamadas
        lw      a0, 0(t0)               # a0 = chamadas
        li      a7, 1                   # serviço 1 = imprimir inteiro
        ecall                           # imprime o número de chamadas
        li      a0, 10                  # a0 = '\n'
        li      a7, 11                  # serviço 11 = imprimir caractere
        ecall                           # pula linha

        li      a7, 10                  # serviço 10 = encerrar
        ecall                           # fim do programa

# -----------------------------------------------------------------------------
#  resolve(lin, col): 1 se existe caminho de (lin, col) até 'E', senão 0
# -----------------------------------------------------------------------------
resolve:
        la      t0, chamadas            # t0 = &chamadas
        lw      t1, 0(t0)               # t1 = chamadas
        addi    t1, t1, 1               # t1 = chamadas + 1
        sw      t1, 0(t0)               # chamadas++

        # caso base 1: fora do mapa. Comparação SEM sinal: um índice negativo
        # vira um número enorme, então "lin >= 8" já cobre "lin < 0".
        li      t0, 8                   # t0 = N
        bgeu    a0, t0, ret_0           # se lin < 0 ou lin >= 8, retorna 0
        bgeu    a1, t0, ret_0           # se col < 0 ou col >= 8, retorna 0

        # endereço da casa = lab + lin*9 + col  (lin*9 = lin*8 + lin, sem mul)
        slli    t1, a0, 3               # t1 = lin * 8
        add     t1, t1, a0              # t1 = lin * 9
        add     t1, t1, a1              # t1 = lin * 9 + col
        la      t2, lab                 # t2 = &lab[0]
        add     t1, t1, t2              # t1 = &lab[lin*9 + col]
        lbu     t3, 0(t1)               # t3 = c = lab[lin*9 + col]

        li      t4, 69                  # t4 = 'E'
        beq     t3, t4, ret_1           # caso base 2: chegou na saída -> 1
        li      t4, 46                  # t4 = '.'
        bne     t3, t4, ret_0           # caso base 3: parede/visitado -> 0

        # caso recursivo: só aqui a função usa a pilha
        addi    sp, sp, -16             # abre o quadro de 16 bytes
        sw      ra, 12(sp)              # salva o endereço de retorno
        sw      s0, 8(sp)               # salva s0 de quem chamou
        sw      s1, 4(sp)               # salva s1 de quem chamou
        sw      s2, 0(sp)               # salva s2 de quem chamou
        mv      s0, a0                  # s0 = lin (sobrevive às chamadas)
        mv      s1, a1                  # s1 = col (sobrevive às chamadas)
        mv      s2, t1                  # s2 = endereço da casa (não recalcula)

        li      t0, 42                  # t0 = '*'
        sb      t0, 0(s2)               # marca a casa como caminho

        mv      a0, s0                  # a0 = lin
        addi    a1, s1, 1               # a1 = col + 1
        jal     ra, resolve             # tenta a DIREITA
        bne     a0, zero, fim_resolve   # achou -> retorna 1 (a0 já vale 1)

        addi    a0, s0, 1               # a0 = lin + 1
        mv      a1, s1                  # a1 = col
        jal     ra, resolve             # tenta BAIXO
        bne     a0, zero, fim_resolve   # achou -> retorna 1

        mv      a0, s0                  # a0 = lin
        addi    a1, s1, -1              # a1 = col - 1
        jal     ra, resolve             # tenta a ESQUERDA
        bne     a0, zero, fim_resolve   # achou -> retorna 1

        addi    a0, s0, -1              # a0 = lin - 1
        mv      a1, s1                  # a1 = col
        jal     ra, resolve             # tenta CIMA
        bne     a0, zero, fim_resolve   # achou -> retorna 1

        li      t0, 120                 # t0 = 'x'
        sb      t0, 0(s2)               # backtracking: marca como beco
        li      a0, 0                   # nenhum vizinho chegou: retorna 0

fim_resolve:
        lw      s2, 0(sp)               # restaura s2
        lw      s1, 4(sp)               # restaura s1
        lw      s0, 8(sp)               # restaura s0
        lw      ra, 12(sp)              # restaura o endereço de retorno
        addi    sp, sp, 16              # fecha o quadro
        ret                             # volta para quem chamou

ret_0:
        li      a0, 0                   # caso base: retorna 0 (sem usar pilha)
        ret                             # volta para quem chamou
ret_1:
        li      a0, 1                   # caso base: retorna 1 (sem usar pilha)
        ret                             # volta para quem chamou
