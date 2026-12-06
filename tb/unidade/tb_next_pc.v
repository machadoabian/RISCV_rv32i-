// ============================================================================
//  COMP0415 - tb_next_pc.v -- testbench unitário do próximo PC (Passo 5)
//  Nome: Ábian Machado   Matrícula: 202500032413
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_next_pc;
    reg  [31:0] pc, imm, alu_result;
    reg         branch, take, jal, jalr;
    wire [31:0] pc_plus4, npc;
    integer erros = 0, testes = 0;

    next_pc dut (.pc(pc), .imm(imm), .alu_result(alu_result),
                 .branch(branch), .take(take), .jal(jal), .jalr(jalr),
                 .pc_plus4(pc_plus4), .next_pc(npc));

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (npc !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: pc=%h imm=%h alu=%h br=%b take=%b jal=%b jalr=%b -> %h (esperado %h)",
                         nome, pc, imm, alu_result, branch, take, jal, jalr, npc, esperado);
            end
        end
    endtask

    initial begin
        // Todos os 7 sinais são definidos em cada caso, para nenhum
        // valor do caso anterior "vazar" para o seguinte.
        //    pc             imm            alu_result      br         take       jal       jalr
        // 1) sequencial: nenhum desvio/salto -> pc + 4
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 0; take = 0; jal = 0; jalr = 0;
        verifica(32'h104, "sequencial");

        // 2) desvio tomado -> pc + imm
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 1; take = 1; jal = 0; jalr = 0;
        verifica(32'h120, "desvio tomado");

        // 3) desvio NAO tomado -> pc + 4
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 1; take = 0; jal = 0; jalr = 0;
        verifica(32'h104, "desvio nao tomado");

        // 4) jal -> pc + imm
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 0; take = 0; jal = 1; jalr = 0;
        verifica(32'h120, "jal");

        // 5) jalr com destino impar -> alu_result com o bit 0 zerado
        pc = 32'h100; imm = 32'h20; alu_result = 32'h2005; branch = 0; take = 0; jal = 0; jalr = 1;
        verifica(32'h2004, "jalr destino impar");

        // 6) take = 1 sem branch (ex.: um add) -> pc + 4: o take sozinho não desvia
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 0; take = 1; jal = 0; jalr = 0;
        verifica(32'h104, "take sem branch");

        // 7) desvio para trás (imm negativo) -> 0x100 - 8 = 0xF8
        pc = 32'h100; imm = -8;     alu_result = 32'h0;    branch = 1; take = 1; jal = 0; jalr = 0;
        verifica(32'hF8, "desvio para tras");

        // 8) pc_plus4 também é saída (usada no write-back de jal/jalr)
        pc = 32'h100; imm = 32'h20; alu_result = 32'h0;    branch = 0; take = 0; jal = 1; jalr = 0;
        #1 testes = testes + 1;
        if (pc_plus4 !== 32'h104) begin
            erros = erros + 1;
            $display("ERRO pc_plus4: pc=%h -> %h (esperado 00000104)", pc, pc_plus4);
        end

        if (erros == 0) $display("TESTE OK: tb_next_pc (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_next_pc (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
