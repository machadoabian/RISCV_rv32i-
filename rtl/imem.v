// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  imem.v -- ARQUIVO DO ALUNO (Passo 6)
//  Nome: Ábian Machado  Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module imem (
    input  wire [31:0] addr,
    output wire [31:0] instr,
    output wire        fault
);
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO (carregada pelo testbench)

    // TODO: instr = mem[addr[12:2]]; fault se addr > `TEXT_LAST ou desalinhado.
    assign instr = mem[addr[12:2]];
    assign fault = (addr > `TEXT_LAST) || (addr[1:0] != 2'b00) ; 


endmodule
`default_nettype wire
