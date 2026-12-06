// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  branch_unit.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: Ábian Machado   Matrícula: 202500032413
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
        case(funct3)
        3'b000 : take = (a == b); //beq
        3'b001 : take = (a != b); //bne
        3'b100 : take = ($signed(a) < $signed(b)); //blt
        3'b101 : take = ($signed(a) >= $signed(b)); //bge
        3'b110 : take = (a < b); //bltu
        3'b111 : take = (a >= b); //bgeu
        default : take = 1'b0; // ---- Sinal padrão para contemplar os restos dos bits 
        endcase


    end
endmodule
`default_nettype wire
