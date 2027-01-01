/*
 * Register file containing 32 dual-ported-read 32-bit registers
 * Based on:
 * https://docs.riscv.org/reference/isa/v20240411/unpriv/rv32.html
 */

module registerfile
import riscv_params::*;
(
    input logic         clk,
    input logic         reset,
	input logic			cpu_stalled,

    input logic[4:0]    regnr_a,
    input logic[4:0]    regnr_b,
    input logic[4:0]    regnr_c,
    input logic         we_c,


    output logic[XLEN-1:0]  rega,
    output logic[XLEN-1:0]  regb,
    input logic [XLEN-1:0]  regc
);

reg[XLEN-1:0] regfile[0:31];

assign	rega = (regnr_a == 0)? 0 : regfile[regnr_a];
assign	regb = (regnr_b == 0)? 0 : regfile[regnr_b];


always_ff @(posedge clk)
begin
    if (reset)
    begin
        for (int i=0; i < XLEN; i++)
            regfile[i] <= 0;
    end
    else
    if (we_c & ~cpu_stalled)
        regfile[regnr_c] <= regc;
 
end

endmodule
