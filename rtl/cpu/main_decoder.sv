`timescale 1ns/1ns

// Harris p.408

module main_decoder
(
	input	logic	[6:0]	op,
	input	logic	[6:0]	func7,
	input	logic			comp_flag,

	output	logic			we_c,
	output	logic	[2:0]	imm_src,
	output	logic			alu_src,
	output	logic			ram_we,
	output	logic			ram_rd,
	output	logic	[2:0]	result_mux,
	output	logic	[1:0]	pc_src,
	output	logic	[1:0]	alu_op,

	output	logic			invalid_op
);

import riscv_params::*;

/*
 * Instruction types:
 * I-type   :   immediate operands -> addi, lw, jalr
 * U-type   :   lui, auipc *
 * S-type   :   shift instructios -> sw, sh, sb
 * R-type   :   register operands -> add, sub, and…
 * B-type   :   branch instructions -> beq, bne, blt
 * J-type   :   jump instructions -> jal
 */



always_comb begin
	invalid_op = 1'b0;
	case (op)
		OP_I_TYPE_LOAD: begin
			we_c 		=	1'b1;
			imm_src		=	IMM_SRC_I;
			alu_src		=	ALU_SRC_IMMEXT;
			ram_we		=	1'b0;
			ram_rd		=	1'b1;
			result_mux	=	RSLT_MUX_RAM;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	ALU_OP_ADDR;
		end
		OP_I_TYPE_ALU: begin
			we_c 		=	1'b1;
			imm_src		=	IMM_SRC_I;
			alu_src		=	ALU_SRC_IMMEXT;
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_ALU;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	ALU_OP_FUNC;
		end
		OP_U_TYPE_AUIPC: begin
			we_c 		=	1'b1;
			imm_src		=	IMM_SRC_U;
			alu_src		=	1'b0;	// N/A
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_PCTGT;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	2'b00;	// N/A
		end
		OP_S_TYPE: begin
			we_c 		=	1'b0;
			imm_src		=	IMM_SRC_S;
			alu_src		=	ALU_SRC_IMMEXT;
			ram_we		=	1'b1;
			ram_rd		=	1'b0;
			result_mux	=	3'b000;	// N/A
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	ALU_OP_ADDR;
		end
		OP_R_TYPE: begin
			we_c 		=	1'b1;
			imm_src		=	3'b000;	// N/A
			alu_src		=	ALU_SRC_REGS2;
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	(func7[0]) ? RSLT_MUX_MULDIV : RSLT_MUX_ALU;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	ALU_OP_FUNC;
		end
		OP_U_TYPE_LUI: begin
			we_c 		=	1'b1;
			imm_src		=	IMM_SRC_U;
			alu_src		=	1'b0;	// N/A
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_IMMEXT;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	2'b00;	// N/A
		end
		OP_B_TYPE: begin
			we_c 		=	1'b0;
			imm_src		=	IMM_SRC_B;
			alu_src		=	ALU_SRC_REGS2;
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	3'b000;	// N/A
			pc_src		=	(comp_flag)? PC_SRC_PCTARGET : PC_SRC_PCPLUSN;
			alu_op		=	ALU_OP_COMP;
		end
		OP_I_TYPE_JALR: begin
			we_c 		=	1'b0;
			imm_src		=	IMM_SRC_I;
			alu_src		=	ALU_SRC_IMMEXT;
			ram_we		=	1'b00;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_PCPLUS;
			pc_src		=	PC_SRC_ALURSLT;
			alu_op		=	ALU_OP_ADDR;
		end
		OP_J_TYPE: begin
			we_c 		=	1'b0;
			imm_src		=	IMM_SRC_J;
			alu_src		=	1'b0;	// N/A
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_PCPLUS;
			pc_src		=	PC_SRC_PCTARGET;
			alu_op		=	2'b00;	// N/A
		end
		OP_I_TYPE_CSR: begin
			we_c		= 1'b1;
			imm_src		=	IMM_SRC_CSR;
			alu_src		=	1'b0;	// N/A
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	RSLT_MUX_CSRREG;
			pc_src		=	PC_SRC_PCPLUSN;
			alu_op		=	2'b00;	// N/A
		end
		default: begin
			invalid_op = 1'b1;
			we_c 		=	1'b0;
			imm_src		=	3'b000;
			alu_src		=	1'b0;
			ram_we		=	1'b0;
			ram_rd		=	1'b0;
			result_mux	=	3'b000;
			pc_src		=	2'b00;
			alu_op		=	2'b00;
		end
	endcase
end

endmodule
