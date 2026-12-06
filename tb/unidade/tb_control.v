// ============================================================================
//  COMP0415 - tb_control.v -- testbench unitário da unidade de controle (Passo 4)
//  Nome: Ábian Machado   Matrícula: 202500032413
//
//  Orientado a tabela: cada linha é uma instrução (palavra de máquina + nome em
//  Assembly) e a palavra de controle esperada, tirada da Tabela da Seção 7.
//  A tarefa compara TODOS os sinais de uma vez; em caso de erro, imprime o
//  nome da instrução e a palavra obtida x esperada.
//  Cobre todas as classes (R, I aritm., load, store, branch, lui, auipc, jal,
//  jalr, fence, ecall, ebreak) e 9 codificações inválidas.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_control;
    reg  [31:0] instr;
    wire        reg_write, bsel, mem_read, mem_write, branch, jal, jalr;
    wire        is_ecall, is_ebreak, illegal;
    wire [1:0]  asel, wb_sel;
    wire [3:0]  alu_op;
    wire [2:0]  imm_sel;
    integer erros = 0, testes = 0;

    control dut (.instr(instr), .reg_write(reg_write), .asel(asel), .bsel(bsel),
                 .alu_op(alu_op), .imm_sel(imm_sel), .mem_read(mem_read),
                 .mem_write(mem_write), .wb_sel(wb_sel), .branch(branch), .jal(jal),
                 .jalr(jalr), .is_ecall(is_ecall), .is_ebreak(is_ebreak),
                 .illegal(illegal));

    // palavra de controle obtida (21 bits), na ordem das colunas da tabela
    wire [20:0] obtido = {reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write,
                          wb_sel, branch, jal, jalr, is_ecall, is_ebreak, illegal};

    // aplica a instrução e compara a palavra inteira com o esperado
    task verifica(input [31:0] w,
                  input rw, input [1:0] as, input bs, input [3:0] op, input [2:0] im,
                  input mr, input mw, input [1:0] wb,
                  input br, input j, input jr, input ec, input eb, input il,
                  input [8*40-1:0] nome);
        reg [20:0] esperado;
        begin
            instr = w;
            esperado = {rw, as, bs, op, im, mr, mw, wb, br, j, jr, ec, eb, il};
            #1 testes = testes + 1;
            if (obtido !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s (%h):", nome, w);
                $display("   rw asel bsel op imm mr mw wb br jal jalr ec eb ill");
                $display("   obtido   %b %b %b %b %b %b %b %b %b %b %b %b %b %b",
                         reg_write, asel, bsel, alu_op, imm_sel, mem_read, mem_write,
                         wb_sel, branch, jal, jalr, is_ecall, is_ebreak, illegal);
                $display("   esperado %b %b %b %b %b %b %b %b %b %b %b %b %b %b",
                         rw, as, bs, op, im, mr, mw, wb, br, j, jr, ec, eb, il);
            end
        end
    endtask

    initial begin
        //        instrução      rw asel        bsel       alu_op     imm_sel mr mw wb_sel  br jal jalr ec eb ill
        // ---- tipo R ---------------------------------------------------------------------------------
        verifica(32'h002081B3, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "add x3, x1, x2");
        verifica(32'h402081B3, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_SUB,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "sub x3, x1, x2");
        verifica(32'h4020D1B3, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_SRA,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "sra x3, x1, x2");
        verifica(32'h0020B1B3, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_SLTU, `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "sltu x3, x1, x2");
        verifica(32'h0020F1B3, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_AND,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "and x3, x1, x2");
        // ---- tipo I aritmético ----------------------------------------------------------------------
        verifica(32'h00500093, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "addi x1, x0, 5");
        verifica(32'h00113093, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_SLTU, `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "sltiu x1, x2, 1");
        verifica(32'h00311093, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_SLL,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "slli x1, x2, 3");
        verifica(32'h40315093, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_SRA,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "srai x1, x2, 3");
        // ---- loads ----------------------------------------------------------------------------------
        verifica(32'hFFC42283, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_I, 1, 0, `WB_MEM, 0, 0, 0, 0, 0, 0, "lw x5, -4(x8)");
        verifica(32'h00144283, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_I, 1, 0, `WB_MEM, 0, 0, 0, 0, 0, 0, "lbu x5, 1(x8)");
        // ---- stores ---------------------------------------------------------------------------------
        verifica(32'hFE542E23, 0, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_S, 0, 1, `WB_ALU, 0, 0, 0, 0, 0, 0, "sw x5, -4(x8)");
        verifica(32'h005400A3, 0, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_S, 0, 1, `WB_ALU, 0, 0, 0, 0, 0, 0, "sb x5, 1(x8)");
        // ---- desvios --------------------------------------------------------------------------------
        verifica(32'hFE000EE3, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_B, 0, 0, `WB_ALU, 1, 0, 0, 0, 0, 0, "beq x0, x0, -4");
        verifica(32'h0020F463, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_B, 0, 0, `WB_ALU, 1, 0, 0, 0, 0, 0, "bgeu x1, x2, 8");
        // ---- U, saltos, sistema ---------------------------------------------------------------------
        verifica(32'h123450B7, 1, `ASEL_ZERO, `BSEL_IMM, `ALU_ADD,  `IMM_U, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "lui x1, 0x12345");
        verifica(32'h12345097, 1, `ASEL_PC,   `BSEL_IMM, `ALU_ADD,  `IMM_U, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "auipc x1, 0x12345");
        verifica(32'h001000EF, 1, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_J, 0, 0, `WB_PC4, 0, 1, 0, 0, 0, 0, "jal x1, 2048");
        verifica(32'h00008067, 1, `ASEL_RS1,  `BSEL_IMM, `ALU_ADD,  `IMM_I, 0, 0, `WB_PC4, 0, 0, 1, 0, 0, 0, "jalr x0, 0(x1)");
        verifica(32'h0FF0000F, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 0, "fence");
        verifica(32'h00000073, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 1, 0, 0, "ecall");
        verifica(32'h00100073, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 1, 0, "ebreak");
        // ---- inválidas: todos os sinais em 0 e illegal = 1 ------------------------------------------
        verifica(32'h00000000, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV palavra zero");
        verifica(32'h022081B3, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV mul (funct7=0000001)");
        verifica(32'h402091B3, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV sll com funct7=0100000");
        verifica(32'h20315093, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV srai com imm[11:5] errado");
        verifica(32'h00043283, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV load funct3=011");
        verifica(32'h00543023, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV store funct3=011");
        verifica(32'h0020A463, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV branch funct3=010");
        verifica(32'h00009067, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV jalr funct3=001");
        verifica(32'h00200073, 0, `ASEL_RS1,  `BSEL_RS2, `ALU_ADD,  `IMM_I, 0, 0, `WB_ALU, 0, 0, 0, 0, 0, 1, "INV system 0x00200073");

        if (erros == 0) $display("TESTE OK: tb_control (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_control (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
