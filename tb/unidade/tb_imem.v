// ============================================================================
//  COMP0415 - tb_imem.v -- testbench unitário da memória de instruções (Passo 6)
//  Nome: Ábian Machado   Matrícula: 202500032413
//
//  Carrega programas/exemplo.hex (6 palavras) direto em dut.mem e confere:
//  leitura de cada palavra, fault em 0x2000 (fora de .text) e em 0x0002
//  (desalinhado). O Makefile roda os testbenches a partir da pasta kit_aluno,
//  por isso o caminho do .hex é relativo a ela.
//
//  Conteúdo de exemplo.hex (endereço : palavra):
//     0x00: 00500093    0x04: 00a00113    0x08: 002081b3
//     0x0C: 00002237    0x10: 00322023    0x14: 00022283
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_imem;
    reg  [31:0] addr;
    wire [31:0] instr;
    wire        fault;
    integer erros = 0, testes = 0;

    imem dut (.addr(addr), .instr(instr), .fault(fault));

    // confere a instrução lida e o fault do endereço atual
    task verifica(input [31:0] esp_instr, input esp_fault, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (instr !== esp_instr || fault !== esp_fault) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> instr=%h fault=%b (esperado instr=%h fault=%b)",
                         nome, addr, instr, fault, esp_instr, esp_fault);
            end
        end
    endtask

    // confere só o fault (para endereços onde a instrução lida não importa,
    // por exemplo posições nunca carregadas, que devolvem x)
    task verifica_fault(input esp_fault, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (fault !== esp_fault) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> fault=%b (esperado %b)",
                         nome, addr, fault, esp_fault);
            end
        end
    endtask

    initial begin
        // carga do programa 
        $readmemh("programas/exemplo.hex", dut.mem);

        // 1) as 6 palavras carregadas, fault = 0
        addr = 32'h00; verifica(32'h00500093, 0, "palavra 0 (addi x1, x0, 5)");
        addr = 32'h04; verifica(32'h00a00113, 0, "palavra 1 (addi x2, x0, 10)");
        addr = 32'h08; verifica(32'h002081b3, 0, "palavra 2 (add x3, x1, x2)");
        addr = 32'h0C; verifica(32'h00002237, 0, "palavra 3 (lui x4, 2)");
        addr = 32'h10; verifica(32'h00322023, 0, "palavra 4 (sw x3, 0(x4))");
        addr = 32'h14; verifica(32'h00022283, 0, "palavra 5 (lw x5, 0(x4))");

        // 2) limites da faixa de .text (nada carregado ali: so o fault importa)
        addr = 32'h1FFC; verifica_fault(0, "ultima posicao valida (0x1FFC)");
        addr = 32'h2000; verifica_fault(1, "primeiro fora de .text (0x2000)");
        addr = 32'h2004; verifica_fault(1, "fora de .text (0x2004)");
        addr = 32'hFFFFFFFC; verifica_fault(1, "endereco muito alto");

        // 3) desalinhado dentro da faixa: so o fault importa
        addr = 32'h0001; verifica_fault(1, "desalinhado 0x0001");
        addr = 32'h0002; verifica_fault(1, "desalinhado 0x0002");
        addr = 32'h0003; verifica_fault(1, "desalinhado 0x0003");
        addr = 32'h0006; verifica_fault(1, "desalinhado 0x0006");

        // 4) desalinhado e fora da faixa
        addr = 32'h2002; verifica_fault(1, "desalinhado e fora (0x2002)");

        // 5) volta a um endereco alinhado: fault zera e a leitura funciona
        addr = 32'h08; verifica(32'h002081b3, 0, "volta ao alinhado (0x08)");

        if (erros == 0) $display("TESTE OK: tb_imem (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_imem (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
