// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  immgen.v -- ARQUIVO DO ALUNO (Passo 3)
//  Nome: Ábian Machado Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module immgen (
    input  wire [31:0] instr,
    input  wire [2:0]  imm_sel,    // IMM_I, IMM_S, IMM_B, IMM_U, IMM_J
    output reg  [31:0] imm
);
    // TODO: tabela do Passo 3 (extensão de sinal pelo bit 31).
    always @(*) begin
        imm = 32'd0;
        case(imm_sel)
        `IMM_I : imm = {{20{instr[31]}}, instr[31:20]};
        `IMM_S : imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
        `IMM_B : imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
        `IMM_U : imm = {instr[31:12], 12'b0};
        `IMM_J : imm = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
        default : imm = 32'd0;
        endcase
    end 
endmodule
`default_nettype wire
