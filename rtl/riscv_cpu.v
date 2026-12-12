// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  riscv_cpu.v -- ARQUIVO DO ALUNO (Passo 8)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
//
//  Topo ESTRUTURAL do processador de ciclo único (Figura 1). Só instancia os
//  módulos e faz a ligação, mais os muxes de entrada da ALU (A e B) e o mux de
//  write-back. As escritas (banco, memória de dados e PC) são bloqueadas
//  quando illegal ou fault = 1, para o estado não mudar numa instrução com erro.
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
    // ---- sinais internos ----------------------------------------------------
    // busca
    wire [31:0] pc, npc, pc_plus4, instr;
    wire        imem_fault;
    // controle
    wire        reg_write, bsel, mem_read, mem_write, branch, jal, jalr;
    wire        is_ecall, is_ebreak, ctl_illegal;
    wire [1:0]  asel, wb_sel;
    wire [3:0]  alu_op;
    wire [2:0]  imm_sel;
    // datapath
    wire [31:0] imm, rd1, rd2, alu_a, alu_b, alu_result, wb_data;
    wire        take;
    // memória de dados
    wire        lsu_we, lsu_fault;
    wire [3:0]  dmem_be;
    wire [31:0] dmem_wdata, dmem_rdata, load_data;

    // ---- erro e bloqueio de escritas ------------------------------------------
    assign illegal = ctl_illegal;
    assign fault   = imem_fault | lsu_fault;           // busca ou load/store
    wire   bloqueia = illegal | fault;

    // ---- busca: PC + memória de instruções ------------------------------------
    pc_reg u_pc (
        .clk(clk), .rst(rst),
        .en(~bloqueia),                                // PC congela com erro
        .next_pc(npc), .pc(pc));

    imem u_imem (.addr(pc), .instr(instr), .fault(imem_fault));

    // ---- decodificação -----------------------------------------------------------
    control u_control (
        .instr(instr),
        .reg_write(reg_write), .asel(asel), .bsel(bsel), .alu_op(alu_op),
        .imm_sel(imm_sel), .mem_read(mem_read), .mem_write(mem_write),
        .wb_sel(wb_sel), .branch(branch), .jal(jal), .jalr(jalr),
        .is_ecall(is_ecall), .is_ebreak(is_ebreak), .illegal(ctl_illegal));

    immgen u_immgen (.instr(instr), .imm_sel(imm_sel), .imm(imm));

    regfile u_regfile (
        .clk(clk), .rst(rst),
        .we(reg_write & ~bloqueia),                    // banco não escreve com erro
        .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]),
        .wd(wb_data), .rd1(rd1), .rd2(rd2));

    // ---- execução: muxes A/B + ALU ----------------------------------------------
    assign alu_a = (asel == `ASEL_PC)   ? pc    :
                   (asel == `ASEL_ZERO) ? 32'd0 :
                                          rd1;          // ASEL_RS1
    assign alu_b = (bsel == `BSEL_IMM)  ? imm   : rd2;

    alu u_alu (.a(alu_a), .b(alu_b), .alu_op(alu_op), .result(alu_result));

    // ---- desvios e próximo PC ---------------------------------------------------
    branch_unit u_branch (.a(rd1), .b(rd2), .funct3(instr[14:12]), .take(take));

    next_pc u_next (
        .pc(pc), .imm(imm), .alu_result(alu_result),
        .branch(branch), .take(take), .jal(jal), .jalr(jalr),
        .pc_plus4(pc_plus4), .next_pc(npc));

    // ---- memória de dados ---------------------------------------------------------
    lsu u_lsu (
        .addr(alu_result), .store_data(rd2), .funct3(instr[14:12]),
        .mem_read(mem_read), .mem_write(mem_write), .dmem_rdata(dmem_rdata),
        .dmem_we(lsu_we), .dmem_be(dmem_be), .dmem_wdata(dmem_wdata),
        .load_data(load_data), .fault(lsu_fault));

    dmem u_dmem (
        .clk(clk),
        .we(lsu_we & ~bloqueia),                       // memória não escreve com erro
        .be(dmem_be), .addr(alu_result),
        .wdata(dmem_wdata), .rdata(dmem_rdata));

    // ---- write-back -----------------------------------------------------------------
    assign wb_data = (wb_sel == `WB_MEM) ? load_data :
                     (wb_sel == `WB_PC4) ? pc_plus4  :
                                           alu_result;  // WB_ALU

    // ---- sinais de parada e depuração ------------------------------------------------
    assign halt_ecall  = is_ecall;                     // ecall é tratado como nop (pc + 4)
    assign halt_ebreak = is_ebreak;
    assign dbg_pc      = pc;
    assign dbg_instr   = instr;
endmodule
`default_nettype wire
