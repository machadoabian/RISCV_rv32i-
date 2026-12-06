// MODELO de testbench unitário autoverificável (Seção 2.1 da especificação).
// tb/unidade/tb_branch_unit.v
// O Makefile considera aprovado o testbench que imprime "TESTE OK" e nenhum "FALHOU".
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_branch_unit;
    reg  [31:0] a, b;
    reg  [2:0]  funct3;
    wire take;
    integer erros = 0, testes = 0, i;

    branch_unit dut (.a(a), .b(b), .funct3(funct3), .take(take));

    task verifica(input [31:0] esperado, input [8*32-1:0] nome);
        begin
            #1 testes = testes + 1;
            if (take !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: a=%h b=%h funct3=%0d -> %h (esperado %h)", nome, a, b, funct3, take, esperado);
            end
        end
    endtask

    initial begin
        //beq
        a = 5; b = 5; funct3 = 3'b000; verifica(1 , "beq tomado");
        a = 5; b = 6; funct3 = 3'b000; verifica(0, "beq nao tomado ");
       
        //bne
        a = 5; b = 6; funct3 = 3'b001; verifica(1 , "bne tomado");
        a = 5; b = 5; funct3 = 3'b001; verifica(0, "bne nao tomado");

        //blt
        a = -1; b = 1 ; funct3 = 3'b100; verifica(1 , "blt tomado");
        a = 1; b = -1 ; funct3 = 3'b100; verifica(0, "blt nao tomado");
       
        //bge
        a = 1; b = -1 ; funct3 = 3'b101; verifica(1 , "bge tomado");
        a = -1; b = 1 ; funct3 = 3'b101; verifica(0, "bge nao tomado");

        //bltu
        a = 1; b = -1 ; funct3 = 3'b110; verifica(1 , "bltu tomado");
        a = -1; b = 1 ; funct3 = 3'b110; verifica(0, "bltu nao tomado");
        
        //bgeu
        a = -1; b = 1 ; funct3 = 3'b111; verifica(1 , "bgeu tomado");
        a =  1; b = -1 ; funct3 = 3'b111; verifica(0, "bgeu nao tomado");

        if (erros == 0) $display("TESTE OK: tb_branch_unit (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_branch_unit (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
