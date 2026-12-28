// instruction memory stub

module instr_mem
import riscv_params::*;
(
    input	logic				clk,
    input 	logic				reset,

	input	logic	[XLEN-1:0]	pc,

    output	logic	[XLEN-1:0] instr
);

localparam mem_start = 'h1000 >> 2;
localparam mem_length = 'h1000;

logic	[XLEN-3:0]	pc_wd;	// 32-bit word address

assign pc_wd = pc[31:2]; 

reg [XLEN-1:0] instr_memory [mem_start:mem_start +mem_length] = '{default: '0};

assign instr = (pc_wd < mem_start + mem_length ) ? instr_memory[pc_wd] : 32'h00000013;

always_ff @(posedge clk)
begin
    if (reset)
    begin
		instr_memory[mem_start]    <= 32'h301022f3;		// [0x1000]	csrrs t0, misa, x0 --> t0 = MISA
        instr_memory[mem_start+1]  <= 32'h123442b7;		// [0x1004]	lui t0, 0x12344 	--> t0(x5)   = 0x12344000
        instr_memory[mem_start+2]  <= 32'h00128293;		// [0x1008]	addi t0, t0, 1	--> t0(x5)   = 0x12344001
        instr_memory[mem_start+3]  <= 32'h00200313;		// [0x100C]	addi t1, x0, 2	--> t1(x6)   = 0x0002
		instr_memory[mem_start+4]  <= 32'h006283b3;		// [0x1010]	add t2, t0, t1	--> t2(x7)   = 0x12344003
		instr_memory[mem_start+5]  <= 32'h00001e37;		// [0x1014]	lui t3, 1		--> t3(x28)  = 0x1000
		instr_memory[mem_start+6]  <= 32'h007e2223;		// [0x1018]	sw t2, 4(t3)		--> [0x1004] = 0x12344003
		instr_memory[mem_start+7]  <= 32'h004e2283;		// [0x101C]	lw t0, 4(t3)		--> t0(x5)   = 0x12344003
		instr_memory[mem_start+8]  <= 32'h026282b3;		// [0x1020]	mul t0, t0, t1	--> t0(x5)   = 0x24688006
		instr_memory[mem_start+9]  <= 32'h03c2e2b3;		// [0x1024]	rem t0, t0, t3	--> t0(x5)   = 0x00000006
		instr_memory[mem_start+10] <= 32'h00600313;		// [0x1028]	addi t1, x0, 0x6	--> t1(x6)   = 0x0006
		instr_memory[mem_start+11] <= 32'h00628463;		// [0x102C]	beq t0, t1, 0x0008	--> skip instruction if t0 == 0x0006
		instr_memory[mem_start+12] <= 32'h00000000;		// [0x1030]	(INVALID OPCODE)
		instr_memory[mem_start+13] <= 32'h00000013;		// [0x1034]	addi x0, x0, 0 	--> NOP
    end
end

endmodule
