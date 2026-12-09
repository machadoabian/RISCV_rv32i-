// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  dmem.v -- ARQUIVO DO ALUNO (Passo 7)
//  Nome: ______________________________   Matrícula: ________________
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module dmem (
    input  wire        clk,
    input  wire        we,
    input  wire [3:0]  be,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] mem [0:2047];       // nome OBRIGATÓRIO; mem[i] = endereço 0x2000 + 4i

    // TODO: leitura combinacional de mem[addr[12:2]]; escrita na borda apenas
    //       dos bytes com be[k] = 1.
    assign rdata = mem[addr[12:2]];

    always@(posedge clk)begin 

        if(we)begin 
            //atualização de blocos de memória byte a byte
                if(be[0])begin 
                    
                    mem[addr[12:2]][7:0] <= wdata[7:0];
                    
                end 
                if(be[1])begin 
                    
                    mem[addr[12:2]][15:8] <= wdata[15:8];
                    
                end 
                if(be[2])begin 
                    
                    mem[addr[12:2]][23:16] <= wdata[23:16];
                    
                end 
                if(be[3] )begin 
                    
                    mem[addr[12:2]][31:24] <= wdata[31:24];
                    
                end 
        end 

    end 


endmodule
`default_nettype wire
