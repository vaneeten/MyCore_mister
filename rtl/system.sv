`timescale 1ns/1ns

module system
(
	input				clk,
	input				clk_sdram,
	input				reset,

	// output reg 	[26:0]	sdram_addr,
	// input		[31:0]	sdram_dout,	// 32-bit data output to cpu
	// output reg	[31:0]	sdram_din,	// 32-bit data input from cpu to ram
	// output				sdram_we,
	// output				sdram_rd,
	// input				sdram_ready,

    // SDRAM interface
    inout	[15:0]		sdram_dq,
    output	[12:0]		sdram_a,
    output	[1:0]		sdram_ba,
    output				sdram_dqmh,
    output				sdram_dqml,
    output				sdram_nwe,
    output				sdram_nras,
    output				sdram_ncas,
    output				sdram_ncs,
	output				sdram_clk,
    output				sdram_cke,


	output				hvcnt_atzero,

	input 			 	term_ready,
	output	reg	[7:0]	term_out_char,
	output	reg			term_write_en,

	// input reg [10:0] ps2_key
	input	reg	[7:0]	ascii_code,
	input	logic		ascii_code_new,
	input	logic 		ps2_toggle
);

// `define USE_SDRAM_PSX
`define USE_DCACHE
`define USE_ICACHE
`define USE_SDRAM_Z486


reg  [26:0] sdram_addr;		// 27 bit address for 8bit mode.
wire [31:0] sdram_dout;		// data output to cpu                                                              
reg  [31:0] sdram_din;		// data input from cpu                                                             
reg         sdram_we;		// cpu requests write enable
reg         sdram_rd;		// cpu requests read enable
wire        sdram_req_ack;	// request accepted  WAS: dout is valid. Ready to accept new read/write.   
wire		sdram_data_ready;	// dout is valid

reg last_ps2_toggle = 1'b0;

logic init_done = 1'b0;

typedef enum logic [3:0] {	
							INIT_CPU,
							TEST_CPU
						} initstate_t;

initstate_t initstate;


localparam XLEN = 32;

logic	[26:0]	pc;
logic	[XLEN-1:0]	inst;
logic	test_reset;

logic	[26:0]		inst_addr;
logic	[XLEN-1:0]	inst_data;
logic				inst_req, inst_req_ack, inst_ready;


instr_mem instr_mem (
	.reset	(reset | test_reset),
	.addr   (inst_addr),
	.data	(inst_data)
);

///////////////////////   CPU CORE   ///////////////////////////////

logic	[26:0]		cpu_ram_addr;
logic	[XLEN-1:0]	data_to_cpu;	// data from  memory/cache out to cpu
logic	[XLEN-1:0]	data_from_cpu;	// data from cpu into from memory/cache
// logic				cpu_ram_we;
// logic				cpu_ram_rd;
logic				cpu_ram_req;	// R/W request by CPU
logic				cpu_ram_wnr;	// write not read (write == 1)
logic				cpu_ram_ready;	// we or rd request accepted

logic				core_fault, core_fault_triggered;

`ifdef USE_DCACHE

	logic				cpu_ram_req_ack;	// ram acknowledges request
	logic				sdram_wnr;			// write not-read
	logic				sdram_req;			// strobe

`endif


rv32i_core risc_core (
	.clk_sys		(clk),
	.reset			(reset | test_reset),
	.inst_req		(inst_req),
	// .inst_req_ack	(inst_req_ack),
	.inst			(inst),
	.pc				(pc),
	.inst_ready		(inst_ready),

	.ram_addr		(cpu_ram_addr),
	.ram_dread		(data_to_cpu),	// 32-bit data output to cpu
	.ram_dwrite		(data_from_cpu),	// 32-bit data input from cpu to ram
	.ram_data_ready	(cpu_ram_ready),

	.ram_req		(cpu_ram_req),
	// .ram_req_ack	(cpu_ram_req_ack),
	.ram_wnr		(cpu_ram_wnr),

	.core_fault		(core_fault)
);
            	

///////////////////////   MAIN RAM   ///////////////////////////////

`ifdef USE_SDRAM_Z486

localparam FREQ = 100_000_000;

logic				sdram_busy;

sdram_z386 #(
	.FREQ      (FREQ /* default 64_800_000 */),
	.HAS_DQM   (1'b0 ),
	.FAST_GRADE(1'b0 )
) mainram (
	.SDRAM_DQ       (sdram_dq),
	.SDRAM_A        (sdram_a),
	.SDRAM_DQM      ({sdram_dqmh,sdram_dqml}),
	.SDRAM_BA       (sdram_ba),
	.SDRAM_nWE      (sdram_nwe),
	.SDRAM_nRAS     (sdram_nras),
	.SDRAM_nCAS     (sdram_ncas),
	.SDRAM_nCS      (sdram_ncs),
	.SDRAM_CKE      (sdram_cke),
	.clk            (clk),
	.resetn         (~reset),
	.nce            (1'b0),
	.refresh_allowed(1'b1),
	.busy           (sdram_busy),
	.sdram_size     (2'b11),	// 128 MB

	// port 0 - CPU (via main_memory, valid/ready)
	.valid0         (sdram_req),			// request valid (held until ready)
	.ready0         (sdram_req_ack),		// 1-cycle pulse: request accepted
	.wr0            (sdram_wnr),			// 1: write (single dword), 0: read
	.addr0          (sdram_addr),			// byte address (bits [1:0] ignored)
	.din0           (sdram_din),			// 32-bit write data
	.dout0          (sdram_dout),			// 32-bit read data
	.be0            (4'b1111),				// byte enable
	.resp_valid0    (sdram_data_ready),		// pulses when a 32-bit read word is ready
	.burst_cnt0     (4'd1),					// read burst dwords (max 15)
	.burst_done0    (),						// pulses when read burst completes	

	// port 1 - DMA (valid/ready with hold register)
	.valid1         (1'b0),
	.ready1         (),
	.wr1            (1'b0),
	.addr1          (27'd0),
	.din1           (32'd0),
	.dout1          (),
	.be1            (4'd0),
	.resp_valid1    (),
	.burst_cnt1     (4'd0),
	.burst_done1    (),

	// port 2 - unused
	.valid2         (1'b0),
	.ready2         (),
	.wr2            (1'b0),
	.addr2          (27'd0),
	.din2           (32'd0),
	.dout2          (),
	.be2            (4'd0),
	.resp_valid2    (),
	.burst_cnt2     (4'd0),
	.burst_done2    ()
);

`else

mainram mainram (
	.reset       (reset),
	.clk_sdram   (clk_sdram),
	.SDRAM_DQ    (sdram_dq),
	.SDRAM_A     (sdram_a),
	.SDRAM_DQML  (sdram_dqml),
	.SDRAM_DQMH  (sdram_dqmh),
	.SDRAM_BA    (sdram_ba),
	.SDRAM_nCS   (sdram_ncs),
	.SDRAM_nWE   (sdram_nwe),
	.SDRAM_nRAS  (sdram_nras),
	.SDRAM_nCAS  (sdram_ncas),
	.SDRAM_CLK	 (sdram_clk),
	.SDRAM_CKE   (sdram_cke),
	.sdram_addr  (sdram_addr),
	.sdram_dout32(sdram_dout),
	.sdram_din32 (sdram_din),
	.sdram_we    (sdram_we),
	.sdram_rd    (sdram_rd),
	.sdram_ready (sdram_ready)
);

`endif

///////////////////////   INSTRUCTION CACHE   ///////////////////////////////

`ifdef USE_DCACHE

	logic	uncached = 1'b0;	// only 1 for memory mapped IO

	d_cache dcache (
		.p_a		(cpu_ram_addr),
		.p_dout		(data_from_cpu),
		.p_din		(data_to_cpu),
		.p_req		(cpu_ram_req),
		.p_req_ack	(cpu_ram_req_ack),
		.p_rw		(cpu_ram_wnr),
		.uncached	(uncached),
		.p_ready	(cpu_ram_ready),
		.clk		(clk),
		.clrn		(~reset),
		.m_a		(sdram_addr),
		.m_dout		(sdram_dout),
		.m_din		(sdram_din),
		.m_req		(sdram_req),
		.m_req_ack	(sdram_req_ack),
		.m_rw		(sdram_wnr),
		.m_ready 	(sdram_data_ready)
	);



`else

always_comb begin
	sdram_addr = cpu_ram_addr;
	data_to_cpu = sdram_dout;
	sdram_din = data_from_cpu;
	sdram_we = cpu_ram_we;
	sdram_rd = cpu_ram_rd;
	cpu_ram_ready = sdram_ready;

end

`endif

`ifdef USE_ICACHE
d_cache i_cache (
	.p_a      (pc),
	.p_dout   (32'd0),
	.p_din    (inst),
	.p_req    (inst_req),
	.p_req_ack(inst_req_ack),
	.p_rw     (1'b0),
	.uncached (1'b0),
	.p_ready  (inst_ready),
	.clk      (clk),
	.clrn     (~reset),
	.m_a      (inst_addr),
	.m_dout   (inst_data),
	.m_din    (),
	.m_req    (),
	.m_req_ack(1'd1),
	.m_rw     (),
	.m_ready  (1'b1)
);

`else
assign inst_addr = pc;
assign inst = inst_data;
assign inst_ready = 1'b1;
`endif

logic	core_msg_handled;
localparam logic [7:0] FAULT_MSG [0:5] = '{
    "F", "A", "U", "L", "T", 8'h00
};
localparam logic [7:0] SUCCESS_MSG [0:7] = '{
    "S", "U", "C", "C", "E", "S", "S", 8'h00
};


logic	[7:0]	msg_char;
logic	[2:0]	msg_ptr;

assign msg_char = (core_fault_triggered) ? FAULT_MSG[msg_ptr] : SUCCESS_MSG[msg_ptr];

always_ff @(posedge clk) begin
	if (reset)
	begin
		initstate <= INIT_CPU;
		init_done <= 1'b0;
		test_reset <= 1'b0;
		core_msg_handled <= 1'b0;
		msg_ptr <= 'd0;
		core_fault_triggered <= 1'b0;
	end
	else if (!init_done)
	begin
		case(initstate)
			INIT_CPU: begin
				test_reset <= 1'b1;
				if (~sdram_busy)
					initstate <= TEST_CPU;
			end
			TEST_CPU: begin
				test_reset <= 1'b0;
				if (inst == 32'h00000013)	// NOP
					init_done <= 1'b1;

				if (core_fault) begin
					core_fault_triggered <= 1'b1;
					init_done <= 1'b1;
				end
			end
			default: begin
				init_done <=1'b1;
			end
		endcase
	end
	else
	begin
		test_reset <= 1'b1;	// keep cpu in reset state
		if (term_ready)
		begin
			if (ascii_code_new && ps2_toggle != last_ps2_toggle)
			begin
				term_out_char <= ascii_code;
				term_write_en <= 1'b1;
				last_ps2_toggle <= ps2_toggle;
			end
			else if (~core_msg_handled) begin
				if (msg_char == 'd0)
					core_msg_handled <= 1'b1;
				else begin
					term_out_char <= msg_char;	// F
					term_write_en <= 1'b1;
					msg_ptr <= msg_ptr + 'd1;
				end
			end
			else begin
				term_write_en <= 1'b0;
				last_ps2_toggle <= ps2_toggle;
			end
		end
		else if (!term_ready)
		begin
			term_write_en <= 1'b0;
		end
		
	end
end

endmodule
