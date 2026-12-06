// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  alu.v -- ARQUIVO DO ALUNO (Passo 1)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module alu (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_op,     // ALU_ADD, ALU_SUB, ... (riscv_defs.vh)
    output reg  [31:0] result
);
    // Combinacional. Deslocamentos usam apenas b[4:0] (0 a 31).
    always @(*) begin
        result = 32'd0;                                        // padrão: evita latch
        case (alu_op)
            `ALU_ADD:  result = a + b;                         // transborda sem exceção
            `ALU_SUB:  result = a - b;
            `ALU_AND:  result = a & b;
            `ALU_OR:   result = a | b;
            `ALU_XOR:  result = a ^ b;
            `ALU_SLL:  result = a << b[4:0];
            `ALU_SRL:  result = a >> b[4:0];                   // completa com zeros
            `ALU_SRA:  result = $signed(a) >>> b[4:0];         // repete o bit de sinal
            `ALU_SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;  // com sinal
            `ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;                    // sem sinal
            default:   result = 32'd0;                         // código inválido
        endcase
    end
endmodule
`default_nettype wire
