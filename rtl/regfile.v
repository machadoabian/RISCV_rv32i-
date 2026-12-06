// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  regfile.v -- ARQUIVO DO ALUNO (Passo 2)
//  Nome: Ábian Machado  Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module regfile (
    input  wire        clk,
    input  wire        rst,        // síncrono, ativo em 1
    input  wire        we,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,
    input  wire [31:0] wd,
    output wire [31:0] rd1,
    output wire [31:0] rd2
);
    reg [31:0] x [0:31];           // nome OBRIGATÓRIO (lido pelo testbench do topo)
    integer k;

    // TODO: leituras combinacionais; escrita na borda de subida se we e rd != 0;
    //       reset: todos 0, exceto x2 = `SP_INIT e x3 = `GP_INIT.
    always@(posedge clk)
    begin
        if(rst) begin 
            for (k = 0; k < 32; k = k + 1)
                x[k] <= 32'b00;
            x[2] <= `SP_INIT;
            x[3] <= `GP_INIT;
        end

        else if(we != 0 && rd != 0) begin
            x[rd] <= wd;
        end

    end
    assign rd1 = x[rs1];
    assign rd2 = x[rs2];
endmodule
`default_nettype wire
