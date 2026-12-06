// ============================================================================
//  COMP0415 - tb_alu.v -- testbench unitário da ALU (Passo 1)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Cobertura: as 10 operações com bordas (0, 1, -1, 0x7FFFFFFF, 0x80000000,
//  deslocamentos de 0, 31 e 35) + 1000 vetores aleatórios por operação,
//  comparados com um modelo de referência comportamental.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_alu;
    reg  [31:0] a, b;
    reg  [3:0]  op;
    wire [31:0] y;
    integer erros = 0, testes = 0, i, k;

    alu dut (.a(a), .b(b), .alu_op(op), .result(y));

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (y !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: a=%h b=%h op=%0d -> %h (esperado %h)",
                         nome, a, b, op, y, esperado);
            end
        end
    endtask

    // Modelo de referência usado nos testes aleatórios
    function [31:0] modelo(input [3:0] o, input [31:0] x, input [31:0] z);
        begin
            case (o)
                `ALU_ADD:  modelo = x + z;
                `ALU_SUB:  modelo = x - z;
                `ALU_AND:  modelo = x & z;
                `ALU_OR:   modelo = x | z;
                `ALU_XOR:  modelo = x ^ z;
                `ALU_SLL:  modelo = x << z[4:0];
                `ALU_SRL:  modelo = x >> z[4:0];
                `ALU_SRA:  modelo = $signed(x) >>> z[4:0];
                `ALU_SLT:  modelo = ($signed(x) < $signed(z)) ? 32'd1 : 32'd0;
                `ALU_SLTU: modelo = (x < z) ? 32'd1 : 32'd0;
                default:   modelo = 32'd0;
            endcase
        end
    endfunction

    initial begin
        // ---------------- 1) casos dirigidos (esperados calculados no papel) ----
        // ADD: overflow não gera exceção
        a = 32'h7FFFFFFF; b = 32'd1;         op = `ALU_ADD; verifica(32'h80000000, "add overflow +");
        a = 32'h80000000; b = 32'h80000000;  op = `ALU_ADD; verifica(32'h00000000, "add overflow -");
        a = 32'hFFFFFFFF; b = 32'd1;         op = `ALU_ADD; verifica(32'h00000000, "add -1 + 1");
        a = 32'd0;        b = 32'd0;         op = `ALU_ADD; verifica(32'h00000000, "add 0 + 0");

        // SUB
        a = 32'd0;        b = 32'd1;         op = `ALU_SUB; verifica(32'hFFFFFFFF, "sub 0 - 1");
        a = 32'h80000000; b = 32'd1;         op = `ALU_SUB; verifica(32'h7FFFFFFF, "sub min - 1");
        a = 32'd5;        b = 32'd5;         op = `ALU_SUB; verifica(32'h00000000, "sub iguais");
        a = 32'd1;        b = 32'hFFFFFFFF;  op = `ALU_SUB; verifica(32'h00000002, "sub 1 - (-1)");

        // AND / OR / XOR
        a = 32'hF0F0F0F0; b = 32'hFF00FF00;  op = `ALU_AND; verifica(32'hF000F000, "and padrao");
        a = 32'hFFFFFFFF; b = 32'h12345678;  op = `ALU_AND; verifica(32'h12345678, "and com -1");
        a = 32'h12345678; b = 32'd0;         op = `ALU_AND; verifica(32'h00000000, "and com 0");
        a = 32'hF0F0F0F0; b = 32'hFF00FF00;  op = `ALU_OR;  verifica(32'hFFF0FFF0, "or padrao");
        a = 32'd0;        b = 32'd0;         op = `ALU_OR;  verifica(32'h00000000, "or zeros");
        a = 32'hF0F0F0F0; b = 32'hFF00FF00;  op = `ALU_XOR; verifica(32'h0FF00FF0, "xor padrao");
        a = 32'hFFFFFFFF; b = 32'h12345678;  op = `ALU_XOR; verifica(32'hEDCBA987, "xor com -1");
        a = 32'h12345678; b = 32'h12345678;  op = `ALU_XOR; verifica(32'h00000000, "xor iguais");

        // SLL: só b[4:0] conta
        a = 32'd1;        b = 32'd0;         op = `ALU_SLL; verifica(32'h00000001, "sll 0");
        a = 32'd1;        b = 32'd31;        op = `ALU_SLL; verifica(32'h80000000, "sll 31");
        a = 32'd1;        b = 32'd35;        op = `ALU_SLL; verifica(32'h00000008, "sll 35 (=3)");
        a = 32'hFFFFFFFF; b = 32'd4;         op = `ALU_SLL; verifica(32'hFFFFFFF0, "sll -1 por 4");
        a = 32'd1;        b = 32'hFFFFFFE0;  op = `ALU_SLL; verifica(32'h00000001, "sll ignora b[31:5]");

        // SRL: completa com zeros
        a = 32'h12345678; b = 32'd0;         op = `ALU_SRL; verifica(32'h12345678, "srl 0");
        a = 32'h80000000; b = 32'd31;        op = `ALU_SRL; verifica(32'h00000001, "srl 31");
        a = 32'h80000000; b = 32'd35;        op = `ALU_SRL; verifica(32'h10000000, "srl 35 (=3)");
        a = 32'hFFFFFFF8; b = 32'd1;         op = `ALU_SRL; verifica(32'h7FFFFFFC, "srl negativo");

        // SRA: repete o bit de sinal
        a = 32'hFFFFFFF9; b = 32'd3;         op = `ALU_SRA; verifica(32'hFFFFFFFF, "sra -7 por 3");
        a = 32'hFFFFFFF8; b = 32'd1;         op = `ALU_SRA; verifica(32'hFFFFFFFC, "sra -8 por 1");
        a = 32'h80000000; b = 32'd31;        op = `ALU_SRA; verifica(32'hFFFFFFFF, "sra min por 31");
        a = 32'h7FFFFFFF; b = 32'd31;        op = `ALU_SRA; verifica(32'h00000000, "sra max por 31");
        a = 32'h80000000; b = 32'd35;        op = `ALU_SRA; verifica(32'hF0000000, "sra 35 (=3)");
        a = 32'h12345678; b = 32'd0;         op = `ALU_SRA; verifica(32'h12345678, "sra 0");

        // SLT (com sinal) x SLTU (sem sinal): mesmos pares, respostas opostas
        a = 32'hFFFFFFFF; b = 32'd1;         op = `ALU_SLT;  verifica(32'd1, "slt -1 < 1");
        a = 32'd1;        b = 32'hFFFFFFFF;  op = `ALU_SLT;  verifica(32'd0, "slt 1 < -1");
        a = 32'h80000000; b = 32'h7FFFFFFF;  op = `ALU_SLT;  verifica(32'd1, "slt min < max");
        a = 32'h7FFFFFFF; b = 32'h80000000;  op = `ALU_SLT;  verifica(32'd0, "slt max < min");
        a = 32'd5;        b = 32'd5;         op = `ALU_SLT;  verifica(32'd0, "slt iguais");
        a = 32'hFFFFFFFF; b = 32'd1;         op = `ALU_SLTU; verifica(32'd0, "sltu -1 < 1");
        a = 32'd1;        b = 32'hFFFFFFFF;  op = `ALU_SLTU; verifica(32'd1, "sltu 1 < -1");
        a = 32'h80000000; b = 32'h7FFFFFFF;  op = `ALU_SLTU; verifica(32'd0, "sltu min < max");
        a = 32'd0;        b = 32'd1;         op = `ALU_SLTU; verifica(32'd1, "sltu 0 < 1");
        a = 32'd5;        b = 32'd5;         op = `ALU_SLTU; verifica(32'd0, "sltu iguais");

        // código inválido -> 0 (decisão de projeto: default do case)
        a = 32'h12345678; b = 32'h1;         op = 4'd15;     verifica(32'h00000000, "op invalido");

        // ---------------- 2) 1000 vetores aleatórios por operação ---------------
        for (k = 0; k < 10; k = k + 1) begin
            for (i = 0; i < 1000; i = i + 1) begin
                a = $urandom; b = $urandom; op = k[3:0];
                verifica(modelo(op, a, b), "aleatorio");
            end
        end

        if (erros == 0) $display("TESTE OK: tb_alu (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_alu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
