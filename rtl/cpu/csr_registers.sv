module csr_registers
import riscv_params::*;
(
    input	logic				clk,
    input	logic				reset,
	input	logic				cpu_stalled,
	input	logic	[1:0]		cur_priv_lvl,

    input	logic	[11:0]		regnr,
	input	logic				we_csr,

    input logic 	[XLEN-1:0]  reg_w,
    output logic	[XLEN-1:0]  csr_reg
);

import misa_bits::*;

// Exceptions generated:
// * illegal-instruction
// * virtual-instruction

/* Privilege levels:
 * 00 : [U]nprivileged / User level
 * 01 : [S]upervisor level (Operating System)
 * 10 : [H]ypervisor level
 * 11 : [M]achine level (most privileged)
 */

reg[XLEN-1:0]	csr_s_trap_set[CSR_S_SSTATUS:CSR_S_SCOUNTEREN];		// Supervisor Trap Setup
reg[XLEN-1:0]	csr_s_trap_hnd[CSR_S_SSCRATCH:CSR_S_SIP];			// Supervisor Trap Handling
reg[XLEN-1:0]	csr_m_mach_inf[CSR_M_MVENDORID:CSR_M_MCONFIGPTR];	// Machine Information Registers
reg[XLEN-1:0]	csr_m_trap_set[CSR_M_MSTATUS:CSR_M_MEDELEGH];		// Machine Trap Setup
reg[XLEN-1:0]	csr_m_trap_hnd[CSR_M_MSCRATCH:CSR_M_MTVAL2];		// Machine Trap Handling

logic	[1:0] 	rw_flag;				// 11 = read-only , 00/01/10 = read/write
logic	[1:0]	priv_lvl;

assign rw_flag	= regnr[11:10];
assign priv_lvl	= regnr[9:8];		// 10 = hypervisor level

logic	[1:0]	mxl;

assign mxl = (XLEN == 32)? 2'd1 : 2'd2;

localparam MISA_SPARE_BITS = XLEN - 28;

always_comb begin
	if (cur_priv_lvl >= priv_lvl) begin
			if (regnr >= CSR_S_SSTATUS && regnr <= CSR_S_SCOUNTEREN) begin		// Supervisor Trap Setup
				csr_reg = csr_s_trap_set[regnr];
			end
			else if (regnr >= CSR_S_SSCRATCH && regnr <= CSR_S_SIP) begin			// Supervisor Trap Handling
				csr_reg = csr_s_trap_hnd[regnr];
			end 
			else if (regnr >= CSR_M_MVENDORID && regnr <= CSR_M_MCONFIGPTR) begin	// Machine Information Registers
				csr_reg = csr_m_mach_inf[regnr];
			end
			else if (regnr >= CSR_M_MSTATUS && regnr <= CSR_M_MEDELEGH) begin		// Machine Trap Setup
				csr_reg = csr_m_trap_set[regnr];
			end
			else if (regnr >= CSR_M_MSCRATCH && regnr <= CSR_M_MTVAL2) begin		// // Machine Trap Handling
				csr_reg = csr_m_trap_hnd[regnr];
			end
			else begin
				csr_reg = 'h2345bcde;
			end
	end
	else begin	// illegal instruction
		csr_reg = 'h1234abcd;
	end
end


always_ff @(posedge clk)
begin
    if (reset)
    begin
        for (int i=CSR_S_SSTATUS; i <= CSR_S_SCOUNTEREN; i++)
            csr_s_trap_set[i] <= 0;
        for (int i=CSR_S_SSCRATCH; i <= CSR_S_SIP; i++)
            csr_s_trap_hnd[i] <= 0;
        for (int i=CSR_M_MVENDORID; i <= CSR_M_MCONFIGPTR; i++)
            csr_m_mach_inf[i] <= 0;
        for (int i=CSR_M_MSTATUS; i <= CSR_M_MEDELEGH; i++)
            csr_m_trap_set[i] <= 0;
        for (int i=CSR_M_MSCRATCH; i <= CSR_M_MTVAL2; i++)
            csr_m_trap_hnd[i] <= 0;

		csr_m_trap_set[CSR_M_MISA] = {mxl, {MISA_SPARE_BITS{1'b0}}, MISA_I | MISA_M};
    end
    else
	if (we_csr & cur_priv_lvl >= priv_lvl & rw_flag != CSR_READONLY & ~cpu_stalled)
	begin
		if (regnr >=CSR_S_SSTATUS && regnr <= CSR_S_SCOUNTEREN) begin			// Supervisor Trap Setup
			csr_s_trap_set[regnr] <= reg_w;
		end 
		else if (regnr >= CSR_S_SSCRATCH && regnr <= CSR_S_SIP) begin			// Supervisor Trap Handling
			csr_s_trap_hnd[regnr] <= reg_w;
		end 
		else if (regnr >= CSR_M_MVENDORID && regnr <= CSR_M_MCONFIGPTR) begin	// Machine Information Registers
			csr_m_mach_inf[regnr] <= reg_w;
		end
		else if (regnr >= CSR_M_MSTATUS && regnr <= CSR_M_MEDELEGH) begin		// Machine Trap Setup
			csr_m_trap_set[regnr] <= reg_w;
		end
		else if (regnr >= CSR_M_MSCRATCH && regnr <= CSR_M_MTVAL2) begin		// // Machine Trap Handling
			csr_m_trap_hnd[regnr] <= reg_w;
		end
		else begin
				
		end

	end
	else
	begin	// illegal instruction
		
	end
 
end

endmodule
