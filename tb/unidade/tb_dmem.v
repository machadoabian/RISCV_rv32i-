// ============================================================================
//  COMP0415 - tb_dmem.v -- testbench unitário da memória de dados (Passo 7)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Cobertura: escrita da palavra inteira; escrita parcial com cada be
//  (um byte por vez e meias palavras), conferindo a palavra resultante;
//  we = 0 não altera; leitura antes/depois da borda; mapeamento dos
//  endereços 0x2000 -> mem[0] e 0x3FFC -> mem[2047].
//  Entradas mudam na borda de descida; conferência logo após a de subida.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_dmem;
    reg         clk = 0, we;
    reg  [3:0]  be;
    reg  [31:0] addr, wdata;
    wire [31:0] rdata;
    integer erros = 0, testes = 0;

    dmem dut (.clk(clk), .we(we), .be(be), .addr(addr), .wdata(wdata), .rdata(rdata));

    always #5 clk = ~clk;

    task confere(input [31:0] obtido, input [31:0] esperado, input [8*32-1:0] nome);
        begin
            testes = testes + 1;
            if (obtido !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> %h (esperado %h)", nome, addr, obtido, esperado);
            end
        end
    endtask

    // escreve na próxima borda e confere a palavra lida logo depois
    task escreve(input [31:0] a, input [3:0] b, input [31:0] d,
                 input [31:0] esperado, input [8*32-1:0] nome);
        begin
            @(negedge clk); we = 1; addr = a; be = b; wdata = d;
            @(posedge clk); #1 we = 0;
            #1 confere(rdata, esperado, nome);
        end
    endtask

    initial begin
        we = 0; be = 4'b0000; addr = 32'h2000; wdata = 0;

        // 1) palavra inteira
        escreve(32'h2000, 4'b1111, 32'h11223344, 32'h11223344, "sw 0x2000");

        // 2) um byte por vez, partindo de zero
        escreve(32'h2004, 4'b1111, 32'h00000000, 32'h00000000, "zera 0x2004");
        escreve(32'h2004, 4'b0001, 32'hAAAAAAAA, 32'h000000AA, "be=0001");
        escreve(32'h2004, 4'b0010, 32'hBBBBBBBB, 32'h0000BBAA, "be=0010");
        escreve(32'h2004, 4'b0100, 32'hCCCCCCCC, 32'h00CCBBAA, "be=0100");
        escreve(32'h2004, 4'b1000, 32'hDDDDDDDD, 32'hDDCCBBAA, "be=1000");

        // 3) meias palavras
        escreve(32'h2008, 4'b1111, 32'h00000000, 32'h00000000, "zera 0x2008");
        escreve(32'h2008, 4'b0011, 32'h12345678, 32'h00005678, "be=0011");
        escreve(32'h2008, 4'b1100, 32'h12345678, 32'h12345678, "be=1100");

        // 4) be = 0000 com we = 1: nada muda
        escreve(32'h2008, 4'b0000, 32'hFFFFFFFF, 32'h12345678, "be=0000");

        // 5) we = 0: nada muda, mesmo com be = 1111
        @(negedge clk); we = 0; addr = 32'h2000; be = 4'b1111; wdata = 32'hFFFFFFFF;
        @(posedge clk); #1 confere(rdata, 32'h11223344, "we=0");

        // 6) leitura antes da borda mostra o valor antigo; depois, o novo
        @(negedge clk); we = 1; addr = 32'h2000; be = 4'b1111; wdata = 32'h55555555;
        #1 confere(rdata, 32'h11223344, "antes da borda");
        @(posedge clk); #1 we = 0;
        #1 confere(rdata, 32'h55555555, "depois da borda");

        // 7) mapeamento dos extremos da região de dados
        escreve(32'h3FFC, 4'b1111, 32'hCAFEBABE, 32'hCAFEBABE, "sw 0x3FFC");
        confere(dut.mem[2047], 32'hCAFEBABE, "0x3FFC em mem[2047]");
        confere(dut.mem[0],    32'h55555555, "0x2000 em mem[0]");

        if (erros == 0) $display("TESTE OK: tb_dmem (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_dmem (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
