// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  next_pc.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: Ábian Machado Matrícula: 202500032413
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
    assign pc_plus4 = pc + 32'd4;
    assign next_pc = jalr ? (alu_result & ~32'd1) : ((jal | (branch && take))? pc + imm : (pc_plus4));
    

    

endmodule
`default_nettype wire
