// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  branch_unit.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module branch_unit (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [2:0]  funct3,
    output reg         take
);
    // TODO: beq, bne, blt, bge (com sinal), bltu, bgeu (sem sinal).
    always @(*) begin
        take = 1'b0;
    end
endmodule
`default_nettype wire
