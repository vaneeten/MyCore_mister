

/*
 * alu_ctrl bits (func3, func7[5])
 *      3  2  1  0
 * ---------------
 * ADD  0  0  0  0
 * SUB  0  0  0  1
 * <<   0  0  1  0
 * ---  0  0  1  1
 * SLT  0  1  0  0
 * ---  0  1  0  1 
 * SLTU 0  1  1  0
 * XOR  1  0  0  0
 * ---  1  0  0  1
 * >>   1  0  1  0
 * >>>  1  0  1  1
 * OR   1  1  0  0
 * ---  1  1  0  1
 * AND  1  1  1  0
 *
 * alu_ctrl[0] drives the inverter and the carry input of the adder to achieve SUBtraction
 * As in Harris p.247
 */

module alu_rv32i
import riscv_params::*;
(
	input			[3:0]		alu_ctrl,

	input	logic	[XLEN-1:0]	val_a, val_b,

	output	logic	[XLEN-1:0]	alu_out,
	// Flags:
	output	logic				oV, Ca, Ne, Ze

);

import riscv_params::*;
/*
 * ALU Basics: Harris p.247
 */


logic	[XLEN-1:0]	val_b2;
logic	[XLEN-1:0]	sum_val, or_val, and_val, xor_val, slt_val, sltu_val, shl_val, shr_val, shra_val;

logic				cout;

mux2 #(
	.N(XLEN)
 ) mux2_alu (
	.d0(val_b),
	.d1(~val_b),
	.s (alu_ctrl[0]),
	.y (val_b2)
);

adder #(
	.N(XLEN)
 ) adder_alu (
	.val_a(val_a),
	.val_b(val_b2),
	.cin  (alu_ctrl[0]),
	.sum  (sum_val),
	.cout (cout)
);

assign or_val = val_a | val_b;
assign and_val = val_a & val_b;
assign xor_val = val_a ^ val_b;

assign shl_val = val_a << val_b;
assign shr_val = val_a >> val_b;
assign shra_val = unsigned'( signed'(val_a) >>>  val_b );

// Flags (Harris p.248):
logic	xnor_a_b_ctrl0;	
logic	xor_a_sum;

assign xnor_a_b_ctrl0	= ~(val_a[XLEN-1] ^ val_b[XLEN-1] ^ alu_ctrl[0]);
assign xor_a_sum		= (val_a[XLEN-1] ^ sum_val[XLEN-1]);

assign oV	= xnor_a_b_ctrl0 & xor_a_sum & ~alu_ctrl[1];
assign Ca	= cout & ~alu_ctrl[0];
assign Ne	= alu_out[31];
assign Ze	= & (~alu_out);	// reduction-operator and

// SLT with overflow detection (Harris p.251)

assign slt_val	= {31'h0, (sum_val[XLEN-1] ^ oV)};
assign sltu_val	= (val_a < val_b) ? 1'b1 : 1'b0;


// localparam	[3:0]	ALU_ADD  =	4'b0000,
// 					ALU_SUB  =	4'b0001,
// 					ALU_SHL  = 	4'b0010,
// 					ALU_SLT  =	4'b0100,
// 					ALU_SLTU = 	4'b0110,
// 					ALU_XOR  =	4'b1000,
// 					ALU_SHR  =	4'b1010,
// 					ALU_SHRA =	4'b1011,
// 					ALU_OR	 =	4'b1100,
// 					ALU_AND  =	4'b1110;
					


always_comb begin
	case (alu_ctrl)
		ALU_CTRL_ADD:	alu_out = sum_val;
		ALU_CTRL_SUB:	alu_out = sum_val;	// is actually SUB due to inversion b, alu_ctrl[0], and cin
		ALU_CTRL_AND:	alu_out = and_val;
		ALU_CTRL_OR:	alu_out = or_val;
		ALU_CTRL_XOR:	alu_out = xor_val;
		ALU_CTRL_SLT:	alu_out = slt_val;
		ALU_CTRL_SLTU:	alu_out = sltu_val;
		ALU_CTRL_SHL:	alu_out = shl_val;
		ALU_CTRL_SHR:	alu_out = shr_val;
		ALU_CTRL_SHRA:	alu_out = shra_val;
		default:		alu_out = 'd0;
	endcase
end


endmodule

module adder #(parameter N = 8)
(
	input	[N-1:0]	val_a,
	input	[N-1:0]	val_b,
	input	logic	cin,
	output	logic	[N-1:0] sum,
	output	logic	cout
);

// slang lint_off arith-op-mismatch
assign {cout, sum} = {1'b0,val_a} + {1'b0,val_b} + cin;
// slang lint_oon arith-op-mismatch

endmodule
