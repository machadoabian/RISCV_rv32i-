// ============================================================================
//  COMP0415 - tb_immgen.v -- testbench unitário do gerador de imediatos (Passo 3)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Cobertura: os 5 formatos (I, S, B, U, J) com imediatos positivos, negativos,
//  máximos e mínimos. Cada vetor é a palavra de máquina de uma instrução real
//  (anotada no nome do caso); o esperado foi calculado à mão.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_immgen;
    reg  [31:0] instr;
    reg  [2:0]  sel;
    wire [31:0] imm;
    integer erros = 0, testes = 0;

    immgen dut (.instr(instr), .imm_sel(sel), .imm(imm));

    task verifica(input [31:0] esperado, input [8*48-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (imm !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: instr=%h sel=%0d -> %h (esperado %h)",
                         nome, instr, sel, imm, esperado);
            end
        end
    endtask

    initial begin

        // Tipo I: addi, loads, jalr
        instr = 32'h7FF00093; sel = `IMM_I; verifica(32'h000007FF, "addi x1, x0, 2047 (maximo)");
        instr = 32'h80000093; sel = `IMM_I; verifica(32'hFFFFF800, "addi x1, x0, -2048 (minimo)");
        instr = 32'hFFF00093; sel = `IMM_I; verifica(32'hFFFFFFFF, "addi x1, x0, -1");
        instr = 32'h00500093; sel = `IMM_I; verifica(32'h00000005, "addi x1, x0, 5");
        instr = 32'hFFC42283; sel = `IMM_I; verifica(32'hFFFFFFFC, "lw x5, -4(x8)");
        instr = 32'h00008067; sel = `IMM_I; verifica(32'h00000000, "jalr x0, 0(x1)");

        // Tipo S: stores
        instr = 32'h7E21AFA3; sel = `IMM_S; verifica(32'h000007FF, "sw x2, 2047(x3) (maximo)");
        instr = 32'h8021A023; sel = `IMM_S; verifica(32'hFFFFF800, "sw x2, -2048(x3) (minimo)");
        instr = 32'hFE542E23; sel = `IMM_S; verifica(32'hFFFFFFFC, "sw x5, -4(x8)");
        instr = 32'h02110023; sel = `IMM_S; verifica(32'h00000020, "sb x1, 32(x2)");

        // Tipo B: desvios (imm[0] = 0)
        instr = 32'hFE000EE3; sel = `IMM_B; verifica(32'hFFFFFFFC, "beq x0, x0, -4 (exemplo da especificacao)");
        instr = 32'h80208063; sel = `IMM_B; verifica(32'hFFFFF000, "beq x1, x2, -4096 (minimo)");
        instr = 32'h7E208FE3; sel = `IMM_B; verifica(32'h00000FFE, "beq x1, x2, 4094 (maximo)");
        instr = 32'h00209463; sel = `IMM_B; verifica(32'h00000008, "bne x1, x2, 8");
        instr = 32'h0020C0E3; sel = `IMM_B; verifica(32'h00000800, "blt x1, x2, 2048 (bit 11)");

        // Tipo U: lui, auipc (12 zeros embaixo)
        instr = 32'hFFFFF0B7; sel = `IMM_U; verifica(32'hFFFFF000, "lui x1, 0xFFFFF");
        instr = 32'h800000B7; sel = `IMM_U; verifica(32'h80000000, "lui x1, 0x80000");
        instr = 32'h123450B7; sel = `IMM_U; verifica(32'h12345000, "lui x1, 0x12345");
        instr = 32'h7FFFF097; sel = `IMM_U; verifica(32'h7FFFF000, "auipc x1, 0x7FFFF");

        // Tipo J: jal (imm[0] = 0)
        instr = 32'h7FFFF0EF; sel = `IMM_J; verifica(32'h000FFFFE, "jal x1, 1048574 (maximo, +1 MiB - 2)");
        instr = 32'h800000EF; sel = `IMM_J; verifica(32'hFFF00000, "jal x1, -1048576 (minimo, -1 MiB)");
        instr = 32'hFFDFF06F; sel = `IMM_J; verifica(32'hFFFFFFFC, "jal x0, -4");
        instr = 32'h001000EF; sel = `IMM_J; verifica(32'h00000800, "jal x1, 2048 (bit 11)");

        // Mesma palavra, formatos diferentes: o formato vem do imm_sel,
        //      não do opcode. Com todos os bits em 1, cada formato monta um valor.
        instr = 32'hFFFFFFFF; sel = `IMM_I; verifica(32'hFFFFFFFF, "todos 1, formato I");
        instr = 32'hFFFFFFFF; sel = `IMM_S; verifica(32'hFFFFFFFF, "todos 1, formato S");
        instr = 32'hFFFFFFFF; sel = `IMM_B; verifica(32'hFFFFFFFE, "todos 1, formato B");
        instr = 32'hFFFFFFFF; sel = `IMM_U; verifica(32'hFFFFF000, "todos 1, formato U");
        instr = 32'hFFFFFFFF; sel = `IMM_J; verifica(32'hFFFFFFFE, "todos 1, formato J");

        // imm_sel inválido -> 0 (decisão de projeto: default do case)
        instr = 32'hFFFFFFFF; sel = 3'd7;   verifica(32'h00000000, "imm_sel invalido");

        if (erros == 0) $display("TESTE OK: tb_immgen (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_immgen (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
