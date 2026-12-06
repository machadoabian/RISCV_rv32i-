// ============================================================================
//  COMP0415 - Arquitetura de Computadores - UFS/DCOMP - 2026.2
//  control.v -- ARQUIVO DO ALUNO (Passo 4)
//  Nome: Ábian Machado   Matrícula: 202500032413
//  Interface OBRIGATÓRIA: não altere o nome do módulo nem as portas.
//
//  Decodificador principal (Tabela da Seção 7). Combinacional.
//  Estratégia: todos os sinais começam no valor "seguro" (nenhuma escrita,
//  illegal = 1). Cada instrução reconhecida liga só o que precisa e faz
//  illegal = 0. Opcode ou funct3/funct7 inválido mantém os padrões.
// ============================================================================
`default_nettype none
`include "riscv_defs.vh"
module control (
    input  wire [31:0] instr,
    output reg         reg_write,
    output reg  [1:0]  asel,       // ASEL_RS1, ASEL_PC, ASEL_ZERO
    output reg         bsel,       // BSEL_RS2, BSEL_IMM
    output reg  [3:0]  alu_op,
    output reg  [2:0]  imm_sel,
    output reg         mem_read,
    output reg         mem_write,
    output reg  [1:0]  wb_sel,     // WB_ALU, WB_MEM, WB_PC4
    output reg         branch,
    output reg         jal,
    output reg         jalr,
    output reg         is_ecall,
    output reg         is_ebreak,
    output reg         illegal
);
    // campos da instrução
    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    always @(*) begin
        // ---- valores padrão: nenhuma escrita, instrução ilegal ---------------
        reg_write = 1'b0; asel = `ASEL_RS1; bsel = `BSEL_RS2; alu_op = `ALU_ADD;
        imm_sel = `IMM_I; mem_read = 1'b0; mem_write = 1'b0; wb_sel = `WB_ALU;
        branch = 1'b0; jal = 1'b0; jalr = 1'b0;
        is_ecall = 1'b0; is_ebreak = 1'b0; illegal = 1'b1;

        case (opcode)
            // ---- tipo R: add sub sll slt sltu xor srl sra or and -------------
            // funct7 = 0000000 para todas; 0100000 só para sub (000) e sra (101)
            `OP_R: begin
                if (funct7 == 7'b0000000 ||
                   (funct7 == 7'b0100000 && (funct3 == 3'b000 || funct3 == 3'b101))) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_RS2;
                    wb_sel    = `WB_ALU;
                    illegal   = 1'b0;
                    case (funct3)
                        3'b000:  alu_op = funct7[5] ? `ALU_SUB : `ALU_ADD;
                        3'b001:  alu_op = `ALU_SLL;
                        3'b010:  alu_op = `ALU_SLT;
                        3'b011:  alu_op = `ALU_SLTU;
                        3'b100:  alu_op = `ALU_XOR;
                        3'b101:  alu_op = funct7[5] ? `ALU_SRA : `ALU_SRL;
                        3'b110:  alu_op = `ALU_OR;
                        default: alu_op = `ALU_AND;               // 3'b111
                    endcase
                end
            end

            // ---- tipo I aritmético: addi slti sltiu xori ori andi slli srli srai
            // slli exige imm[11:5] = 0000000; srli/srai exigem 0000000 / 0100000
            `OP_IMM: begin
                if (!(funct3 == 3'b001 && funct7 != 7'b0000000) &&
                    !(funct3 == 3'b101 && funct7 != 7'b0000000 && funct7 != 7'b0100000)) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    imm_sel   = `IMM_I;
                    wb_sel    = `WB_ALU;
                    illegal   = 1'b0;
                    case (funct3)
                        3'b000:  alu_op = `ALU_ADD;
                        3'b001:  alu_op = `ALU_SLL;               // shamt = imm[4:0]
                        3'b010:  alu_op = `ALU_SLT;
                        3'b011:  alu_op = `ALU_SLTU;
                        3'b100:  alu_op = `ALU_XOR;
                        3'b101:  alu_op = funct7[5] ? `ALU_SRA : `ALU_SRL;
                        3'b110:  alu_op = `ALU_OR;
                        default: alu_op = `ALU_AND;               // 3'b111
                    endcase
                end
            end

            // ---- loads: lb lh lw lbu lhu (funct3 vai para a LSU) --------------
            `OP_LOAD: begin
                if (funct3 == 3'b000 || funct3 == 3'b001 || funct3 == 3'b010 ||
                    funct3 == 3'b100 || funct3 == 3'b101) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    alu_op    = `ALU_ADD;                          // endereço = rs1 + imm
                    imm_sel   = `IMM_I;
                    mem_read  = 1'b1;
                    wb_sel    = `WB_MEM;
                    illegal   = 1'b0;
                end
            end

            // ---- stores: sb sh sw ---------------------------------------------
            `OP_STORE: begin
                if (funct3 == 3'b000 || funct3 == 3'b001 || funct3 == 3'b010) begin
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    alu_op    = `ALU_ADD;                          // endereço = rs1 + imm
                    imm_sel   = `IMM_S;
                    mem_write = 1'b1;
                    illegal   = 1'b0;
                end
            end

            // ---- desvios: beq bne blt bge bltu bgeu (010 e 011 não existem) ---
            `OP_BRANCH: begin
                if (funct3 != 3'b010 && funct3 != 3'b011) begin
                    imm_sel   = `IMM_B;
                    branch    = 1'b1;                              // u_branch compara rd1 e rd2
                    illegal   = 1'b0;
                end
            end

            // ---- lui: rd = 0 + imm ----------------------------------------------
            `OP_LUI: begin
                reg_write = 1'b1;
                asel      = `ASEL_ZERO;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            // ---- auipc: rd = pc + imm -------------------------------------------
            `OP_AUIPC: begin
                reg_write = 1'b1;
                asel      = `ASEL_PC;
                bsel      = `BSEL_IMM;
                alu_op    = `ALU_ADD;
                imm_sel   = `IMM_U;
                wb_sel    = `WB_ALU;
                illegal   = 1'b0;
            end

            // ---- jal: rd = pc + 4; destino = pc + imm (calculado no next_pc) --
            `OP_JAL: begin
                reg_write = 1'b1;
                imm_sel   = `IMM_J;
                wb_sel    = `WB_PC4;
                jal       = 1'b1;
                illegal   = 1'b0;
            end

            // ---- jalr: rd = pc + 4; destino = (rs1 + imm) & ~1 ----------------
            `OP_JALR: begin
                if (funct3 == 3'b000) begin
                    reg_write = 1'b1;
                    asel      = `ASEL_RS1;
                    bsel      = `BSEL_IMM;
                    alu_op    = `ALU_ADD;
                    imm_sel   = `IMM_I;
                    wb_sel    = `WB_PC4;
                    jalr      = 1'b1;
                    illegal   = 1'b0;
                end
            end

            // ---- fence: tratado como nop ----------------------------------------
            `OP_FENCE: begin
                if (funct3 == 3'b000) illegal = 1'b0;
            end

            // ---- ecall / ebreak: só as duas codificações exatas ----------------
            `OP_SYSTEM: begin
                if (instr == `INSTR_ECALL) begin
                    is_ecall  = 1'b1;
                    illegal   = 1'b0;
                end else if (instr == `INSTR_EBREAK) begin
                    is_ebreak = 1'b1;
                    illegal   = 1'b0;
                end
            end

            default: ;   // opcode desconhecido: mantém os padrões (illegal = 1)
        endcase
    end
endmodule
`default_nettype wire
