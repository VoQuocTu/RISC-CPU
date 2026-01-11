`timescale 1ns / 1ps
`include "defines.vh"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: ID_Stage
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module ID_Stage (
    input wire clk, reset,
    // Inputs
    input wire [15:0] Instruction, PC_Plus_2,
    input wire [2:0]  WB_WriteReg,
    input wire [15:0] WB_WriteData,
    input wire        WB_RegWrite, Hazard_Stall, Hazard_Flush,
    
    // Outputs
    output wire [15:0] ReadData1, ReadData2, SignExtImm,
    output wire [2:0]  rs, rt, rd,
    output wire [15:0] PC_Next_Out, JumpTargetAddr,
    output wire [15:0] BranchAddr, // MỚI
    output wire        PCSrc,      // MỚI
    
    // Control Signals Output
    output wire RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite,
    output wire Branch, Jump, JumpRegister,
    output wire [1:0] ALUOp,
    output wire IsSigned, IsShift, IsMFSR, SpecialRegWrite
);

    // Decode Inputs
    wire [3:0] Opcode = Instruction[15:12];
    wire [2:0] rs_addr = Instruction[11:9];
    wire [2:0] rt_addr = Instruction[8:6];
    wire [2:0] Funct   = Instruction[2:0];
    wire [5:0] Imm6    = Instruction[5:0];
    wire [11:0] J_Addr = Instruction[11:0];

    // Assign Address Outputs
    assign rs = rs_addr; assign rt = rt_addr; assign rd = Instruction[5:3];
    assign PC_Next_Out = PC_Plus_2;

    // 1. CONTROL UNIT
    ControlUnit c_unit (
        .Opcode(Opcode), .Funct(Funct),
        .RegDst(RegDst), .ALUSrc(ALUSrc), .MemtoReg(MemtoReg),
        .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
        .Branch(Branch), .Jump(Jump), .JumpRegister(JumpRegister),
        .ALUOp(ALUOp), .IsSigned(IsSigned), .IsShift(IsShift),
        .IsMFSR(IsMFSR), .SpecialRegWrite(SpecialRegWrite)
    );

    // 2. REGISTER FILE
    RegisterFile reg_file (
        .clk(clk), .reset(reset),
        .ReadReg1(rs_addr), .ReadReg2(rt_addr),
        .WriteReg(WB_WriteReg), .WriteData(WB_WriteData), .RegWrite(WB_RegWrite),
        .ReadData1(ReadData1), .ReadData2(ReadData2)
    );

    // 3. SIGN EXTEND
    assign SignExtImm = {{10{Imm6[5]}}, Imm6};

    // 4. BRANCH & JUMP CALCULATION (MỚI)
    assign JumpTargetAddr = {PC_Plus_2[15:13], J_Addr, 1'b0};
    
    // Branch Addr = PC + offset*2. (Offset đã dịch trái 1 bit là offset*2)
    assign BranchAddr = PC_Plus_2 + (SignExtImm << 1);

    // 5. BRANCH COMPARATOR (MỚI)
    wire BrEq, BrGtZero;
    // Lưu ý: Đơn giản hóa, dùng trực tiếp ReadData không qua Forwarding tại ID
    BranchComp br_comp (
        .A(ReadData1), .B(ReadData2),
        .BrEq(BrEq), .BrGt(), .BrGtZero(BrGtZero)
    );

    // Logic PCSrc
    reg PCSrc_reg;
    always @(*) begin
        if (Branch) begin
            case (Opcode)
                `OP_BNEQ: PCSrc_reg = !BrEq;
                `OP_BGTZ: PCSrc_reg = BrGtZero;
                default:  PCSrc_reg = 0;
            endcase
        end else PCSrc_reg = 0;
    end
    assign PCSrc = PCSrc_reg;

endmodule

