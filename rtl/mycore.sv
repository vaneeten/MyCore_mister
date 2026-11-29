`timescale 1ns/1ns

task setpixel;
	input		[11:0]	xpos;
	input		[11:0]	ypos;
	input		[11:0]	fb_width;
	input		[11:0]	fb_height;
	input		[13:0]	fb_stride;
	input		[7:0]	r, g, b;

	output reg	[63:0]	pixel64;
	output reg	[31:0]	fb_offs;
	output reg	[7:0]	fb_be;

	reg 		[11:0]	x, y;
	reg 		[31:0]	raw_offs;

	begin
		x = (xpos < fb_width) ? xpos : fb_width - 1'b1;
		y = (ypos < fb_height) ? ypos : fb_height - 1'b1;

		raw_offs = ({20'd0, y} * {18'd0, fb_stride}) + ({20'd0, x} << 2);

		pixel64 <= {8'hff, b, g, r, 8'hff, b, g, r};
		fb_be   <= raw_offs[2] ? 8'b1111_0000 : 8'b0000_1111;
		fb_offs <= {raw_offs[31:3], 3'b000};
	end
endtask



module mycore
(
	input				clk,
	input				reset,

	output reg 	[26:0]	sdram_addr,
	input		[31:0]	sdram_dout,	// 32-bit data output to cpu
	output reg	[31:0]	sdram_din,	// 32-bit data input from cpu to ram
	output				sdram_we,
	output				sdram_rd,
	input				sdram_ready,


	output				hvcnt_atzero,

	input 			 	term_ready,
	output reg	[7:0]	term_out_char,
	output reg			term_write_en,

	// input reg [10:0] ps2_key
	input reg	[7:0]	ascii_code,
	input logic			ascii_code_new,
	input logic 		ps2_toggle

);


reg last_ps2_toggle = 1'b0;

logic init_done = 1'b0;

typedef enum logic [3:0] {	
							// WRITE1,
							// WAIT_W1,
							// WRITE2,
							// WAIT_W2,
							// READ1,
							// WAIT_R1,
							// READ2,
							// WAIT_R2,
							// MEM_DONE,
							INIT_CPU,
							TEST_CPU
						} initstate_t;

initstate_t initstate;

// logic	mem_test = 1'b0;

// parameter		test_addr = 27'h1000;		// MUST BE EVEN ADDRESS DUE TO WORD ALIGNMENT
// parameter		test_val1 = 32'h1337DEAD;
// parameter		test_val2 = 32'h2337BEAD;

// reg		[31:0]	test_read1 = 32'd0;
// reg		[31:0]	test_read2 = 32'd0;

// logic write_validated1;
// logic write_validated2;

localparam XLEN = 32;

logic	[XLEN-1:0]	pc;
logic	[XLEN-1:0]	inst;
logic	test_reset;


// Logic to link SDRAM to CPU
// logic	[XLEN-1:0]	ram_addr;	// written to sdram_addr non-blocking
// logic	[XLEN-1:0]	ram_dout;	// 32-bit data output to cpu
// logic	[XLEN-1:0]	ram_din;	// 32-bit data from cpu to ram
// logic	ram_we, ram_rd, ram_ready;

// Logic to link SDRAM to RAM TEST
// logic	[XLEN-1:0]	ramtest_din;	// 32-bit data from test to ram
// logic	ramtest_we, ramtest_rd;


// always_comb begin
// 	ram_dout = sdram_dout;                      
// 	sdram_din = (mem_test) ? ramtest_din : ram_din;

// 	ram_ready = sdram_ready;

//     sdram_we = (mem_test) ? ramtest_we : ram_we;
// 	sdram_rd = (mem_test) ? ramtest_rd : ram_rd;
// end


instr_mem instr_mem (
	.clk  (clk),
	.reset(reset | test_reset),
	.pc   (pc),
	.instr(inst)
);


rv32i_core risc_core (
	.clk_sys		(clk),
	.reset			(reset | test_reset),
	.inst			(inst),
	.pc				(pc),
	.ram_addr		(sdram_addr),
	.ram_dread		(sdram_dout),	// 32-bit data output to cpu
	.ram_dwrite		(sdram_din),	// 32-bit data input from cpu to ram
	.ram_we_pulse	(sdram_we),
	.ram_rd_pulse	(sdram_rd),
	.ram_ready		(sdram_ready)
);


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
