// instruction memory stub

module instr_mem
import riscv_params::*;
(
    input 	logic				reset,

	input	logic	[XLEN-1:0]	addr,

    output	logic	[XLEN-1:0] data
);

localparam mem_start = 'h1000 >> 2;

logic	[24:0]	addr_wd;	// 32-bit word address

assign addr_wd	= addr[26:2] - mem_start; 

always_comb begin
	case(addr_wd)
		'd0 : data = 32'h301022f3;		// [0x1000]	csrrs t0, misa, x0 --> t0 = MISA
        'd1 : data = 32'h123442b7;		// [0x1004]	lui t0, 0x12344 	--> t0(x5)   = 0x12344000
        'd2 : data = 32'h00128293;		// [0x1008]	addi t0, t0, 1	--> t0(x5)   = 0x12344001
        'd3 : data = 32'h00200313;		// [0x100C]	addi t1, x0, 2	--> t1(x6)   = 0x0002
        'd4 : data = 32'h00200313;		// [0x1010]	addi t1, x0, 2	--> t1(x6)   = 0x0002
		'd5 : data = 32'h006283b3;		// [0x1014]	add t2, t0, t1	--> t2(x7)   = 0x12344003
		'd6 : data = 32'h00001e37;		// [0x1018]	lui t3, 1		--> t3(x28)  = 0x1000
		'd7 : data = 32'h007e2223;		// [0x101C]	sw t2, 4(t3)		--> [0x1004] = 0x12344003
		'd8 : data = 32'h004e2283;		// [0x1020]	lw t0, 4(t3)		--> t0(x5)   = 0x12344003
		'd9 : data = 32'h026282b3;		// [0x1024]	mul t0, t0, t1	--> t0(x5)   = 0x24688006
		'd10: data = 32'h03c2e2b3;		// [0x1028]	rem t0, t0, t3	--> t0(x5)   = 0x00000006
		'd11: data = 32'h00600313;		// [0x102C]	addi t1, x0, 0x6	--> t1(x6)   = 0x0006
		'd12: data = 32'h00628463;		// [0x1030]	beq t0, t1, 0x0008	--> skip instruction if t0 == 0x0006
		'd13: data = 32'h00000000;		// [0x1034]	(INVALID OPCODE)
		'd14: data = 32'h00a00393;		// [0x1038] addi t2, x0, 10	--> t2(x7) = 10  (0x000a)
		'd15: data = 32'h00630313;		// [0x103C]	addi t1, t1, 0x0006	--> t1(x6) = 12, 18, 24, 30, 36, 42, 48, 54, 60, 66 = 0x42
		'd16: data = 32'hfff38393;		// [0x1040]	addi t2, t2, -1	--> t2(x7) = 9, 8, 7, 6, 5, 4, 3, 2, 1, 0
		'd17: data = 32'hfe039ce3;		// [0x1034]	bne t2, x0, -8	--> add 6 again to t1 until t2 is zero
		'd18: data = 32'h00000013;		// [0x1038]	addi x0, x0, 0 	--> NOP
		default:data = 32'h00000000;
	endcase
end

endmodule
