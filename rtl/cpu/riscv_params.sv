package riscv_params;

localparam	int	XLEN		= 32;
localparam 	int	XLEN_BYTES	= 'h4;

localparam	OP_I_TYPE_LOAD	=	7'b0000011,	// 3
			OP_I_TYPE_ALU	=	7'b0010011,	// 19
			OP_U_TYPE_AUIPC	=	7'b0010111,	// 23
			OP_S_TYPE		=	7'b0100011,	// 35
			OP_R_TYPE 		=	7'b0110011,	// 51
			OP_U_TYPE_LUI	=	7'b0110111,	// 55
			OP_B_TYPE		=	7'b1100011,	// 99
			OP_I_TYPE_JALR	=	7'b1100111,	// 103
			OP_J_TYPE		=	7'b1101111;	// 111


localparam	IMM_SRC_I		=	3'b000,
			IMM_SRC_S		=	3'b001,
			IMM_SRC_B		=	3'b010,
			IMM_SRC_J		=	3'b011,
			IMM_SRC_U		=	3'b100;


parameter	FUNC3_ADDSUB	=	3'b000,
			FUNC3_SHL		=	3'b001,
			FUNC3_SLT		=	3'b010,
			FUNC3_SLTU		=	3'b011,
			FUNC3_XOR		=	3'b100,
			FUNC3_SHR		=	3'b101,
			FUNC3_OR		=	3'b110,
			FUNC3_AND		=	3'b111;


parameter 	ALU_OP_ADDR		= 	2'b00,
			ALU_OP_COMP		=	2'b01,
			ALU_OP_FUNC		=	2'b10;

parameter	ALU_SRC_REGS2	=	1'b0,
			ALU_SRC_IMMEXT	=	1'b1;


parameter	ALU_CTRL_ADD	=	4'b0000,
			ALU_CTRL_SUB	=	4'b0001,
			ALU_CTRL_SHL	=	4'b0010,
			ALU_CTRL_SLT	=	4'b0100,
			ALU_CTRL_SLTU	=	4'b0110,
			ALU_CTRL_XOR	=	4'b1000,
			ALU_CTRL_SHR	=	4'b1010,
			ALU_CTRL_SHRA	=	4'b1011,
			ALU_CTRL_OR		=	4'b1100,
			ALU_CTRL_AND	=	4'b1110;

parameter	RSLT_MUX_ALU	= 3'b000,
			RSLT_MUX_RAM	= 3'b001,
			RSLT_MUX_PCPLUS	= 3'b010,
			RSLT_MUX_IMMEXT	= 3'b011,
			RSLT_MUX_PCTGT	= 3'b100,
			RSLT_MUX_MULDIV	= 3'b101;

parameter	PC_SRC_PCPLUSN	= 2'b00,
			PC_SRC_PCTARGET	= 2'b01,
			PC_SRC_ALURSLT	= 2'b10;

parameter	MULDIV_MUL		= 3'b000,
			MULDIV_MULH		= 3'b001,
			MULDIV_MULHSU	= 3'b010,
			MULDIV_MULHU	= 3'b011,
			MULDIV_DIV		= 3'b100,
			MULDIV_DIVU		= 3'b101,
			MULDIV_REM		= 3'b110,
			MULDIV_REMU		= 3'b111;


endpackage

