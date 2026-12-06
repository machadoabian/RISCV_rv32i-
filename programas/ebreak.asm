# ebreak.asm -- ebreak encerra a simulação; o PC permanece no ebreak.
.text
        li   s0, 42
        ebreak
        li   s0, 0              # não deve ser executada
