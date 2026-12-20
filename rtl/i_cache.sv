/************************************************
	The Verilog HDL code example is from the book
	Computer Principles and Design in Verilog HDL
	by Yamin Li, published by A JOHN WILEY & SONS
************************************************/
localparam XLEN	 = 32;
localparam ADDRBITS = 27;
/*
 * Cache size: 16 KBytes
 * Block size: 2 words = 8 bytes
 * Nr_of_blocks: 16*1024/8 = 2048 -> 2^11 -> 11 bits
 * Address space: 32 bits
 * Block:
 * B: 2 bits
 * W: N bits for N words in a block
 * Tag: 32 - (B+W+Block)
 */
/*
 * Cache size: 256 Bytes
 * Block size: 1 words = 4 bytes
 * Nr_of_blocks: 256/4 = 64 -> 2^6 -> 6 bits
 * Address space: 32 bits
 * Block: 6 bits
 * B: 2 bits
 * W: 1 bits for 1 words in a block
 * Tag: 32 - (2+1+6) = 23 bits
 */
localparam	CACHE_BYTES	 = 256;	//16*1024;	//256;
localparam	BLOCK_WORDS	 = 1;	//2;		//1;
localparam	BLOCK_BYTES	 = 4*BLOCK_WORDS;
localparam	CACHEBLOCKS	 = CACHE_BYTES / BLOCK_BYTES;
localparam	BLOCKBITS		= $clog2(CACHEBLOCKS);
localparam	B_BITS			= 2;
localparam	W_BITS			= $clog2(BLOCK_WORDS);
localparam	TAGBITS		 = ADDRBITS - (BLOCKBITS + B_BITS + W_BITS);
/*
 * The BLOCK bits of the address are used as an index on the Cache array and the Tag array.
 * If the TAG bits of the address match the contents of the tag array on that index,
 * we have a cache hit.
 * With a block-size of more than 1 word, not only the BLOCK bits but also the W bit(s) are used
 * as an index on the Cache array to get to the right Word
 */
module i_cache (				 			// direct mapping, 2^6 blocks, 1 word/block
	input	[ADDRBITS-1:0]	p_a,			// cpu address
	output	[XLEN-1:0]		p_din,			// cpu data from mem
	input		 			p_req,			// cpu req
	input					uncached,		// uncached
	output					p_ready,		// ready (to cpu)
	output					cache_miss,		// cache miss
	input					clk, clrn,		// clock and reset
	output [ADDRBITS-1:0]	m_a,			// mem address
	input	[XLEN-1:0]		m_dout,			// mem data out to cpu
	output					m_req,			// mem req
	input		 			m_ready			// mem ready
);
	reg						d_valid [0:CACHEBLOCKS-1];							// 1-bit valid
	reg		[TAGBITS-1:0]	d_tags	[0:CACHEBLOCKS-1];							// 24-bit tag
	reg		[XLEN-1:0]		d_data	[0:(CACHEBLOCKS*BLOCK_WORDS)-1];			// 32-bit data
	wire	[BLOCKBITS-1:0]	t_index = p_a[B_BITS+BLOCKBITS-1:B_BITS];			// block index
	wire	[BLOCKBITS-1:0]	c_index = p_a[B_BITS+W_BITS+BLOCKBITS-1:B_BITS];	// block+W index
	wire	[TAGBITS-1:0]	tag = p_a[ADDRBITS-1:ADDRBITS-TAGBITS];				// address tag
	wire					c_write;									 // cache write
	wire	[XLEN-1:0]		c_din;										// data to cache

	always @ (posedge clk or negedge clrn) begin
		if (!clrn) begin
			for (int i=0; i<CACHEBLOCKS; i=i+1)
				d_valid[i] <= 0;					// clear valid
		end else if (c_write)
			d_valid[t_index] <= 1;					// write valid
	end

	always @ (posedge clk) begin 
		if (c_write) begin
			d_tags[t_index] <= tag;					// write address tag
			d_data[c_index] <= c_din;				// write data
		end
	end

	wire					valid = d_valid[t_index];							// read cache valid
	wire	[TAGBITS-1:0]	tagout = d_tags[t_index];							// read cache tag
	wire	[XLEN-1:0]		c_dout = d_data[c_index];							// read cache data
	wire					cache_hit	= p_req &	valid & (tagout == tag);	// cache hit

	assign cache_miss	= p_req & (!valid | (tagout != tag)); 	// cache miss
	assign m_a			= p_a;						 			// mem <-- cpu address
	assign m_req 		= cache_miss ;				 			// read on miss
	assign p_ready		= cache_hit | cache_miss & m_ready;		// data ready
	assign c_write		= cache_miss & ~uncached & m_ready;		// write cache
	assign c_din		= m_dout;								// data from mem
	assign p_din		= cache_hit? c_dout : m_dout;			// data from cache or mem
endmodule
