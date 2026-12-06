// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  riscv_cpu.v -- ARQUIVO DO ALUNO (Passo 8)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module riscv_cpu (
    input  wire        clk,
    input  wire        rst,
    output wire        halt_ecall,
    output wire        halt_ebreak,
    output wire        illegal,
    output wire        fault,
    output wire [31:0] dbg_pc,
    output wire [31:0] dbg_instr
);
    // TODO: topo ESTRUTURAL. Instancie os módulos com os nomes OBRIGATÓRIOS
    //   u_pc, u_imem, u_control, u_immgen, u_regfile, u_alu, u_branch,
    //   u_next, u_lsu, u_dmem
    // e ligue-os conforme a Figura 1 da especificação. Bloqueie as escritas
    // (banco, memória e PC) quando illegal ou fault = 1.
    //
    // As instâncias abaixo existem apenas para o kit compilar: complete as
    // ligações das portas.
    pc_reg      u_pc      ();
    imem        u_imem    ();
    control     u_control ();
    immgen      u_immgen  ();
    regfile     u_regfile ();
    alu         u_alu     ();
    branch_unit u_branch  ();
    next_pc     u_next    ();
    lsu         u_lsu     ();
    dmem        u_dmem    ();

    assign halt_ecall  = 1'b0;
    assign halt_ebreak = 1'b0;
    assign illegal     = 1'b0;
    assign fault       = 1'b0;
    assign dbg_pc      = 32'd0;
    assign dbg_instr   = 32'd0;
endmodule
`default_nettype wire
