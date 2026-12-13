# Processador RISC-V RV32I de ciclo único — COMP0415

**Aluno:** Ábian Machado
**Matrícula:** 202500032413
**Disciplina:** COMP0415 – Arquitetura de Computadores (UFS/DCOMP, 2026.2) – Prof. Calebe
**Simulador:** Icarus Verilog version 12.0 (devel) (s20150603-1539-g2693dd32b)
**Ambiente:** Windows + Git Bash (bash, make, grep, timeout)
**Github** Link do Github: https://github.com/machadoabian/RISCV_rv32i-.git


## Como executar

```
make                                       # compila o processador
make unit                                  # testbenches unitários (tb/unidade)
make integration                           # testbenches de integração (tb/integracao)
make test                                  # roda programas/*.hex e compara com os .esperado
make simulation PROG=programas/recursivo.hex   # programa recursivo (carrega o .dados.hex sozinho)
```

## Resultados

| Comando | Resultado |
|---|---|
| `make` | compila sem erros |
| `make unit` | 10 OK, 0 com falha |
| `make integration` | 2 OK, 0 com falha |
| `make test` | 6 OK, 0 com falha (autoteste, ebreak, erro_memoria, exemplo, fibonacci, recursivo) |

## Programa recursivo

`programas/recursivo.hex` + `programas/recursivo.dados.hex`: resolvedor de labirinto 8x8 por busca
em profundidade recursiva com backtracking (fonte em `recursivo.asm`, original em C em `labirinto.c`).
Imprime o labirinto resolvido (`*` = caminho, `x` = becos explorados) e o número de chamadas
recursivas (52). A saída no processador é idêntica à do RARS (configuração
"Compact, Text at Address 0").

## Observações

- **Testbench do topo (`tb/top/tb_riscv.v`):** o arquivo original não compilava nesta versão do
  Icarus (erro "`$sformatf` cannot be implicitly cast to the target type"). Com a permissão do
  professor, as 9 chamadas `desmontar = $sformatf(...)` foram trocadas por
  `$sformat(desmontar, ...)`, que tem o mesmo efeito. Também foi ajustada a detecção de fim de
  arquivo. Nenhuma outra alteração foi feita.
- **`make verificar`** falha porque o arquivo `kit.sha256` não veio no kit.
- **Integrações:** estão incluídas a Integração 1 (`tb_int_regfile_alu`, banco + ALU) e a
  Integração 4 (`tb_int_memoria`, LSU + memória de dados). As integrações 2 e 3 não foram feitas;
  os caminhos que elas cobririam (controle + datapath e busca/desvios) são exercitados pelo
  `make test`, em especial pelo `autoteste`.
- **`tb_control`** cobre todas as classes de instrução (R, I aritmético, load, store, branch, lui,
  auipc, jal, jalr, fence, ecall, ebreak) e 9 codificações inválidas, mas não as 40 instruções
  uma a uma.
- **Avisos esperados na compilação:** "timescale ... inherited from another file" (vem do
  `riscv_defs.vh`) e "`$readmemh`: Not enough words in the file" (os `.hex` são menores que a
  memória).
- **Uso de IA:** Usei o Claude (Anthropic) apenas como apoio: dúvidas,
  revisão do código que escrevi e auxilio na criação de algumas partes dos testbenches que me geraram duvidas. Todo o código foi
  testado com os comandos acima.
