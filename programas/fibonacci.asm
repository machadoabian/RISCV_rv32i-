# fibonacci.asm -- exemplo de programa RECURSIVO (como o do trabalho anterior).
# Calcula fib(15) = 610 com duas chamadas recursivas por nível, usando a pilha.
.data
msg:       .asciz "fib(15) = "
           .align 2
resultado: .word 0

.text
main:
        li   a0, 15
        call fib                # a0 = fib(15)
        la   t0, resultado
        sw   a0, 0(t0)          # guarda o resultado em .data
        mv   s0, a0
        la   a0, msg
        li   a7, 4              # imprime a string
        ecall
        mv   a0, s0
        li   a7, 1              # imprime o inteiro
        ecall
        li   a0, 10
        li   a7, 11             # imprime '\n'
        ecall
        li   a7, 10             # encerra
        ecall

# int fib(int n) { return n < 2 ? n : fib(n-1) + fib(n-2); }
fib:
        li   t0, 2
        blt  a0, t0, fib_fim    # caso base: retorna n
        addi sp, sp, -12        # empilha ra, s0 e n
        sw   ra, 8(sp)
        sw   s0, 4(sp)
        sw   a0, 0(sp)
        addi a0, a0, -1
        call fib                # fib(n-1)
        mv   s0, a0
        lw   a0, 0(sp)
        addi a0, a0, -2
        call fib                # fib(n-2)
        add  a0, a0, s0
        lw   s0, 4(sp)          # desempilha
        lw   ra, 8(sp)
        addi sp, sp, 12
fib_fim:
        ret
