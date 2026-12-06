# erro_memoria.asm -- o programa só pode acessar 0x0000..0x3FFF.
# O sw abaixo tenta escrever em 0x4000 (região do banco de registradores)
# e deve encerrar a simulação com ERRO de acesso à memória.
.text
        li   t0, 0x4000
        li   t1, 123
        sw   t1, 0(t0)          # ERRO: endereço fora da memória do programa
        li   a7, 10
        ecall
