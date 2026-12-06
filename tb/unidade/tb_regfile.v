// MODELO de testbench unitário autoverificável (Seção 2.1 da especificação).
// Copie para tb/unidade/tb_<modulo>.v, troque o módulo testado e os casos.
// O Makefile considera aprovado o testbench que imprime "TESTE OK" e nenhum "FALHOU".
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_regfile;
    reg clk, rst, we;
    reg [31:0] wd;
    reg  [4:0] rs1, rs2, rd;  
    wire [31:0] rd1, rd2;
    integer erros = 0, testes = 0, i;

    regfile dut (.clk(clk), .rst(rst), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd), .rd1(rd1), .rd2(rd2), .wd(wd));
    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (rd1 !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: rd1=%h rs1=%0d -> (esperado %h)", nome, rd1, rs1, esperado);
            end
        end
    endtask
    //caso de reset 
    always #5 clk = ~clk;
    initial begin
       clk = 0; rst = 1; we = 0;
        @(posedge clk);
        @(negedge clk); rst = 0;

        for(i = 0; i < 32; i = i + 1)begin
            rs1 = i;
            
            verifica((i == 2) ? `SP_INIT : ((i == 3) ? `GP_INIT : 32'b0), "reset");
        end 
    //caso de escrita e leitura dos registradores
        @(negedge clk); we = 1;
        for(i = 1; i < 32; i = i + 1)begin 
            rd = i;
            wd = i * 32'h11111111;
            @(negedge clk);
        end 
        @(negedge clk); we = 0;
        for(i = 1; i < 32; i = i + 1)begin 
            rs1 = i;
            verifica(i *32'h11111111, "escrito" );
        end
        //caso especifico para x0 (deve valer 0 sempre)
        @(negedge clk); we = 1; rd = 0;
        wd = 32'hDEADBEEF;
        @(negedge clk); we = 0;

        rs1 = 0;
        verifica(32'h0, "x0");
        
         if (erros == 0) $display("TESTE OK: tb_regfile (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_regfile (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
