/*
 * Implementation in progress of a RV32I type RISC-V cpu
*/

`timescale 1ns/1ns

/* 
 * Harris p.395
 * The instruction memory, register file, and data memory are all read
 * combinationally. In other words, if the address changes, then the new
 * data appears at RD after some propagation delay; no clock is involved.
 * The clock controls writing only. These memories are written only on
 * the rising edge of the clock. In this fashion, the state of the system is
 * changed only at the clock edge. The address, data, and write enable must
 * set up before the clock edge and must remain stable until a hold time
 * after the clock edge.
 *
 * Harris p.407
 * We name the multiplexers (muxes) by the signals they produce. 
 */

module rv32i_core
import riscv_params::*;
(
	input	logic				clk_sys,
	input	logic				reset,

	output	logic				inst_req,		// request pulse for instruction word, to be set until inst_req_ack
	input	logic				inst_req_ack,
	input	logic	[XLEN-1:0]	inst,		// instruction at address "pc", valid when inst_ready
	output	logic	[XLEN-1:0]	pc,
	input	logic				inst_ready,

	output	logic	[XLEN-1:0]	ram_addr,
	input	logic	[XLEN-1:0]	ram_dread,		// 32-bit data output to cpu
	output	logic	[XLEN-1:0]	ram_dwrite,		// 32-bit data input from cpu to ram
	input	logic				ram_data_ready,
	output	logic				ram_wnr,
	output	logic				ram_req,
	input	logic				ram_req_ack,

	output	logic				core_fault

);

logic	[1:0]		priv_lvl;


logic	[XLEN-1:0]	reg_s1, reg_s2, reg_d, imm_ext;	// signed value types
logic	[XLEN-1:0]	val_b, alu_rslt, muldiv_rslt;

assign	ram_addr	= alu_rslt;
assign	ram_dwrite	= reg_s2;

logic	we, rd;

logic	[XLEN-1:0]	pc_next, pc_plusN, pc_target;	// unsigned address types
logic	[1:0]		pc_src;

logic				inst_req_new; //, inst_req_old;
logic				invalid_op;

wire dcache_stall = (we | rd) & ~ram_data_ready;	// do not use ram_req here as it is deasserted after ack
wire icache_stall = ~inst_ready;

wire cpu_stall = icache_stall | dcache_stall;

assign inst_req_new = ~reset;

// assign inst_req = inst_req_new & ~inst_req_old;

typedef enum logic [1:0] {
        IDLE,
        MEM_REQUEST,
        MEM_REQ_ACK
    } state_t;

state_t ram_state, ram_next_state;
state_t inst_state, inst_next_state;


always_ff @(posedge clk_sys) begin
	// inst_req_old <= inst_req_new;
	if (reset)
	begin
		pc <= 'h1000;
		priv_lvl <= PRIV_LEVEL_M;
		ram_state <= IDLE;
		inst_state <= IDLE;
	end
	else begin
		ram_state <= ram_next_state;
		inst_state <= inst_next_state;

		if (~cpu_stall) begin
			pc <= pc_next;
		end
	end
end

always_comb begin
	ram_wnr = we;
	ram_next_state = ram_state;
    ram_req = 1'b0;

    case (ram_state)
        IDLE: begin
            if (we | rd) begin
                ram_next_state = MEM_REQUEST;
                ram_req = 1'b1;
            end
        end
        MEM_REQUEST: begin
            ram_req = 1'b1;
			if (ram_req_ack) begin
				if (ram_data_ready)
					ram_next_state = IDLE;
				else
					ram_next_state = MEM_REQ_ACK;
			end
		end
        MEM_REQ_ACK: begin
            ram_req = 1'b0;
			if (ram_data_ready)
            	ram_next_state = IDLE;
        end
        default: begin
            ram_next_state = IDLE;
        end
    endcase

	inst_next_state = inst_state;
	inst_req  =1'b0;

    case (inst_state)
        IDLE: begin
            if (inst_req_new) begin
                inst_next_state = MEM_REQUEST;
                inst_req = 1'b1;
            end
        end
        MEM_REQUEST: begin
            inst_req = 1'b1;

            if (inst_req_ack) begin
				if (inst_ready)
					inst_next_state = IDLE;
				else
                	inst_next_state = MEM_REQ_ACK;
			end
        end
        MEM_REQ_ACK: begin
            inst_req = 1'b0;
			if (inst_ready)
            	inst_next_state = IDLE;
        end
        default: begin
            inst_next_state = IDLE;
        end
    endcase

	core_fault = invalid_op;
end


assign pc_plusN = pc + XLEN_BYTES;

logic	[6:0]	op;				// The broad kind of instruction (is it arithmetic? a load? a branch?).
logic	[2:0]	func3;			// Picks the exact operation within the opcode's family (e.g. add vs. sub vs. XOR).
logic	[6:0]	func7;			// Extra bits to distinguish operations that share a funct3 (e.g. add vs. sub).
logic	[11:0]	imm_I;			// Immediate field for I-type instruction
logic	[4:0]	sel_rs1;		// Selector source register 1 - first input.
logic	[4:0]	sel_rs2;		// Selector Source register 2 - second input (if not imm_ext).
logic	[4:0]	sel_rd;			// Selector destination register - where the result goes (5 bits = one of 32 registers).
logic	[11:0]	sel_csr;		// selector CSR register

assign op		= inst[6:0];
assign func3	= inst[14:12];
assign func7	= inst[31:25];
assign imm_I	= inst[31:20];

assign sel_rs1 = inst[19:15];
assign sel_rs2 = inst[24:20];
assign sel_rd  = inst[11:7];
assign sel_csr = inst[31:20];

logic				we_c;
logic	[2:0]		imm_src;
logic				alu_src;
logic	[2:0]		result_mux_sel;
logic	[1:0]		alu_op;
logic				comp_flag;
logic	[3:0]		alu_ctrl;

logic	[XLEN-1:0]	csr_reg;	// wire from csr output to rslt_mux


main_decoder main_decoder (
	.op			(op),
	.func7		(func7),
	.we_c		(we_c),
	.imm_src	(imm_src),
	.alu_src	(alu_src),
	.ram_we		(we),
	.ram_rd		(rd),
	.result_mux	(result_mux_sel),
	.pc_src		(pc_src),
	.alu_op		(alu_op),
	.comp_flag	(comp_flag),
	.invalid_op	(invalid_op)
);

alu_decoder alu_decoder (
	.func3		(func3),
	.func7_5	(func7[5]),
	.op_5		(op[5]),
	.alu_op		(alu_op),
	.alu_ctrl	(alu_ctrl)
);

registerfile registerfile (
    .clk    		(clk_sys),
    .reset 			(reset),
	.cpu_stalled	(cpu_stall),
    .regnr_a		(sel_rs1),		// selector source register 1
    .regnr_b		(sel_rs2),		// selector source register 2
    .regnr_c		(sel_rd),		// selector destination register "rd"
    .we_c   		(we_c),			// write enable for inst_rd
    .rega   		(reg_s1),		// source register 1
    .regb   		(reg_s2),		// source register 2
    .regc   		(reg_d)			// destination register "rd"
);


imm_sign_ext_route32 imm_ext32 (
	.inst   (inst),
	.imm_src(imm_src),
	.imm_ext(imm_ext)
);


mux2 #(.N(XLEN)) mux_alu_src (
	.d0(reg_s2),
	.d1(imm_ext),
	.s (alu_src),
	.y (val_b)
);



alu_rv32i alu (
	.alu_ctrl	(alu_ctrl),
	.func3		(func3),
	.val_a		(reg_s1),
	.val_b		(val_b),
	.alu_out	(alu_rslt),
	.comp_flag	(comp_flag)		// 1: comparison true
);

adder #(.N(XLEN)) pc_adder (
	.val_a(pc),
	.val_b(imm_ext),
	.cin  (1'b0),
	.sum  (pc_target)
	// .cout ()
);

muldiv_rv32m muldiv (
	.func3  (func3),
	.val_a  (reg_s1),
	.val_b  (val_b),
	.val_out(muldiv_rslt)
);

mux3 #(
	.N(XLEN)
) pcnext_mux (
	.d0(pc_plusN),	// 00: PC_SRC_PCPLUSN
	.d1(pc_target),	// 01: PC_SRC_PCTARGET
	.d2(alu_rslt),	// 10: PC_SRC_ALURSLT
	.s (pc_src),
	.y (pc_next)
);


mux7 #(.N(XLEN)) result_mux (
	.d0(alu_rslt),		// 000: RSLT_MUX_ALU
	.d1(ram_dread),		// 001: RSLT_MUX_RAM
	.d2(pc_plusN),		// 010: RSLT_MUX_PCPLUS
	.d3(imm_ext),		// 011: RSLT_MUX_IMMEXT
	.d4(pc_target),		// 100: RSLT_MUX_PCTGT
	.d5(muldiv_rslt),	// 101: RSLT_MUX_MULDIV
	.d6(csr_reg),		// 110: RSLT_MUX_CSRREG
	.s (result_mux_sel),
	.y (reg_d)
);


logic	[1:0]		csr_ctrl;
logic				csr_mux_sel;
logic				we_csr;
logic	[XLEN-1:0]	csr_rs1_imm;
logic	[XLEN-1:0]	csr_rslt;

csr_registers csrregisters (
	.clk			(clk_sys),
	.reset			(reset),
	.cpu_stalled	(cpu_stall),
	.cur_priv_lvl	(priv_lvl),
	.regnr			(sel_csr),
	.we_csr			(we_csr),
	.reg_w			(csr_rslt),	// write output of csr_op into CSR
	.csr_reg		(csr_reg)	// read original CSR into rd
);


csr_decoder csrdecoder (
	.op      (op),
	.func3   (func3),
	.imm		(imm_I),
	.rs1_bits(sel_rs1),
	.csr_ctrl(csr_ctrl),
	.csr_mux (csr_mux_sel),
	.we_csr  (we_csr)
);

mux2 #(
	.N(32)
) csr_mux (
	.d0(reg_s1),
	.d1(imm_ext),
	.s (csr_mux_sel),
	.y (csr_rs1_imm)
);

csr_op csrop (
	.csr_ctrl(csr_ctrl),
	.rs1_imm (csr_rs1_imm),
	.csr_in  (csr_reg),
	.csr_rslt(csr_rslt)
);

endmodule

