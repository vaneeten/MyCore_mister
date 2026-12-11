
module mux2 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1,
	input	logic			s,
	output	logic	[N-1:0]	y
);

assign y = s ? d1 : d0;

endmodule

module mux3 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2,
	input	logic	[1:0]	s,
	output	logic	[N-1:0]	y
);

assign y = s[1] ? (s[0] ? 'd0 : d2 )
				: (s[0] ? d1 : d0 );

endmodule


module mux4 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2, d3,
	input	logic	[1:0]	s,
	output	logic	[N-1:0]	y
);

assign y = s[1] ? (s[0] ? d3 : d2 )
				: (s[0] ? d1 : d0 );

endmodule

module mux5 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2, d3, d4,
	input	logic	[2:0]	s,
	output	logic	[N-1:0]	y
);

always_comb begin
	case(s)
		3'b000: y = d0;
		3'b001: y = d1;
		3'b010: y = d2;
		3'b011: y = d3;
		3'b100: y = d4;
		default: y = 'd0;
	endcase
end

endmodule

module mux6 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2, d3, d4, d5,
	input	logic	[2:0]	s,
	output	logic	[N-1:0]	y
);

always_comb begin
	case(s)
		3'b000: y = d0;
		3'b001: y = d1;
		3'b010: y = d2;
		3'b011: y = d3;
		3'b100: y = d4;
		3'b101:	y = d5;
		default: y = 'd0;
	endcase
end

endmodule

module mux7 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2, d3, d4, d5, d6,
	input	logic	[2:0]	s,
	output	logic	[N-1:0]	y
);

always_comb begin
	case(s)
		3'b000: y = d0;
		3'b001: y = d1;
		3'b010: y = d2;
		3'b011: y = d3;
		3'b100: y = d4;
		3'b101: y = d5;
		3'b110: y = d6;
		default: y = 'd0;
	endcase
end

endmodule

module mux8 #(parameter N = 32)
(
	input	logic	[N-1:0]	d0, d1, d2, d3, d4, d5, d6, d7,
	input	logic	[2:0]	s,
	output	logic	[N-1:0]	y
);

always_comb begin
	case(s)
		3'b000: y = d0;
		3'b001: y = d1;
		3'b010: y = d2;
		3'b011: y = d3;
		3'b100: y = d4;
		3'b101: y = d5;
		3'b110: y = d6;
		3'b111: y = d7;
		default: y = 'd0;
	endcase
end

endmodule
