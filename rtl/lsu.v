// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  lsu.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module lsu (
    input  wire [31:0] addr,       // nome OBRIGATÓRIO (lido pelo testbench do topo)
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] dmem_rdata,
    output wire        dmem_we,
    output reg  [3:0]  dmem_be,
    output reg  [31:0] dmem_wdata,
    output reg  [31:0] load_data,
    output wire        fault       // nome OBRIGATÓRIO
);
    // TODO: faixa 0x2000-0x3FFF e alinhamento (fault); byte enables e dado
    //       deslocado para os stores; seleção e extensão para os loads.
    assign dmem_we = 1'b0;
    assign fault   = 1'b0;
    always @(*) begin
        dmem_be = 4'b0000; dmem_wdata = 32'd0; load_data = 32'd0;
    end
endmodule
`default_nettype wire
