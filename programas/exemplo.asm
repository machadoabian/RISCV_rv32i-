# exemplo.asm -- exemplo da Seção 8 da especificação (sem .data).
# Soma 5 + 10, grava o resultado em 0x00002000 e lê de volta em x5.
# Termina ao encontrar a palavra 0x00000000 (fim do programa).
.text
        addi x1, x0, 5          # x1 = 5
        addi x2, x0, 10         # x2 = 10
        add  x3, x1, x2         # x3 = 15
        lui  x4, 2              # x4 = 0x00002000 (início do .data)
        sw   x3, 0(x4)          # M[0x2000] = 15
        lw   x5, 0(x4)          # x5 = 15
