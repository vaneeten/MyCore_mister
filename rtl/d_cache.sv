
module d_cache #(
    parameter XLEN          = 32,
    parameter ADDRBITS      = 27,
    parameter CACHE_BYTES   = 256,
    parameter BLOCK_WORDS   = 1,
    parameter BLOCK_BYTES   = 4 * BLOCK_WORDS,
    parameter CACHEBLOCKS   = CACHE_BYTES / BLOCK_BYTES,
    parameter BLOCKBITS     = $clog2(CACHEBLOCKS),
    parameter B_BITS        = 2,
    parameter W_BITS        = $clog2(BLOCK_WORDS),
    parameter TAGBITS       = ADDRBITS - (BLOCKBITS + B_BITS + W_BITS)
)(
    input  logic                  [ADDRBITS-1:0] p_a,
    input  logic                  [XLEN-1:0]    p_dout,
    output logic                  [XLEN-1:0]    p_din,
    input  logic                                 p_req,
    output logic                                 p_req_ack,
    input  logic                                 p_rw,
    input  logic                                 uncached,
    output logic                                 p_ready,

    input  logic                                 clk,
    input  logic                                 clrn,

    output logic                  [ADDRBITS-1:0] m_a,
    input  logic                  [XLEN-1:0]    m_dout,
    output logic                  [XLEN-1:0]    m_din,
    output logic                                 m_req,
    input  logic                                 m_req_ack,
    output logic                                 m_rw,
    input  logic                                 m_ready
);

    // ------------------------------------------------
    // State machine
    // ------------------------------------------------

    typedef enum logic [1:0] {
        IDLE,
        MEM_REQUEST,
        MEM_BUSY
    } state_t;

    state_t state;

    // ------------------------------------------------
    // Latched transaction information
    // ------------------------------------------------

    logic [ADDRBITS-1:0] miss_addr;
    logic               miss_rw;
    logic [XLEN-1:0]    miss_dout;
    logic               miss_uncached;

    // ------------------------------------------------
    // Selected transaction signals
    // ------------------------------------------------

    logic [ADDRBITS-1:0] p_a_sel;
    logic               p_rw_sel;
    logic [XLEN-1:0]    p_dout_sel;
    logic               uncached_sel;

    assign p_a_sel =
        (state == IDLE) ? p_a : miss_addr;

    assign p_rw_sel =
        (state == IDLE) ? p_rw : miss_rw;

    assign p_dout_sel =
        (state == IDLE) ? p_dout : miss_dout;

    assign uncached_sel =
        (state == IDLE) ? uncached : miss_uncached;

    // ------------------------------------------------
    // Cache arrays
    // ------------------------------------------------

    logic                  d_valid [0:CACHEBLOCKS-1];
    logic [TAGBITS-1:0]    d_tags  [0:CACHEBLOCKS-1];
    logic [XLEN-1:0]       d_data  [0:CACHEBLOCKS*BLOCK_WORDS-1];

    // ------------------------------------------------
    // Address decomposition
    // ------------------------------------------------

    logic [BLOCKBITS-1:0]         t_index;
    logic [BLOCKBITS+W_BITS-1:0]  c_index;
    logic [TAGBITS-1:0]           tag;

    assign t_index =
        p_a_sel[B_BITS+BLOCKBITS-1:B_BITS];

    assign c_index =
        p_a_sel[B_BITS+W_BITS+BLOCKBITS-1:B_BITS];

    assign tag =
        p_a_sel[ADDRBITS-1:ADDRBITS-TAGBITS];

    // ------------------------------------------------
    // Cache lookup
    // ------------------------------------------------

    logic               valid;
    logic [TAGBITS-1:0] tagout;
    logic [XLEN-1:0]    c_dout;

    logic cache_hit;
    logic read_hit;
    logic memory_access;

    assign valid  = d_valid[t_index];
    assign tagout = d_tags[t_index];
    assign c_dout = d_data[c_index];

    // A cache hit is only meaningful for cached reads.

    assign cache_hit =
        valid && (tagout == tag) && !uncached_sel;

    assign read_hit =
        (state == IDLE) &&
        p_req &&
        !p_rw &&
        cache_hit;

    // All writes, uncached accesses and read misses
    // require memory access.

    assign memory_access =
        (state == IDLE) &&
        p_req &&
        (p_rw || uncached || !cache_hit);

    // ------------------------------------------------
    // Memory transaction events
    // ------------------------------------------------

    logic write_accept;
    logic read_complete;

    // A write is complete from the CPU's perspective
    // when the memory controller accepts the request.

    assign write_accept =
        (state == MEM_REQUEST) &&
        m_req_ack &&
        miss_rw;

    // A read completes when memory data is available.

    assign read_complete =
        (state == MEM_BUSY) &&
        m_ready;

    // ------------------------------------------------
    // Latch transaction information
    // ------------------------------------------------

    always_ff @(posedge clk or negedge clrn) begin
        if (!clrn) begin
            miss_addr     <= '0;
            miss_rw       <= 1'b0;
            miss_dout     <= '0;
            miss_uncached <= 1'b0;
        end
        else if (memory_access) begin
            miss_addr     <= p_a;
            miss_rw       <= p_rw;
            miss_dout     <= p_dout;
            miss_uncached <= uncached;
        end
    end

    // ------------------------------------------------
    // Memory transaction FSM
    // ------------------------------------------------

    always_ff @(posedge clk or negedge clrn) begin
        if (!clrn) begin
            state <= IDLE;
        end
        else begin
            case (state)

                IDLE: begin
                    if (memory_access)
                        state <= MEM_REQUEST;
                end

                MEM_REQUEST: begin
                    if (m_req_ack) begin
                        if (miss_rw)
                            state <= IDLE;       // Write accepted
                        else
                            state <= MEM_BUSY;   // Wait for read data
                    end
                end

                MEM_BUSY: begin
                    if (m_ready)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

    // ------------------------------------------------
    // Memory interface
    // ------------------------------------------------

    assign m_req = (state == MEM_REQUEST);

    assign m_a = p_a_sel;

    assign m_rw = p_rw_sel;

    assign m_din = p_dout_sel;

    // ------------------------------------------------
    // CPU interface
    // ------------------------------------------------

    // Request acknowledgement:
    // - Immediate for read hits.
    // - When memory accepts all other requests.

    assign p_req_ack =
        read_hit ||
        ((state == MEM_REQUEST) && m_req_ack);

    // Request completion:
    // - Immediate for read hits.
    // - When memory accepts writes.
    // - When read data becomes available for reads.

    assign p_ready =
        read_hit ||
        write_accept ||
        read_complete;

    // Cache data for read hits, memory data otherwise.

    assign p_din =
        read_hit ? c_dout : m_dout;

    // ------------------------------------------------
    // Cache update
    // ------------------------------------------------

    always_ff @(posedge clk or negedge clrn) begin
        if (!clrn) begin
            for (int i = 0; i < CACHEBLOCKS; i++)
                d_valid[i] <= 1'b0;
        end
        else begin

            // Write-through:
            // Update cache as soon as memory accepts
            // the write request.

            if (write_accept && !miss_uncached) begin

                d_valid[t_index] <= 1'b1;
                d_tags[t_index]  <= tag;
                d_data[c_index]  <= miss_dout;

            end

            // Read allocation:
            // Fill cache when memory read completes.

            else if (read_complete && !miss_uncached) begin

                d_valid[t_index] <= 1'b1;
                d_tags[t_index]  <= tag;
                d_data[c_index]  <= m_dout;

            end

        end
    end

endmodule
