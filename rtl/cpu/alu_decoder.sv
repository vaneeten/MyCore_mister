`timescale 1ns/1ns

// Harris p.409

module alu_decoder(
	input	logic	[2:0]	func3,
	input	logic			func7_5,	// bit 5
	input	logic			op_5,		// bit 5

	input	logic	[1:0]	alu_op,

	output	logic	[3:0]	alu_ctrl
);

import riscv_params::*;

always_comb begin
	case (alu_op)
		ALU_OP_ADDR: begin
			alu_ctrl = ALU_CTRL_ADD;
		end
		ALU_OP_COMP: begin	// Comparator based on Harris p. 249
			alu_ctrl = 4'b0001;	
		end
		ALU_OP_FUNC: begin
			case (func3)
				FUNC3_ADDSUB: alu_ctrl = (func7_5 & op_5) ? ALU_CTRL_SUB : ALU_CTRL_ADD;
				FUNC3_SHL	: alu_ctrl = ALU_CTRL_SHL;
				FUNC3_SLT	: alu_ctrl = ALU_CTRL_SLT;
				FUNC3_SLTU	: alu_ctrl = ALU_CTRL_SLTU;
				FUNC3_XOR	: alu_ctrl = ALU_CTRL_XOR;
				FUNC3_SHR	: alu_ctrl = (func7_5) ? ALU_CTRL_SHRA : ALU_CTRL_SHR;
				FUNC3_OR	: alu_ctrl = ALU_CTRL_OR;	
				FUNC3_AND	: alu_ctrl = ALU_CTRL_AND;
				default		: alu_ctrl = 4'b1111;	// NOT DEFINED
			endcase
		end
		default: begin
			alu_ctrl = 4'b1111;	// NOT DEFINED
		end
	endcase
end

endmodule
