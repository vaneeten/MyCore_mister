module csr_op
import riscv_params::*;
(
	input			[1:0]		csr_ctrl,

	input	logic	[XLEN-1:0]	rs1_imm, csr_in,

	output	logic	[XLEN-1:0]	csr_rslt

);

always_comb begin
	case (csr_ctrl)
		CSR_OP_NOWRITE: csr_rslt = 1'd0;
		CSR_OP_WR_CSR: 	csr_rslt = csr_in;
		CSR_OP_SET_CSR:	csr_rslt = csr_in &  rs1_imm;	// csr write condition in csr_decoder
		CSR_OP_CLR_CSR:	csr_rslt = csr_in & ~rs1_imm;	// csr write condition in csr_decoder
		default: csr_rslt = 'd0;
	endcase
end

endmodule
