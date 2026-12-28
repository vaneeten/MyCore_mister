module csr_decoder
(
	input	logic	[6:0]	op,
	input	logic	[2:0]	func3,
	input	logic	[4:0]	rs1_bits,
	input	logic	[11:0]	imm,


	output	logic	[1:0]	csr_ctrl,
	output	logic			csr_mux,
	output	logic			we_csr
);

import riscv_params::*;
import registernames::*;

always_comb begin
	if (op == OP_I_TYPE_CSR)	// 115
	begin
		case (func3)
			CSR_F3_SYSTEM: begin
				case (imm)
					12'd0: begin	// ECALL
						
					end
					12'd1: begin	// EBREAK
						
					end
					12'd2: begin	// URET
						
					end
					12'd258: begin	// SRET
						
					end
					12'd770: begin	// MRET
						
					end
					default: begin
						
					end
				endcase
				csr_ctrl	= CSR_OP_NOWRITE;
				csr_mux		= 1'b0;
				we_csr		= 1'b0;
			end
			CSR_F3_CSRRW : begin
				csr_ctrl	= CSR_OP_WR_CSR;
				csr_mux		= 1'b0;
				we_csr		= 1'b1;
			end
			CSR_F3_CSRRS :	begin
				csr_ctrl	= CSR_OP_SET_CSR;
				csr_mux		= 1'b0;
				we_csr		= (rs1_bits == REG_zero)? 1'b0: 1'b1;
			end
			CSR_F3_CSRRC :	begin
				csr_ctrl	= CSR_OP_CLR_CSR;
				csr_mux		= 1'b0;
				we_csr		= (rs1_bits == REG_zero)? 1'b0: 1'b1;
			end
			CSR_F3_CSRRWI:	begin
				csr_ctrl	= CSR_OP_WR_CSR;
				csr_mux		= 1'b1;
				we_csr		= 1'b1;
			end
			CSR_F3_CSRRSI:	begin
				csr_ctrl	= CSR_OP_SET_CSR;
				csr_mux		= 1'b1;
				we_csr		= (rs1_bits == 5'd0)? 1'b0: 1'b1;
			end
			CSR_F3_CSRRCI:	begin
				csr_ctrl	= CSR_OP_CLR_CSR;
				csr_mux		= 1'b1;
				we_csr		= (rs1_bits == 5'd0)? 1'b0: 1'b1;			
			end
			default: begin
				csr_ctrl	= CSR_OP_NOWRITE;
				csr_mux		= 1'b0;
				we_csr		= 1'b0;
			end
		endcase
	end
	else
	begin
		csr_ctrl	= 2'd0;		
		csr_mux		= 1'b0;
		we_csr		= 1'b0;
	end
end

endmodule

