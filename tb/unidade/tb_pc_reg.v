// ============================================================================
//  COMP0415 - tb_pc_reg.v -- testbench unitário do registrador do PC (Passo 5)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Cobertura: reset síncrono (tem prioridade sobre en), atualização com
//  en = 1, retenção com en = 0 e PC só muda na borda de subida.
//  Entradas mudam na borda de descida; verificação logo após a de subida.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_pc_reg;
    reg         clk = 0, rst, en;
    reg  [31:0] next_pc;
    wire [31:0] pc;
    integer erros = 0, testes = 0;

    pc_reg dut (.clk(clk), .rst(rst), .en(en), .next_pc(next_pc), .pc(pc));

    always #5 clk = ~clk;

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            testes = testes + 1;
            if (pc !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: rst=%b en=%b next_pc=%h -> pc=%h (esperado %h)",
                         nome, rst, en, next_pc, pc, esperado);
            end
        end
    endtask

    // espera a próxima borda de subida e confere logo depois dela
    task depois_da_borda(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            @(posedge clk); #1 verifica(esperado, nome);
        end
    endtask

    initial begin
        // 1) reset: PC vai a 0, mesmo com en = 1 e next_pc diferente de 0
        rst = 1; en = 1; next_pc = 32'h12345678;
        depois_da_borda(32'h0, "reset");

        // 2) en = 1: atualiza a cada borda
        @(negedge clk); rst = 0; en = 1; next_pc = 32'h4;
        depois_da_borda(32'h4, "en=1 primeira");
        @(negedge clk); next_pc = 32'h8;
        depois_da_borda(32'h8, "en=1 segunda");

        // 3) PC só muda na borda: next_pc novo, mas antes da subida o PC é o antigo
        @(negedge clk); next_pc = 32'h100;
        #1 verifica(32'h8, "antes da borda");
        depois_da_borda(32'h100, "depois da borda");

        // 4) en = 0: mantém o valor por dois ciclos
        @(negedge clk); en = 0; next_pc = 32'hDEADBEEC;
        depois_da_borda(32'h100, "en=0 ciclo 1");
        depois_da_borda(32'h100, "en=0 ciclo 2");

        // 5) reset tem prioridade, mesmo com en = 0
        @(negedge clk); rst = 1; en = 0;
        depois_da_borda(32'h0, "reset com en=0");

        if (erros == 0) $display("TESTE OK: tb_pc_reg (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_pc_reg (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
