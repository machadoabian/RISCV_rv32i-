// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  dmem.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [3:0]  be,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO; mem[i] = endereço 0x2000 + 4i

    // TODO: leitura combinacional de mem[addr[12:2]]; escrita na borda apenas
    //       dos bytes com be[k] = 1.
    assign rdata = 32'd0;
endmodule
`default_nettype wire
