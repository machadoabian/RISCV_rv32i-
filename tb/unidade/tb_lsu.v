// ============================================================================
//  COMP0415 - tb_lsu.v -- testbench unitário da unidade de load/store (Passo 7)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Combinacional. Cobertura: stores (sb nos 4 offsets, sh nos 2, sw) com be e
//  dado replicado; loads (lb, lbu nos 4 offsets; lh, lhu nos 2; lw) com
//  extensão de sinal e de zeros; todos os casos de fault (fora da faixa,
//  meia palavra ímpar, palavra desalinhada) com dmem_we = 0; bordas da faixa.
// ============================================================================
`timescale 1ns/1ps
`default_nettype none
`include "riscv_defs.vh"
module tb_lsu;
    reg  [31:0] addr, store_data, dmem_rdata;
    reg  [2:0]  funct3;
    reg         mem_read, mem_write;
    wire        dmem_we, fault;
    wire [3:0]  dmem_be;
    wire [31:0] dmem_wdata, load_data;
    integer erros = 0, testes = 0;

    lsu dut (.addr(addr), .store_data(store_data), .funct3(funct3),
             .mem_read(mem_read), .mem_write(mem_write), .dmem_rdata(dmem_rdata),
             .dmem_we(dmem_we), .dmem_be(dmem_be), .dmem_wdata(dmem_wdata),
             .load_data(load_data), .fault(fault));

    // store: confere we e fault; se não houver fault, confere também be e dado
    task store(input [2:0] f3, input [31:0] a, input [31:0] d,
               input [3:0] esp_be, input [31:0] esp_wdata, input esp_fault,
               input [8*32-1:0] nome);
        begin
            mem_write = 1; mem_read = 0; funct3 = f3; addr = a; store_data = d;
            dmem_rdata = 32'hDEADBEEF;
            #1 testes = testes + 1;
            if (fault !== esp_fault || dmem_we !== !esp_fault ||
                (!esp_fault && (dmem_be !== esp_be || dmem_wdata !== esp_wdata))) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h -> we=%b be=%b wdata=%h fault=%b (esperado be=%b wdata=%h fault=%b)",
                         nome, addr, dmem_we, dmem_be, dmem_wdata, fault,
                         esp_be, esp_wdata, esp_fault);
            end
        end
    endtask

    // load: confere fault, dmem_we = 0 e, sem fault, o dado estendido
    task load(input [2:0] f3, input [31:0] a, input [31:0] palavra,
              input [31:0] esp_dado, input esp_fault, input [8*32-1:0] nome);
        begin
            mem_write = 0; mem_read = 1; funct3 = f3; addr = a; dmem_rdata = palavra;
            store_data = 32'hFFFFFFFF;
            #1 testes = testes + 1;
            if (fault !== esp_fault || dmem_we !== 1'b0 ||
                (!esp_fault && load_data !== esp_dado)) begin
                erros = erros + 1;
                $display("ERRO %0s: addr=%h palavra=%h -> dado=%h we=%b fault=%b (esperado dado=%h fault=%b)",
                         nome, addr, palavra, load_data, dmem_we, fault, esp_dado, esp_fault);
            end
        end
    endtask

    // palavra usada nos loads: bytes 01 (byte 0), 7F, 81, 80 (byte 3)
    localparam [31:0] W = 32'h80817F01;

    initial begin
        // ---- stores (dado 0x12345678) -----------------------------------------
        store(3'b000, 32'h2000, 32'h12345678, 4'b0001, 32'h78787878, 0, "sb offset 0");
        store(3'b000, 32'h2001, 32'h12345678, 4'b0010, 32'h78787878, 0, "sb offset 1");
        store(3'b000, 32'h2002, 32'h12345678, 4'b0100, 32'h78787878, 0, "sb offset 2");
        store(3'b000, 32'h2003, 32'h12345678, 4'b1000, 32'h78787878, 0, "sb offset 3");
        store(3'b001, 32'h2000, 32'h12345678, 4'b0011, 32'h56785678, 0, "sh offset 0");
        store(3'b001, 32'h2002, 32'h12345678, 4'b1100, 32'h56785678, 0, "sh offset 2");
        store(3'b010, 32'h2000, 32'h12345678, 4'b1111, 32'h12345678, 0, "sw");
        store(3'b010, 32'h3FFC, 32'h12345678, 4'b1111, 32'h12345678, 0, "sw ultima palavra 0x3FFC");
        store(3'b000, 32'h3FFF, 32'h12345678, 4'b1000, 32'h78787878, 0, "sb ultimo byte 0x3FFF");

        // ---- loads de byte (lb com sinal, lbu com zeros) ----------------------
        load(3'b000, 32'h2000, W, 32'h00000001, 0, "lb offset 0");
        load(3'b000, 32'h2001, W, 32'h0000007F, 0, "lb offset 1 (+127)");
        load(3'b000, 32'h2002, W, 32'hFFFFFF81, 0, "lb offset 2 (-127)");
        load(3'b000, 32'h2003, W, 32'hFFFFFF80, 0, "lb offset 3 (-128)");
        load(3'b100, 32'h2000, W, 32'h00000001, 0, "lbu offset 0");
        load(3'b100, 32'h2001, W, 32'h0000007F, 0, "lbu offset 1");
        load(3'b100, 32'h2002, W, 32'h00000081, 0, "lbu offset 2");
        load(3'b100, 32'h2003, W, 32'h00000080, 0, "lbu offset 3 (128)");

        // ---- loads de meia palavra e palavra ----------------------------------
        load(3'b001, 32'h2000, W, 32'h00007F01, 0, "lh offset 0 (positivo)");
        load(3'b001, 32'h2002, W, 32'hFFFF8081, 0, "lh offset 2 (negativo)");
        load(3'b101, 32'h2000, W, 32'h00007F01, 0, "lhu offset 0");
        load(3'b101, 32'h2002, W, 32'h00008081, 0, "lhu offset 2");
        load(3'b010, 32'h2000, W, 32'h80817F01, 0, "lw");

        // ---- fault: fora da faixa 0x2000-0x3FFF -------------------------------
        store(3'b010, 32'h4000, 32'h12345678, 4'b0000, 32'h0, 1, "sw 0x4000 (acima)");
        store(3'b000, 32'h1FFF, 32'h12345678, 4'b0000, 32'h0, 1, "sb 0x1FFF (abaixo)");
        load (3'b010, 32'h1FFC, W, 32'h0, 1, "lw 0x1FFC (texto)");
        load (3'b000, 32'h4000, W, 32'h0, 1, "lb 0x4000 (acima)");

        // ---- fault: desalinhado -------------------------------------------------
        store(3'b010, 32'h2002, 32'h12345678, 4'b0000, 32'h0, 1, "sw 0x2002");
        store(3'b010, 32'h2001, 32'h12345678, 4'b0000, 32'h0, 1, "sw 0x2001");
        store(3'b001, 32'h2001, 32'h12345678, 4'b0000, 32'h0, 1, "sh 0x2001");
        store(3'b001, 32'h2003, 32'h12345678, 4'b0000, 32'h0, 1, "sh 0x2003");
        load (3'b010, 32'h2003, W, 32'h0, 1, "lw 0x2003");
        load (3'b001, 32'h2001, W, 32'h0, 1, "lh 0x2001");
        load (3'b101, 32'h2003, W, 32'h0, 1, "lhu 0x2003");

        // ---- sem acesso à memória: endereço inválido não gera fault ------------
        mem_read = 0; mem_write = 0; funct3 = 3'b010; addr = 32'h00000001;
        #1 testes = testes + 1;
        if (fault !== 1'b0 || dmem_we !== 1'b0 || dmem_be !== 4'b0000) begin
            erros = erros + 1;
            $display("ERRO sem acesso: fault=%b we=%b be=%b (esperado 0 0 0000)",
                     fault, dmem_we, dmem_be);
        end

        if (erros == 0) $display("TESTE OK: tb_lsu (%0d verificacoes)", testes);
        else            $display("FALHOU: tb_lsu (%0d de %0d)", erros, testes);
        $finish;
    end
endmodule
