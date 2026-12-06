// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  next_pc.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module next_pc (
    input  wire [31:0] pc,
    input  wire [31:0] imm,
    input  wire [31:0] alu_result,
    input  wire        branch,
    input  wire        take,
    input  wire        jal,
    input  wire        jalr,
    output wire [31:0] pc_plus4,
    output wire [31:0] next_pc
);
    // TODO: jalr -> alu_result & ~1; jal ou (branch e take) -> pc + imm; senão pc + 4.
    assign pc_plus4 = 32'd0;
    assign next_pc  = 32'd0;
endmodule
`default_nettype wire
