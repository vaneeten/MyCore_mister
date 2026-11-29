`timescale 1ns/1ns

localparam	IMM_SRC_I = 2'b00,
			IMM_SRC_S = 2'b01,
			IMM_SRC_B = 2'b10,
			IMM_SRC_J = 2'b11;

module imm_sign_ext32(
	input	logic 			[31:0]	inst,
	input	logic			[1:0]	imm_src,

	output	logic signed	[31:0]	imm_ext
);

always_comb begin
	case(imm_src)
		IMM_SRC_I: imm_ext = signed'({{20{inst[31]}},inst[31:20]});
		IMM_SRC_S: imm_ext = signed'({{20{inst[31]}},inst[31:25],inst[11:7]});
		IMM_SRC_B: imm_ext = signed'({{20{inst[31]}},inst[31],inst[7],inst[30:25],inst[11:8]});
		IMM_SRC_J: imm_ext = signed'({{12{inst[31]}},inst[31],inst[19:12],inst[20],inst[30:21]});
		default: imm_ext = 32'h0000;
	endcase
end

endmodule
