// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  lsu.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module lsu (
    input  wire [31:0] addr,       // nome OBRIGATÓRIO (lido pelo testbench do topo)
    input  wire [31:0] store_data,
    input  wire [2:0]  funct3,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [31:0] dmem_rdata,
    output wire        dmem_we,
    output reg  [3:0]  dmem_be,
    output reg  [31:0] dmem_wdata,
    output reg  [31:0] load_data,
    output wire        fault       // nome OBRIGATÓRIO
);
    // ---- Parte 3: fault -------------------------------------------------------
    // Só há fault se a instrução acessa a memória (load ou store).
    // funct3[1:0] dá a largura: 00 = byte, 01 = meia palavra, 10 = palavra
    // (vale para loads e stores; lbu/lhu têm só o bit 2 a mais).
    wire acessa       = mem_read | mem_write;
    wire fora_faixa   = (addr < `DATA_BASE) || (addr > `DATA_END);
    wire meia_impar   = (funct3[1:0] == 2'b01) && addr[0];             // lh/lhu/sh ímpar
    wire palavra_desal = (funct3[1:0] == 2'b10) && (addr[1:0] != 2'b00); // lw/sw desalinhado

    assign fault   = acessa && (fora_faixa || meia_impar || palavra_desal);
    assign dmem_we = mem_write && !fault;        // com fault, nada é gravado

    // auxiliares do load: pedaço da palavra lida, antes da extensão
    reg [7:0]  byte_sel;
    reg [15:0] half_sel;

    always @(*) begin
        // valores padrão (evitam latch)
        dmem_be = 4'b0000; dmem_wdata = 32'd0; load_data = 32'd0;
        byte_sel = 8'd0;   half_sel = 16'd0;

        // ---- Parte 1: store (byte enables + dado replicado) ------------------
        if (mem_write) begin
            case (funct3)
                3'b000: begin  // store byte (sb)
                    case (addr[1:0])
                        2'b00 : begin dmem_be = 4'b0001; dmem_wdata = {4{store_data[7:0]}}; end
                        2'b01 : begin dmem_be = 4'b0010; dmem_wdata = {4{store_data[7:0]}}; end
                        2'b10 : begin dmem_be = 4'b0100; dmem_wdata = {4{store_data[7:0]}}; end
                        2'b11 : begin dmem_be = 4'b1000; dmem_wdata = {4{store_data[7:0]}}; end
                    endcase
                end
                3'b001: begin  // store half (sh)
                    case (addr[1:0])
                        2'b00 : begin dmem_be = 4'b0011; dmem_wdata = {2{store_data[15:0]}}; end
                        2'b10 : begin dmem_be = 4'b1100; dmem_wdata = {2{store_data[15:0]}}; end
                        default: ;   // ímpar: fica be = 0000 (e fault = 1)
                    endcase
                end
                3'b010: begin  // store word (sw)
                    if (addr[1:0] == 2'b00) begin
                        dmem_be = 4'b1111; dmem_wdata = store_data;
                    end
                end
                default: ;
            endcase
        end

        // ---- Parte 2: load (seleção pelo offset + extensão) -------------------
        if (mem_read) begin
            // byte escolhido pelo offset (little-endian: byte 0 em [7:0])
            case (addr[1:0])
                2'b00: byte_sel = dmem_rdata[7:0];
                2'b01: byte_sel = dmem_rdata[15:8];
                2'b10: byte_sel = dmem_rdata[23:16];
                2'b11: byte_sel = dmem_rdata[31:24];
            endcase
            // meia palavra: de baixo (offset 00) ou de cima (offset 10)
            half_sel = addr[1] ? dmem_rdata[31:16] : dmem_rdata[15:0];

            case (funct3)
                3'b000:  load_data = {{24{byte_sel[7]}}, byte_sel};    // lb  (com sinal)
                3'b001:  load_data = {{16{half_sel[15]}}, half_sel};   // lh  (com sinal)
                3'b010:  load_data = dmem_rdata;                       // lw
                3'b100:  load_data = {24'd0, byte_sel};                // lbu (zeros)
                3'b101:  load_data = {16'd0, half_sel};                // lhu (zeros)
                default: load_data = 32'd0;
            endcase
        end
    end
endmodule
`default_nettype wire
