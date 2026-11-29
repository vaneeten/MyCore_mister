module muldiv_rv32m
import riscv_params::*;
(
	input			[2:0]		func3,

	input	logic	[XLEN-1:0]	val_a, val_b,

	output	logic	[XLEN-1:0]	val_out
	// Flags:
	// output	logic				oV, Ca, Ne, Ze

);

logic	signed	[(2*XLEN)-1:0] 	signed64;
logic			[(2*XLEN)-1:0] 	unsigned64;

always_comb begin
	signed64 = 'h0;
	unsigned64 = 'h0;
	case (func3)
		MULDIV_MUL: begin
			signed64 = (signed'(val_a) * signed'(val_b));
			val_out = signed64[XLEN-1:0];
		end
		MULDIV_MULH: begin
			signed64 = (signed'(val_a) * signed'(val_b));
			val_out = signed64[(2*XLEN)-1:XLEN];
		end
		MULDIV_MULHSU: begin
			signed64 = (signed'(val_a) * signed'( {1'b0,val_b} ));
			val_out = signed64[(2*XLEN)-1:XLEN];
		end
		MULDIV_MULHU: begin
			unsigned64 = val_a * val_b;
			val_out = unsigned64[(2*XLEN)-1:XLEN];
		end
		MULDIV_DIV: begin
			val_out = (signed'(val_a) / signed'(val_b));
		end
		MULDIV_DIVU: begin
			val_out = val_a / val_b;
		end
		MULDIV_REM: begin
			val_out = (signed'(val_a) % signed'(val_b));
		end
		MULDIV_REMU: begin
			val_out = val_a % val_b;
		end
		default:	val_out = 'h0;
	endcase
end


endmodule
