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
	output reg	[7:0]	term_out_char,
	output reg			term_write_en,

	// input reg [10:0] ps2_key
	input reg	[7:0]	ascii_code,
	input logic			ascii_code_new,
	input logic 		ps2_toggle

);

// `define USE_SDRAM_PSX
// `define USE_DCACHE


reg  [26:0] sdram_addr;		// 27 bit address for 8bit mode.
wire [31:0] sdram_dout;		// data output to cpu                                                              
reg  [31:0] sdram_din;		// data input from cpu                                                             
reg         sdram_we;		// cpu requests write enable
reg         sdram_rd;		// cpu requests read enable
wire        sdram_ready;	// dout is valid. Ready to accept new read/write.   


reg last_ps2_toggle = 1'b0;

logic init_done = 1'b0;

typedef enum logic [3:0] {	
							INIT_CPU,
							TEST_CPU
						} initstate_t;

initstate_t initstate;


localparam XLEN = 32;

logic	[XLEN-1:0]	pc;
logic	[XLEN-1:0]	inst;
logic	test_reset;


instr_mem instr_mem (
	.clk  (clk),
	.reset(reset | test_reset),
	.pc   (pc),
	.instr(inst)
);

///////////////////////   CPU CORE   ///////////////////////////////

logic	[26:0]		cpu_ram_addr;
logic	[XLEN-1:0]	data_to_cpu;	// data from  memory/cache out to cpu
logic	[XLEN-1:0]	data_from_cpu;	// data from cpu into from memory/cache
logic				cpu_ram_we;
logic				cpu_ram_rd;
logic				cpu_ram_ready;

`ifdef USE_DCACHE

	logic				cpu_ram_req;		// R/W request by CPU
	logic				cpu_ram_wnr;	// write not read (write == 1)
	logic				sdram_wnr;			// write not-read
	logic				sdram_req;			// strobe

	always_comb begin
			sdram_we =  sdram_wnr & sdram_req;
			sdram_rd = ~sdram_wnr & sdram_req;

			cpu_ram_req = cpu_ram_we | cpu_ram_rd;
			cpu_ram_wnr = cpu_ram_we;
	end

`endif


rv32i_core risc_core (
	.clk_sys		(clk),
	.reset			(reset | test_reset),
	.inst			(inst),
	.pc				(pc),
	.ram_addr		(cpu_ram_addr),
	.ram_dread		(data_to_cpu),	// 32-bit data output to cpu
	.ram_dwrite		(data_from_cpu),	// 32-bit data input from cpu to ram
	.ram_we_pulse	(cpu_ram_we),
	.ram_rd_pulse	(cpu_ram_rd),
	.ram_ready		(cpu_ram_ready)
);
            	

///////////////////////   MAIN RAM   ///////////////////////////////

`ifndef USE_SDRAM_PSX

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

`else

logic		sdram_req;		// cpu requests sdram read or write                                                             
logic		sdram_rnw;

sdram_psx mainram (
	.init            (reset),
	.clk             (clk_sdram),
	.clk_base        (clk_sys),
	.SDRAM_EN        (1'b1),
	.SDRAM_DQ        (SDRAM_DQ),
	.SDRAM_A         (SDRAM_A),
	.SDRAM_DQML      (SDRAM_DQML),
	.SDRAM_DQMH      (SDRAM_DQMH),
	.SDRAM_BA        (SDRAM_BA),
	.SDRAM_nCS       (SDRAM_nCS),
	.SDRAM_nWE       (SDRAM_nWE),
	.SDRAM_nRAS      (SDRAM_nRAS),
	.SDRAM_nCAS      (SDRAM_nCAS),
	.SDRAM_CKE       (SDRAM_CKE),
	.SDRAM_CLK       (SDRAM_CLK),
	.refreshForce    (1'b0),
	.ram_idle        (sdram_ready),
	.ch1_addr        (27'h0),
	// .ch1_dout        (ch1_dout),
	// .ch1_dout32      (ch1_dout32),
	.ch1_din         (16'h0),
	.ch1_req         (1'b0),
	.ch1_rnw         (1'b0),
	.ch1_dma         (1'b0),
	.ch1_cntDMA      (2'h0),
	.ch1_cache       (1'b0),
	// .ch1_ready       (ch1_ready),
	// .cache_wr        (cache_wr),
	// .cache_data      (cache_data),
	// .cache_addr      (cache_addr),
	// .dma_wr          (dma_wr),
	// .dma_reqprocessed(dma_reqprocessed),
	// .dma_data        (dma_data),
	.ch2_addr        (sdram_addr),
	.ch2_dout        (sdram_dout),
	.ch2_din         (sdram_din),
	.ch2_req         (sdram_req),
	.ch2_rnw         (sdram_rnw),
	.ch2_be          (4'b1111),
	// .ch2_ready       (sdram_ready),
	.ch3_addr        (27'h0),
	// .ch3_dout        (ch3_dout),
	.ch3_din         (32'h0),
	.ch3_req         (1'b0),
	.ch3_rnw         (1'b0),
	.ch3_be          (4'h0),
	// .ch3_ready       (ch3_ready),
	.dmafifo_adr     (27'h0),
	.dmafifo_data    (32'h0),
	.dmafifo_empty   (1'b1),
	// .dmafifo_read    (dmafifo_read)
);

`endif


///////////////////////   INSTRUCTION CACHE   ///////////////////////////////

`ifdef USE_DCACHE

	logic	uncached = 1'b0;	// only 1 for memory mapped IO

	d_cache dcache (
		.p_a     (cpu_ram_addr),
		.p_dout  (data_from_cpu),
		.p_din   (data_to_cpu),
		.p_strobe(cpu_ram_req),
		.p_rw    (cpu_ram_wnr),
		.uncached(uncached),
		.p_ready (cpu_ram_ready),
		.clk     (clk),
		.clrn    (~reset),
		.m_a     (sdram_addr),
		.m_dout  (sdram_dout),
		.m_din   (sdram_din),
		.m_strobe(sdram_req),
		.m_rw    (sdram_wnr),
		.m_ready (sdram_ready)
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



always @(posedge clk) begin
	if (reset)
	begin
		// mem_test <= 1'b1;
		initstate <= INIT_CPU;
		init_done <= 1'b0;
		// ramtest_we	<= 1'b0;
		// ramtest_rd	<= 1'b0;
		test_reset <= 1'b0;
	end
	else if (!init_done)
	begin
		case(initstate)
			INIT_CPU: begin
				test_reset <= 1'b1;
				if (sdram_ready)
					initstate <= TEST_CPU;
			end
			TEST_CPU: begin
				test_reset <= 1'b0;
				if (inst == 32'h00000013)	// NOP
					init_done <= 1'b1;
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


/* For testing of memory interface */
// always_comb
// begin
// 	write_validated1 = test_read1 == test_val1;
// 	write_validated2 = test_read2 == test_val2;
// end

// always @(posedge clk) begin
// 	if (reset)
// 	begin
// 		mem_test <= 1'b1;
// 		initstate <= WRITE1;
// 		init_done <= 1'b0;
// 		ramtest_we	<= 1'b0;
// 		ramtest_rd	<= 1'b0;
// 		test_reset <= 1'b0;
// 	end
// 	else if (!init_done)
// 	begin
// 		case(initstate)
// 			WRITE1: begin
// 				if (sdram_ready) begin
// 					sdram_addr	<= test_addr;
// 					ramtest_din	<= test_val1;
// 					ramtest_we	<= 1'b1;

// 					initstate	<= WAIT_W1;					
// 				end
// 			end
// 			WAIT_W1: begin
// 				ramtest_we <= 1'b0;

// 				initstate <= WRITE2;
// 			end
// 			WRITE2: begin
// 				if (sdram_ready) begin
// 					sdram_addr	<= sdram_addr + 27'd4;
// 					ramtest_din	<= test_val2;
// 					ramtest_we	<= 1'b1;

// 					initstate	<= WAIT_W2;		
// 				end
// 			end
// 			WAIT_W2: begin
// 				if (sdram_ready) begin
// 					ramtest_we <= 1'b0;

// 					initstate <= READ1;
// 				end
// 			end
// 			READ1: begin
// 				if (sdram_ready) begin
// 					sdram_addr	<= test_addr;
// 					ramtest_rd	<= 1'b1;

// 					initstate	<= WAIT_R1;
// 				end
// 			end
// 			WAIT_R1: begin
// 				if (sdram_ready) begin
// 					test_read1	<= sdram_dout;
// 					ramtest_rd <= 1'b0;

// 					initstate	<= READ2;
// 				end
// 			end
// 			READ2: begin
// 				if (sdram_ready) begin
// 					sdram_addr	<= sdram_addr + 27'd4;
// 					ramtest_rd	<= 1'b1;

// 					initstate	<= WAIT_R2;	
// 				end			
// 			end
// 			WAIT_R2: begin
// 				if (sdram_ready) begin
// 					test_read2	<= sdram_dout;
// 					ramtest_rd	<= 1'b0;

// 					initstate	<= MEM_DONE;
// 				end				
// 			end
// 			MEM_DONE: begin
// 				if (write_validated1 && write_validated2) begin
// 					mem_test <= 1'b0;
// 					initstate = INIT_CPU;			
// 				end
// 			end
// 			INIT_CPU: begin
// 				test_reset <= 1'b1;

// 				initstate <= TEST_CPU;
// 				sdram_addr <= ram_addr[26:0];
// 			end
// 			TEST_CPU: begin
// 				sdram_addr <= ram_addr[26:0];
// 				test_reset <= 1'b0;
// 				if (inst == 32'h00000013)	// NOP
// 					init_done <= 1'b1;
// 			end
// 			default: begin
// 				init_done <=1'b1;
// 			end
// 		endcase
// 	end
// 	else
// 	begin
// 		test_reset <= 1'b1;	// keep cpu in reset state
// 		if (term_ready)
// 		begin
// 			if (ascii_code_new && ps2_toggle != last_ps2_toggle)
// 			begin
// 				term_out_char <= ascii_code;
// 				term_write_en <= 1'b1;
// 				last_ps2_toggle <= ps2_toggle;
// 			end
// 			else begin
// 				term_write_en <= 1'b0;
// 				last_ps2_toggle <= ps2_toggle;
// 			end
// 		end
// 		else if (!term_ready)
// 		begin
// 			term_write_en <= 1'b0;
// 		end
		
// 	end
// end

endmodule
