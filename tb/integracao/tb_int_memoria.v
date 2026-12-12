// ============================================================================
//  COMP0415 - tb_int_memoria.v -- Integração 4 (lsu + dmem)
//  Nome: Ábian Machado   Matrícula: 202500032413
//
//  Liga a LSU à memória de dados como no processador:
//     lsu.dmem_we / dmem_be / dmem_wdata -> dmem.we / be / wdata
//     dmem.rdata                         -> lsu.dmem_rdata
//  O testbench faz o papel do restante da CPU: fornece endereço, dado,
//  funct3 e mem_read/mem_write, e confere o load_data e o fault.
//
//  Roteiro (Passo 7 da especificação):
//   1) sw 0x11223344 em 0x2000 e lbu de cada byte: 44, 33, 22, 11 (little-endian)
//   2) sb 0x80 e leitura com lb (-128) e lbu (128)
//   3) sh 0x8001 nas duas metades e leitura com lh e lhu
//   4) sw em 0x4000 e em 0x2002: fault = 1 e a memória não muda
//      (os dois endereços caem no mesmo índice que 0x2000 -> se a escrita
//       não fosse bloqueada, a palavra de 0x2000 seria sobrescrita)
//   5) sb no meio de uma palavra já escrita: só aquele byte muda
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_int_memoria;
    reg         clk = 0;
    reg  [31:0] addr, store_data;
    reg  [2:0]  funct3;
    reg         mem_read, mem_write;
    wire        dmem_we, fault;
    wire [3:0]  dmem_be;
    wire [31:0] dmem_wdata, dmem_rdata, load_data;
    integer erros = 0, testes = 0;

    lsu  u_lsu  (.addr(addr), .store_data(store_data), .funct3(funct3),
                 .mem_read(mem_read), .mem_write(mem_write), .dmem_rdata(dmem_rdata),
                 .dmem_we(dmem_we), .dmem_be(dmem_be), .dmem_wdata(dmem_wdata),
                 .load_data(load_data), .fault(fault));
    dmem u_dmem (.clk(clk), .we(dmem_we), .be(dmem_be), .addr(addr),
                 .wdata(dmem_wdata), .rdata(dmem_rdata));

    always #5 clk = ~clk;

    task confere(input [31:0] obtido, input [31:0] esperado, input [8*40-1:0] nome);
        begin
            testes = testes + 1;
            if (obtido !== esperado) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> %h (esperado %h)", nome, addr, obtido, esperado);
            end
        end
    endtask

    // store: aplica na borda de descida, confere o fault e grava na de subida
    task store(input [2:0] f3, input [31:0] a, input [31:0] d,
               input esp_fault, input [8*40-1:0] nome);
        begin
            @(negedge clk); mem_write = 1; mem_read = 0; funct3 = f3; addr = a; store_data = d;
            #1 confere({31'd0, fault}, {31'd0, esp_fault}, nome);
            @(posedge clk); #1 mem_write = 0;
        end
    endtask

    // load: combinacional; confere o dado estendido e fault = 0
    task load(input [2:0] f3, input [31:0] a, input [31:0] esperado,
              input [8*40-1:0] nome);
        begin
            @(negedge clk); mem_write = 0; mem_read = 1; funct3 = f3; addr = a;
            #1 confere(load_data, esperado, nome);
            confere({31'd0, fault}, 32'd0, nome);
            mem_read = 0;
        end
    endtask

    initial begin
        mem_read = 0; mem_write = 0; funct3 = 3'b010; addr = 32'h2000; store_data = 0;

        // 1) sw + lbu de cada byte (little-endian: byte 0 é o menos significativo)
        store(3'b010, 32'h2000, 32'h11223344, 0, "sw 0x11223344 em 0x2000");
        load (3'b100, 32'h2000, 32'h00000044, "lbu 0x2000");
        load (3'b100, 32'h2001, 32'h00000033, "lbu 0x2001");
        load (3'b100, 32'h2002, 32'h00000022, "lbu 0x2002");
        load (3'b100, 32'h2003, 32'h00000011, "lbu 0x2003");
        load (3'b010, 32'h2000, 32'h11223344, "lw 0x2000");

        // 2) sb 0x80: com sinal = -128, sem sinal = 128
        store(3'b000, 32'h2004, 32'h00000080, 0, "sb 0x80 em 0x2004");
        load (3'b000, 32'h2004, 32'hFFFFFF80, "lb 0x2004 (-128)");
        load (3'b100, 32'h2004, 32'h00000080, "lbu 0x2004 (128)");

        // 3) sh 0x8001 nas duas metades da palavra 0x2008
        store(3'b001, 32'h2008, 32'h00008001, 0, "sh 0x8001 em 0x2008");
        store(3'b001, 32'h200A, 32'h00008001, 0, "sh 0x8001 em 0x200A");
        load (3'b001, 32'h2008, 32'hFFFF8001, "lh 0x2008");
        load (3'b101, 32'h2008, 32'h00008001, "lhu 0x2008");
        load (3'b001, 32'h200A, 32'hFFFF8001, "lh 0x200A");
        load (3'b101, 32'h200A, 32'h00008001, "lhu 0x200A");
        load (3'b010, 32'h2008, 32'h80018001, "lw 0x2008 (duas metades)");

        // 4) stores com fault não alteram a memória
        store(3'b010, 32'h4000, 32'hFFFFFFFF, 1, "sw em 0x4000 (fora da faixa)");
        store(3'b010, 32'h2002, 32'hFFFFFFFF, 1, "sw em 0x2002 (desalinhado)");
        load (3'b010, 32'h2000, 32'h11223344, "0x2000 intacto apos os faults");

        // 5) sb no byte 1 de uma palavra já escrita: só ele muda
        store(3'b000, 32'h2001, 32'h000000AB, 0, "sb 0xAB em 0x2001");
        load (3'b010, 32'h2000, 32'h1122AB44, "lw 0x2000 apos sb");

        if (erros == 0) $display("TESTE OK: tb_int_memoria (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_int_memoria (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
