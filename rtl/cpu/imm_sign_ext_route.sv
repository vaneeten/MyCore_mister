`timescale 1ns/1ns

module imm_sign_ext_route32(
	input	logic 	[31:0]	inst,
	input	logic	[2:0]	imm_src,

	output	logic	[31:0]	imm_ext
);

import riscv_params::*;

always_comb begin
	case(imm_src)
		IMM_SRC_I:		imm_ext = {{20{inst[31]}},inst[31:20]};
		IMM_SRC_S:		imm_ext = {{20{inst[31]}},inst[31:25],inst[11:7]};
		IMM_SRC_B:		imm_ext = {{20{inst[31]}},inst[31],inst[7],inst[30:25],inst[11:8]};
		IMM_SRC_J:		imm_ext = {{12{inst[31]}},inst[31],inst[19:12],inst[20],inst[30:21]};
		IMM_SRC_U:		imm_ext = {inst[31:12],12'b0};
		IMM_SRC_CSR:	imm_ext = {27'b0, inst[19:15]};
		default:		imm_ext = 32'h0000;
	endcase
end

endmodule
