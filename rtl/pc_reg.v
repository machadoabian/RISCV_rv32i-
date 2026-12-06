// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  pc_reg.v -- ARQUIVO DO ALUNO (Passo 5)
//  Nome: Ábian Machado  Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module pc_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire [31:0] next_pc,
    output reg  [31:0] pc
);
    // TODO: reset síncrono em 0; atualiza na borda se en = 1.
    always @(posedge clk) begin
    if(rst)begin

    pc <= 32'd0;
       
    end    
    else if(en)
    pc <= next_pc;
       
    end
endmodule
`default_nettype wire
