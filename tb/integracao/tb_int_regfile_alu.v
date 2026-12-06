// ============================================================================
//  COMP0415 - tb_int_regfile_alu.v -- Integração 1 (regfile + ALU)
//  Nome: Ábian Machado   Matrícula: 202500032413
//
//  Liga rd1/rd2 do banco às entradas a/b da ALU e o result da ALU de volta ao
//  wd do banco, formando uma "mini-CPU" que só executa instruções do tipo R.
//  Valida o caminho: leitura combinacional -> ALU -> escrita na borda.
//
//  Para carregar os valores iniciais, o testbench usa um mux próprio
//  (carga = 1: wd recebe "valor"; carga = 0: wd recebe o resultado da ALU).
//
//  Programa executado (valores iniciais: x1 = 7, x2 = -16, x3 = 4):
//     add  x4,  x1, x2   -> -9
//     sub  x5,  x4, x3   -> -13
//     sll  x6,  x1, x3   -> 112
//     sra  x7,  x2, x3   -> -1          (repete o sinal)
//     srl  x8,  x2, x3   -> 0x0FFFFFFF  (completa com zero)
//     add  x6,  x6, x5   -> 99          (usa resultados anteriores)
//     slt  x9,  x5, x1   -> 1           (-13 < 7 com sinal)
//     sltu x10, x5, x1   -> 0           (0xFFFFFFF3 < 7 sem sinal: falso)
//     add  x0,  x1, x1   -> x0 continua 0
//     xor  x11, x6, x7   -> 0xFFFFFF9C
//     and  x12, x7, x1   -> 7
//     or   x13, x6, x3   -> 0x67
//     add  x1,  x1, x1   -> 14          (lê e escreve o mesmo registrador)
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_int_regfile_alu;
    reg         clk = 0, rst, we, carga;
    reg  [4:0]  rs1, rs2, rd;
    reg  [3:0]  op;
    reg  [31:0] valor;
    wire [31:0] rd1, rd2, y, wd;
    integer erros = 0, testes = 0, i;
    reg  [31:0] esperado [0:31];       // estado final esperado do banco

    // ---- ligação dos módulos ------------------------------------------------
    assign wd = carga ? valor : y;     // mux de carga do testbench
    regfile u_rf  (.clk(clk), .rst(rst), .we(we), .rs1(rs1), .rs2(rs2), .rd(rd),
                   .wd(wd), .rd1(rd1), .rd2(rd2));
    alu     u_alu (.a(rd1), .b(rd2), .alu_op(op), .result(y));

    always #5 clk = ~clk;

    // ---- tarefas -------------------------------------------------------------
    task confere(input [31:0] obtido, input [31:0] esp, input [8*40-1:0] nome);
        begin
            testes = testes + 1;
            if (obtido !== esp) begin
                erros = erros + 1;
                $display("ERRO %0s: obtido %h (esperado %h)", nome, obtido, esp);
            end
        end
    endtask

    // escreve um valor direto no banco (pelo mux de carga)
    task carrega(input [4:0] r, input [31:0] v);
        begin
            @(negedge clk); carga = 1; we = 1; rd = r; valor = v;
            @(posedge clk); #1; carga = 0; we = 0;
        end
    endtask

    // executa uma instrução tipo R: confere a ALU antes da borda
    // e o registrador destino depois da borda
    task tipo_r(input [4:0] d, input [4:0] s1, input [4:0] s2, input [3:0] o,
                input [31:0] esp, input [8*40-1:0] nome);
        begin
            @(negedge clk); carga = 0; we = 1; rd = d; rs1 = s1; rs2 = s2; op = o;
            #1 confere(y, esp, nome);                          // resultado da ALU
            @(posedge clk); #1; we = 0; rs1 = d;
            #1 confere(rd1, (d == 5'd0) ? 32'd0 : esp, nome);  // banco após a borda
        end
    endtask

    initial begin
        // reset
        rst = 1; we = 0; carga = 0; rs1 = 0; rs2 = 0; rd = 0; op = `ALU_ADD; valor = 0;
        @(posedge clk); @(negedge clk); rst = 0;

        // valores iniciais
        carrega(5'd1, 32'd7);
        carrega(5'd2, 32'hFFFFFFF0);   // -16
        carrega(5'd3, 32'd4);

        // programa tipo R
        tipo_r(5'd4,  5'd1, 5'd2, `ALU_ADD,  32'hFFFFFFF7, "add x4, x1, x2");
        tipo_r(5'd5,  5'd4, 5'd3, `ALU_SUB,  32'hFFFFFFF3, "sub x5, x4, x3");
        tipo_r(5'd6,  5'd1, 5'd3, `ALU_SLL,  32'h00000070, "sll x6, x1, x3");
        tipo_r(5'd7,  5'd2, 5'd3, `ALU_SRA,  32'hFFFFFFFF, "sra x7, x2, x3");
        tipo_r(5'd8,  5'd2, 5'd3, `ALU_SRL,  32'h0FFFFFFF, "srl x8, x2, x3");
        tipo_r(5'd6,  5'd6, 5'd5, `ALU_ADD,  32'h00000063, "add x6, x6, x5");
        tipo_r(5'd9,  5'd5, 5'd1, `ALU_SLT,  32'h00000001, "slt x9, x5, x1");
        tipo_r(5'd10, 5'd5, 5'd1, `ALU_SLTU, 32'h00000000, "sltu x10, x5, x1");
        tipo_r(5'd0,  5'd1, 5'd1, `ALU_ADD,  32'h0000000E, "add x0, x1, x1");
        tipo_r(5'd11, 5'd6, 5'd7, `ALU_XOR,  32'hFFFFFF9C, "xor x11, x6, x7");
        tipo_r(5'd12, 5'd7, 5'd1, `ALU_AND,  32'h00000007, "and x12, x7, x1");
        tipo_r(5'd13, 5'd6, 5'd3, `ALU_OR,   32'h00000067, "or x13, x6, x3");
        tipo_r(5'd1,  5'd1, 5'd1, `ALU_ADD,  32'h0000000E, "add x1, x1, x1");

        // estado final esperado do banco inteiro
        for (i = 0; i < 32; i = i + 1) esperado[i] = 32'd0;
        esperado[1]  = 32'h0000000E;  esperado[2]  = 32'hFFFFFFF0;
        esperado[3]  = 32'h00000004;  esperado[4]  = 32'hFFFFFFF7;
        esperado[5]  = 32'hFFFFFFF3;  esperado[6]  = 32'h00000063;
        esperado[7]  = 32'hFFFFFFFF;  esperado[8]  = 32'h0FFFFFFF;
        esperado[9]  = 32'h00000001;  esperado[10] = 32'h00000000;
        esperado[11] = 32'hFFFFFF9C;  esperado[12] = 32'h00000007;
        esperado[13] = 32'h00000067;

        // confere os 32 registradores (lidos pela porta rd2)
        for (i = 0; i < 32; i = i + 1) begin
            rs2 = i;
            #1 confere(rd2, esperado[i], "estado final");
            if (rd2 !== esperado[i]) $display("      (registrador x%0d)", i);
        end

        if (erros == 0) $display("TESTE OK: tb_int_regfile_alu (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_regfile_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
