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
			OP_J_TYPE		=	7'b1101111,	// 111
			OP_I_TYPE_CSR	=	7'b1110011;	// 115


localparam	IMM_SRC_I		=	3'b000,
			IMM_SRC_S		=	3'b001,
			IMM_SRC_B		=	3'b010,
			IMM_SRC_J		=	3'b011,
			IMM_SRC_U		=	3'b100,
			IMM_SRC_CSR		=	3'b101;


localparam	FUNC3_ADDSUB	=	3'b000,
			FUNC3_SHL		=	3'b001,
			FUNC3_SLT		=	3'b010,
			FUNC3_SLTU		=	3'b011,
			FUNC3_XOR		=	3'b100,
			FUNC3_SHR		=	3'b101,
			FUNC3_OR		=	3'b110,
			FUNC3_AND		=	3'b111,
			FUNC3_BEQ		=	3'b000,
			FUNC3_BNE		=	3'b001,
			FUNC3_BLT		=	3'b100,
			FUNC3_BGE		=	3'b101,
			FUNC3_BLTU		=	3'b110,
			FUNC3_BGEU		=	3'b111;


localparam 	ALU_OP_ADDR		= 	2'b00,
			ALU_OP_COMP		=	2'b01,
			ALU_OP_FUNC		=	2'b10;

localparam	ALU_SRC_REGS2	=	1'b0,
			ALU_SRC_IMMEXT	=	1'b1;


localparam	ALU_CTRL_ADD	=	4'b0000,
			ALU_CTRL_SUB	=	4'b0001,
			ALU_CTRL_SHL	=	4'b0010,
			ALU_CTRL_SLT	=	4'b0100,
			ALU_CTRL_SLTU	=	4'b0110,
			ALU_CTRL_XOR	=	4'b1000,
			ALU_CTRL_SHR	=	4'b1010,
			ALU_CTRL_SHRA	=	4'b1011,
			ALU_CTRL_OR		=	4'b1100,
			ALU_CTRL_AND	=	4'b1110;

localparam	RSLT_MUX_ALU	= 3'b000,
			RSLT_MUX_RAM	= 3'b001,
			RSLT_MUX_PCPLUS	= 3'b010,
			RSLT_MUX_IMMEXT	= 3'b011,
			RSLT_MUX_PCTGT	= 3'b100,
			RSLT_MUX_MULDIV	= 3'b101,
			RSLT_MUX_CSRREG	= 3'b110;

localparam	PC_SRC_PCPLUSN	= 2'b00,
			PC_SRC_PCTARGET	= 2'b01,
			PC_SRC_ALURSLT	= 2'b10;

localparam	MULDIV_MUL		= 3'b000,
			MULDIV_MULH		= 3'b001,
			MULDIV_MULHSU	= 3'b010,
			MULDIV_MULHU	= 3'b011,
			MULDIV_DIV		= 3'b100,
			MULDIV_DIVU		= 3'b101,
			MULDIV_REM		= 3'b110,
			MULDIV_REMU		= 3'b111;


localparam 	PRIV_LEVEL_U 	= 2'b00,
			PRIV_LEVEL_S	= 2'b01,
			PRIV_LEVEL_H	= 2'b10,
			PRIV_LEVEL_M	= 2'b11;

localparam	CSR_READONLY	= 2'b11;

localparam 	CSR_OP_NOWRITE	= 2'b00,
			CSR_OP_WR_CSR	= 2'b01,
			CSR_OP_SET_CSR	= 2'b10,
			CSR_OP_CLR_CSR	= 2'b11;

localparam 	CSR_F3_SYSTEM	= 3'b000,
			CSR_F3_CSRRW	= 3'b001,
			CSR_F3_CSRRS	= 3'b010,
			CSR_F3_CSRRC	= 3'b011,
			CSR_F3_CSRRWI	= 3'b101,
			CSR_F3_CSRRSI	= 3'b110,
			CSR_F3_CSRRCI	= 3'b111;

localparam	CSR_MUX_RS1		= 1'b0,
			CSR_MUX_IMM		= 1'b1;

///////////////////////////////////////////////////////////////////////////////
// Unprivileged CSR addresses
///////////////////////////////////////////////////////////////////////////////

// Lowest: 000


// Unprivileged Floating-Point CSRs
// localparam 	CSR_U_FFLAGS	= 12'h001,	//	URW	Floating-Point Accrued Exceptions.
// 			CSR_U_FRM		= 12'h002,	//	URW	Floating-Point Dynamic Rounding Mode.
// 			CSR_U_FCSR		= 12'h003;	//	URW	Floating-Point Control and Status Register (frm +fflags).

// Unprivileged Vector CSRs
// localparam 	CSR_U_VSTART	= 12'h008,	//	URW	Vector start position.
// 			CSR_U_VXSAT		= 12'h009,	//	URW	Fixed-point accrued saturation flag.
// 			CSR_U_VXRM		= 12'h00A,	//	URW	Fixed-point rounding mode.
// 			CSR_U_VCSR		= 12'h00F,	//	URW	Vector control and status register.
// 			CSR_U_VL		= 12'hC20,	//	URO	Vector length.
// 			CSR_U_VTYPE		= 12'hC21,	//	URO	Vector data type register.
// 			CSR_U_VLENB		= 12'hC22;	//	URO	Vector register length in bytes.

// Unprivileged Zicfiss extension CSR
// localparam	CSR_U_SSP		= 12'h011;	//	URW Shadow Stack Pointer.

// Unprivileged Entropy Source Extension CSR
// localparam 	CSR_U_SEED 		= 12'h015;	//	URW Seed for cryptographic random bit generators.

// Unprivileged Zcmt Extension CSR
// localparam 	CSR_U_JVT 		= 12'h017;	// Table jump base vector and control register.

// Unprivileged Counter/Timers
// localparam	CSR_U_CYCLE			= 12'hC00,	// URO	Cycle counter for RDCYCLE instruction.
// 			CSR_U_TIME			= 12'hC01,	// URO	Timer for RDTIME instruction.
// 			CSR_U_INSTRET		= 12'hC02,	// URO	Instructions-retired counter for RDINSTRET instruction.
// 			CSR_U_HPMCOUNTER3	= 12'hC03,	// URO	Performance-monitoring counter.
// 			// ...
// 			CSR_U_HPMCOUNTER31	= 12'hC1F,	// URO	Performance-monitoring counter.
// 			CSR_U_CYCLEH		= 12'hC80,	// URO	Upper 32 bits of cycle, RV32 only.
// 			CSR_U_TIMEH			= 12'hC81,	// URO	Upper 32 bits of time, RV32 only.
// 			CSR_U_INSTRETH		= 12'hC82,	// URO	Upper 32 bits of instret, RV32 only.
// 			CSR_U_HPMCOUNTER3H	= 12'hC83,	// URO	Upper 32 bits of hpmcounter3, RV32 only.
// 			// ...
// 			CSR_U_HPMCOUNTER31H	= 12'hC9F;	// URO	Upper 32 bits of hpmcounter31, RV32 only.

///////////////////////////////////////////////////////////////////////////////
// Supervisor-level CSR addresses
///////////////////////////////////////////////////////////////////////////////

// Supervisor Trap Setup
localparam	CSR_S_SSTATUS		= 12'h100,	// Supervisor status register.
			CSR_S_SIE			= 12'h104,	// Supervisor interrupt-enable register.
			CSR_S_STVEC			= 12'h105,	// Supervisor trap handler base address.
			CSR_S_SCOUNTEREN	= 12'h106;	// Supervisor counter enable.

// Supervisor Configuration
localparam 	CSR_S_SENVCFG		= 12'h10A;	// Supervisor environment configuration register.

// Supervisor Counter Setup
localparam 	CSR_S_SCOUNTINHIBIT	= 12'h120;	// Supervisor counter-inhibit register.

// Supervisor Trap Handling
localparam 	CSR_S_SSCRATCH		= 12'h140,	// Supervisor scratch register.
			CSR_S_SEPC			= 12'h141,	// Supervisor exception program counter.
			CSR_S_SCAUSE		= 12'h142,	// Supervisor trap cause.
			CSR_S_STVAL			= 12'h143,	// Supervisor trap value.
			CSR_S_SIP			= 12'h144,	// Supervisor interrupt pending.
			CSR_S_SCOUNTOVF		= 12'hDA0;	// Supervisor count overflow.

// Supervisor Indirect					
localparam	CSR_S_SISELECT		= 12'h150,	// SRW Supervisor indirect register select.
			CSR_S_SIREG			= 12'h151,	// SRW Supervisor indirect register alias.
			CSR_S_SIREG2		= 12'h152,	// SRW Supervisor indirect register alias 2.
			CSR_S_SIREG3		= 12'h153,	// SRW Supervisor indirect register alias 3.
			CSR_S_SIREG4		= 12'h155,	// SRW Supervisor indirect register alias 4.
			CSR_S_SIREG5		= 12'h156,	// SRW Supervisor indirect register alias 5.
			CSR_S_SIREG6		= 12'h157;	// SRW Supervisor indirect register alias 6.


// Supervisor Protection and Translation					
localparam		CSR_S_SATP		= 12'h180;	// SRW Supervisor address translation and protection.

// Supervisor Timer Compare					
localparam	CSR_S_STIMECMP		= 12'h14D,	// SRW Supervisor timer compare.
			CSR_S_STIMECMPH		= 12'h15D;	// SRW Upper 32 bits of stimecmp, RV32 only.

// Debug/Trace Registers					
localparam	CSR_S_SCONTEXT		= 12'h5A8;	// SRW Supervisor-mode context register.

// Supervisor Resource Management Configuration					
localparam	CSR_S_SRMCFG		= 12'h181;	// SRW Supervisor Resource Management Configuration.

// Supervisor State Enable Registers					
localparam	CSR_S_SSTATEEN0		= 12'h10C,	// SRW Supervisor State Enable 0 Register.
			CSR_S_SSTATEEN1		= 12'h10D,	// SRW Supervisor State Enable 1 Register.
			CSR_S_SSTATEEN2		= 12'h10E,	// SRW Supervisor State Enable 2 Register.
			CSR_S_SSTATEEN3		= 12'h10F;	// SRW Supervisor State Enable 3 Register.

// Supervisor Control Transfer Records Configuration					
localparam	CSR_S_SCTRCTL		= 12'h14E,	// SRW Supervisor Control Transfer Records Control Register.
			CSR_S_SCTRSTATUS	= 12'h14F,	// SRW Supervisor Control Transfer Records Status Register.
			CSR_S_SCTRDEPTH		= 12'h15F;	// SRW Supervisor Control Transfer Records Depth Register.
					

///////////////////////////////////////////////////////////////////////////////
// Hypervisor and VS CSR addresses.					
///////////////////////////////////////////////////////////////////////////////

// Hypervisor Trap Setup					
localparam	CSR_H_HSTATUS		= 12'h600,	// HRW Hypervisor status register.
			CSR_H_HEDELEG		= 12'h602,	// HRW Hypervisor exception delegation register.
			CSR_H_HIDELEG		= 12'h603,	// HRW Hypervisor interrupt delegation register.
			CSR_H_HIE			= 12'h604,	// HRW Hypervisor interrupt-enable register.
			CSR_H_HCOUNTEREN	= 12'h606,	// HRW Hypervisor counter enable.
			CSR_H_HGEIE			= 12'h607,	// HRW Hypervisor guest external interrupt-enable register.
			CSR_H_HEDELEGH		= 12'h612;	// HRW Upper 32 bits of hedeleg, RV32 only.

// Hypervisor Trap Handling					
localparam	CSR_H_HTVAL			= 12'h643,	// HRW Hypervisor trap value.
			CSR_H_HIP			= 12'h644,	// HRW Hypervisor interrupt pending.
			CSR_H_HVIP			= 12'h645,	// HRW Hypervisor virtual interrupt pending.
			CSR_H_HTINST		= 12'h64A,	// HRW Hypervisor trap instruction (transformed).
			CSR_H_HGEIP			= 12'hE12;	// HRO Hypervisor guest external interrupt pending.

// Hypervisor Configuration					
localparam	CSR_H_HENVCFG		= 12'h60A,	// HRW Hypervisor environment configuration register.
			CSR_H_HENVCFGH		= 12'h61A;	// HRW Upper 32 bits of henvcfg, RV32 only.

// Hypervisor Protection and Translation					
localparam	CSR_H_HGATP			= 12'h680;	// HRW Hypervisor guest address translation and protection.

// Debug/Trace Registers					
localparam	CSR_H_HCONTEXT		= 12'h6A8;	// HRW Hypervisor-mode context register.

// Hypervisor Counter/Timer Virtualization Registers					
localparam	CSR_H_HTIMEDELTA	= 12'h605,	// HRW Delta for VS/VU-mode timer.
			CSR_H_HTIMEDELTAH	= 12'h615;	// HRW Upper 32 bits of htimedelta, RV32 only.

// Hypervisor State Enable Registers					
localparam	CSR_H_HSTATEEN0		= 12'h60C,	// HRW Hypervisor State Enable 0 Register.
			CSR_H_HSTATEEN1		= 12'h60D,	// HRW Hypervisor State Enable 1 Register.
			CSR_H_HSTATEEN2		= 12'h60E,	// HRW Hypervisor State Enable 2 Register.
			CSR_H_HSTATEEN3		= 12'h60F,	// HRW Hypervisor State Enable 3 Register.
			CSR_H_HSTATEEN0H	= 12'h61C,	// HRW Upper 32 bits of Hypervisor State Enable 0 Register, RV32 only.
			CSR_H_HSTATEEN1H	= 12'h61D,	// HRW Upper 32 bits of Hypervisor State Enable 1 Register, RV32 only.
			CSR_H_HSTATEEN2H	= 12'h61E,	// HRW Upper 32 bits of Hypervisor State Enable 2 Register, RV32 only.
			CSR_H_HSTATEEN3H	= 12'h61F;	// HRW Upper 32 bits of Hypervisor State Enable 3 Register, RV32 only.

// Virtual Supervisor Registers					
localparam	CSR_H_VSSTATUS		= 12'h200,	// HRW Virtual supervisor status register.
			CSR_H_VSIE			= 12'h204,	// HRW Virtual supervisor interrupt-enable register.
			CSR_H_VSTVEC		= 12'h205,	// HRW Virtual supervisor trap handler base address.
			CSR_H_VSSCRATCH		= 12'h240,	// HRW Virtual supervisor scratch register.
			CSR_H_VSEPC			= 12'h241,	// HRW Virtual supervisor exception program counter.
			CSR_H_VSCAUSE		= 12'h242,	// HRW Virtual supervisor trap cause.
			CSR_H_VSTVAL		= 12'h243,	// HRW Virtual supervisor trap value.
			CSR_H_VSIP			= 12'h244,	// HRW Virtual supervisor interrupt pending.
			CSR_H_VSATP			= 12'h280;	// HRW Virtual supervisor address translation and protection.

// Virtual Supervisor Indirect					
localparam	CSR_H_VSISELECT		= 12'h250,	// HRW Virtual supervisor indirect register select.
			CSR_H_VSIREG		= 12'h251,	// HRW Virtual supervisor indirect register alias.
			CSR_H_VSIREG2		= 12'h252,	// HRW Virtual supervisor indirect register alias 2.
			CSR_H_VSIREG3		= 12'h253,	// HRW Virtual supervisor indirect register alias 3.
			CSR_H_VSIREG4		= 12'h255,	// HRW Virtual supervisor indirect register alias 4.
			CSR_H_VSIREG5		= 12'h256,	// HRW Virtual supervisor indirect register alias 5.
			CSR_H_VSIREG6		= 12'h257;	// HRW Virtual supervisor indirect register alias 6.

// Virtual Supervisor Timer Compare					
localparam	CSR_H_VSTIMECMP		= 12'h24D,	// HRW Virtual supervisor timer compare.
			CSR_H_VSTIMECMPH	= 12'h25D;	// HRW Upper 32 bits of vstimecmp, RV32 only.

// Virtual Supervisor Control Transfer Records Configuration					
localparam	CSR_H_VSCTRCTL		= 12'h24E;	// HRW Virtual Supervisor Control Transfer Records Control Register.
					
					
					
///////////////////////////////////////////////////////////////////////////////
// Machine-level CSR addresses.	
///////////////////////////////////////////////////////////////////////////////

// Machine Information Registers					
localparam	CSR_M_MVENDORID		= 12'hF11,	// MRO Vendor ID.
			CSR_M_MARCHID		= 12'hF12,	// MRO Architecture ID.
			CSR_M_MIMPID		= 12'hF13,	// MRO Implementation ID.
			CSR_M_MHARTID		= 12'hF14,	// MRO Hardware thread ID.
			CSR_M_MCONFIGPTR	= 12'hF15;	// MRO Pointer to configuration data structure.

// Machine Trap Setup					
localparam	CSR_M_MSTATUS		= 12'h300,	// MRW Machine status register.
			CSR_M_MISA			= 12'h301,	// MRW ISA and extensions
			CSR_M_MEDELEG		= 12'h302,	// MRW Machine exception delegation register.
			CSR_M_MIDELEG		= 12'h303,	// MRW Machine interrupt delegation register.
			CSR_M_MIE			= 12'h304,	// MRW Machine interrupt-enable register.
			CSR_M_MTVEC			= 12'h305,	// MRW Machine trap-handler base address.
			CSR_M_MCOUNTEREN	= 12'h306,	// MRW Machine counter enable.
			CSR_M_MSTATUSH		= 12'h310,	// MRW Additional machine status register, RV32 only.
			CSR_M_MEDELEGH		= 12'h312;	// MRW Upper 32 bits of medeleg, RV32 only.

// Machine Trap Handling					
localparam	CSR_M_MSCRATCH		= 12'h340,	// MRW Machine scratch register.
			CSR_M_MEPC			= 12'h341,	// MRW Machine exception program counter.
			CSR_M_MCAUSE		= 12'h342,	// MRW Machine trap cause.
			CSR_M_MTVAL			= 12'h343,	// MRW Machine trap value.
			CSR_M_MIP			= 12'h344,	// MRW Machine interrupt pending.
			CSR_M_MTINST		= 12'h34A,	// MRW Machine trap instruction (transformed).
			CSR_M_MTVAL2		= 12'h34B;	// MRW Machine second trap value.

// Machine Indirect					
localparam	CSR_M_MISELECT		= 12'h350,	// MRW Machine indirect register select.
			CSR_M_MIREG			= 12'h351,	// MRW Machine indirect register alias.
			CSR_M_MIREG2		= 12'h352,	// MRW Machine indirect register alias 2.
			CSR_M_MIREG3		= 12'h353,	// MRW Machine indirect register alias 3.
			CSR_M_MIREG4		= 12'h355,	// MRW Machine indirect register alias 4.
			CSR_M_MIREG5		= 12'h356,	// MRW Machine indirect register alias 5.
			CSR_M_MIREG6		= 12'h357;	// MRW Machine indirect register alias 6.

// Machine Configuration					
localparam	CSR_M_MENVCFG		= 12'h30A,	// MRW Machine environment configuration register.
			CSR_M_MENVCFGH		= 12'h31A,	// MRW Upper 32 bits of menvcfg, RV32 only.
			CSR_M_MSECCFG		= 12'h747,	// MRW Machine security configuration register.
			CSR_M_MSECCFGH		= 12'h757;	// MRW Upper 32 bits of mseccfg, RV32 only.

// Machine Memory Protection					
localparam	CSR_M_PMPCFG0		= 12'h3A0,	// MRW Physical memory protection configuration.
			CSR_M_PMPCFG1		= 12'h3A1,	// MRW Physical memory protection configuration, RV32 only.
			CSR_M_PMPCFG2		= 12'h3A2,	// MRW Physical memory protection configuration.
			CSR_M_PMPCFG3		= 12'h3A3,	// MRW Physical memory protection configuration, RV32 only.

			CSR_M_PMPCFG14		= 12'h3AE,	// MRW Physical memory protection configuration.
			CSR_M_PMPCFG15		= 12'h3AF,	// MRW Physical memory protection configuration, RV32 only.
			CSR_M_PMPADDR0		= 12'h3B0,	// MRW Physical memory protection address register.
			CSR_M_PMPADDR1		= 12'h3B1,	// MRW Physical memory protection address register.

			CSR_M_PMPADDR63		= 12'h3EF;	// MRW Physical memory protection address register.

// Machine State Enable Registers					
localparam	CSR_M_MSTATEEN0		= 12'h30C,	// MRW Machine State Enable 0 Register.
			CSR_M_MSTATEEN1		= 12'h30D,	// MRW Machine State Enable 1 Register.
			CSR_M_MSTATEEN2		= 12'h30E,	// MRW Machine State Enable 2 Register.
			CSR_M_MSTATEEN3		= 12'h30F,	// MRW Machine State Enable 3 Register.
			CSR_M_MSTATEEN0H	= 12'h31C,	// MRW Upper 32 bits of Machine State Enable 0 Register, RV32 only.
			CSR_M_MSTATEEN1H	= 12'h31D,	// MRW Upper 32 bits of Machine State Enable 1 Register, RV32 only.
			CSR_M_MSTATEEN2H	= 12'h31E,	// MRW Upper 32 bits of Machine State Enable 2 Register, RV32 only.
			CSR_M_MSTATEEN3H	= 12'h31F;	// MRW Upper 32 bits of Machine State Enable 3 Register, RV32 only.

// Machine Non-Maskable Interrupt Handling					
localparam	CSR_M_MNSCRATCH		= 12'h740,	// MRW Resumable NMI scratch register.
			CSR_M_MNEPC			= 12'h741,	// MRW Resumable NMI program counter.
			CSR_M_MNCAUSE		= 12'h742,	// MRW Resumable NMI cause.
			CSR_M_MNSTATUS		= 12'h744;	// MRW Resumable NMI status.

// Machine Counter/Timers					
localparam	CSR_M_MCYCLE		= 12'hB00,	// MRW Machine cycle counter.
			CSR_M_MINSTRET		= 12'hB02,	// MRW Machine instructions-retired counter.
			CSR_M_MHPMCOUNTER3	= 12'hB03,	// MRW Machine performance-monitoring counter.
			CSR_M_MHPMCOUNTER4	= 12'hB04,	// MRW Machine performance-monitoring counter.

			CSR_M_MHPMCOUNTER31	= 12'hB1F,	// MRW Machine performance-monitoring counter.
			CSR_M_MCYCLEH		= 12'hB80,	// MRW Upper 32 bits of mcycle, RV32 only.
			CSR_M_MINSTRETH		= 12'hB82,	// MRW Upper 32 bits of minstret, RV32 only.
			CSR_M_MHPMCOUNTER3H	= 12'hB83,	// MRW Upper 32 bits of mhpmcounter3, RV32 only.
			CSR_M_MHPMCOUNTER4H	= 12'hB84;
// MRW Upper 32 bits of mhpmcounter4, RV32 only.

localparam	CSRM_MHPMCOUNTER31H= 12'hB9F;	// MRW Upper 32 bits of mhpmcounter31, RV32 only.

// Machine Counter Setup					
localparam	CSR_M_MCOUNTINHIBIT	= 12'h320,	// MRW Machine counter-inhibit register.
			CSR_M_MCYCLECFG		= 12'h321,	// MRW Machine cycle counter configuration register.
			CSR_M_MINSTRETCFG	= 12'h322,	// MRW Machine instret counter configuration register.
			CSR_M_MHPMEVENT3	= 12'h323,	// MRW Machine performance-monitoring event selector.
			CSR_M_MHPMEVENT4	= 12'h324,	// MRW Machine performance-monitoring event selector.

			CSR_M_MHPMEVENT31	= 12'h33F,	// MRW Machine performance-monitoring event selector.
			CSR_M_MCYCLECFGH	= 12'h721,	// MRW Upper 32 bits of mcyclecfg, RV32 only.
			CSR_M_MINSTRETCFGH	= 12'h722,	// MRW Upper 32 bits of minstretcfg, RV32 only.
			CSR_M_MHPMEVENT3H	= 12'h723,	// MRW Upper 32 bits of mhpmevent3, RV32 only.
			CSR_M_MHPMEVENT4H	= 12'h724,	// MRW Upper 32 bits of mhpmevent4, RV32 only.

			CSR_S_MHPMEVENT31H	= 12'h73F;	// MRW Upper 32 bits of mhpmevent31, RV32 only.

// Machine Control Transfer Records Configuration					
localparam	CSR_M_MCTRCTL		= 12'h34E;	// MRW Machine Control Transfer Records Control Register.

// Debug/Trace Registers (shared with Debug Mode)					
localparam	CSR_M_TSELECT		= 12'h7A0,	// MRW Debug/Trace trigger register select.
			CSR_M_TDATA1		= 12'h7A1,	// MRW First Debug/Trace trigger data register.
			CSR_M_TDATA2		= 12'h7A2,	// MRW Second Debug/Trace trigger data register.
			CSR_M_TDATA3		= 12'h7A3,	// MRW Third Debug/Trace trigger data register.
			CSR_M_MCONTEXT		= 12'h7A8;	// MRW Machine-mode context register.

// Debug Mode Registers					
localparam	CSR_M_DCSR			= 12'h7B0,	// DRW Debug control and status register.
			CSR_M_DPC			= 12'h7B1,	// DRW Debug program counter.
			CSR_M_DSCRATCH0		= 12'h7B2,	// DRW Debug scratch register 0.
			CSR_M_DSCRATCH1		= 12'h7B3;	// DRW Debug scratch register 1.

localparam 	EXC_ILLEGAL_INSTR	= 'h2;


endpackage

