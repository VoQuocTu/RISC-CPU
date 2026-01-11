`ifndef DEFINES_VH
`define DEFINES_VH

// =============================================================================
// 1. OPCODE DEFINITIONS (4-bit)
// Dựa trên Bảng 4.1 Tập lệnh 
// =============================================================================

// --- Nhóm R-Type ---
`define OP_ALU0   4'b0000 // R-type Unsigned (addu, subu, and, or...)
`define OP_ALU1   4'b0001 // R-type Signed (add, sub, slt, jr...)
`define OP_ALU2   4'b0010 // Shift/Rotate (shr, shl, ror, rol)
`define OP_MFSR   4'b1010 // Move From Special Register (mfz, mfpc...)
`define OP_MTSR   4'b1011 // Move To Special Register (mtra, mthi...)

// --- Nhóm I-Type ---
`define OP_ADDI   4'b0011 // Add Immediate (Signed)
`define OP_SLTI   4'b0100 // Set Less Than Immediate
`define OP_BNEQ   4'b0101 // Branch if Not Equal
`define OP_BGTZ   4'b0110 // Branch if Greater Than Zero
`define OP_LH     4'b1000 // Load Half-word
`define OP_SH     4'b1001 // Store Half-word

// --- Nhóm J-Type ---
`define OP_JUMP   4'b0111 // Jump Unconditional
`define OP_HALT   4'b1111 // Halt Simulation

// =============================================================================
// 2. FUNCT DEFINITIONS (3-bit)
// Dùng cho các lệnh R-Type để phân biệt phép toán cụ thể
// =============================================================================

// --- Funct cho ALU0 (Unsigned) ---
`define FUNC_ADDU 3'b000 
`define FUNC_SUBU 3'b001 
`define FUNC_MULTU 3'b010 
`define FUNC_DIVU 3'b011 
`define FUNC_AND  3'b100 
`define FUNC_OR   3'b101 
`define FUNC_NOR  3'b110 
`define FUNC_XOR  3'b111 

// --- Funct cho ALU1 (Signed) ---
`define FUNC_ADD  3'b000 
`define FUNC_SUB  3'b001 
`define FUNC_MULT 3'b010 
`define FUNC_DIV  3'b011 
`define FUNC_SLT  3'b100 // Set Less Than
`define FUNC_SEQ  3'b101 // Set Equal
`define FUNC_SLTU 3'b110 // Set Less Than Unsigned
`define FUNC_JR   3'b111 // Jump Register (Lệnh nhảy đặc biệt)

// --- Funct cho ALU2 (Shift/Rotate) ---
`define FUNC_SHR  3'b000 // Shift Right Logical
`define FUNC_SHL  3'b001 // Shift Left Logical
`define FUNC_ROR  3'b010 // Rotate Right
`define FUNC_ROL  3'b011 // Rotate Left

// --- Funct cho MFSR (Move From Special Register) ---
`define FUNC_MFZ  3'b000 // From $ZERO
`define FUNC_MFPC 3'b001 // From $PC
`define FUNC_MFRA 3'b010 // From $RA
`define FUNC_MFAT 3'b011 // From $AT
`define FUNC_MFHI 3'b100 // From $HI
`define FUNC_MFLO 3'b101 // From $LO

// --- Funct cho MTSR (Move To Special Register) ---
// 000, 001: Undefined
`define FUNC_MTRA 3'b010 // To $RA
`define FUNC_MTAT 3'b011 // To $AT
`define FUNC_MTHI 3'b100 // To $HI
`define FUNC_MTLO 3'b101 // To $LO

`endif // DEFINES_VH