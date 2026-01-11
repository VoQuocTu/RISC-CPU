`timescale 1ns / 1ps
`include "defines.vh"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: EX_Stage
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


module EX_Stage (
    input wire clk, reset,
    input wire [15:0] ReadData1, ReadData2, SignExtImm,
    input wire [2:0]  rs_addr, rt_addr, rd_addr, Funct,
    input wire        RegDst, ALUSrc,
    input wire [1:0]  ALUOp,
    input wire        IsSigned, IsShift, IsMFSR, SpecialRegWrite, // Control Signals
    input wire        MemRead, MemWrite,
    input wire [1:0]  ForwardA, ForwardB,
    input wire [15:0] Result_MEM, Result_WB,

    output wire [15:0] ALU_Result, WriteData_Mem,
    output wire [2:0]  WriteReg_Out,
    output wire [15:0] HI_Out, LO_Out,
    output wire        Zero
);

    // 1. FORWARDING MUX
    reg [15:0] SrcA_Fwd, SrcB_Fwd;
    always @(*) begin
        case (ForwardA)
            2'b00: SrcA_Fwd = ReadData1;
            2'b01: SrcA_Fwd = Result_WB;
            2'b10: SrcA_Fwd = Result_MEM;
            default: SrcA_Fwd = ReadData1;
        endcase
        case (ForwardB)
            2'b00: SrcB_Fwd = ReadData2;
            2'b01: SrcB_Fwd = Result_WB;
            2'b10: SrcB_Fwd = Result_MEM;
            default: SrcB_Fwd = ReadData2;
        endcase
    end

    // 2. ALU INPUT LOGIC (Đã sửa để hỗ trợ MTSR)
    wire IsMemOp = MemRead | MemWrite;
    // Nếu là MTSR (SpecialRegWrite=1), ép Input A = 0 để ALU tính: 0 + rt = rt
    wire [15:0] ALU_InA = (IsMemOp) ? {1'b0, SrcA_Fwd[15:1]} : 
                          (SpecialRegWrite) ? 16'd0 : SrcA_Fwd;

    wire [15:0] ALU_InB = (ALUSrc) ? SignExtImm : SrcB_Fwd;

    // 3. ALU DECODER (Đã sửa lỗi SLT vs AND)
    reg [4:0] ALUCtrl;
    always @(*) begin
        if (IsShift) begin
            case (Funct)
                3'b000: ALUCtrl = 5'd8;  // SHR
                3'b001: ALUCtrl = 5'd9;  // SHL
                3'b010: ALUCtrl = 5'd10; // ROR
                3'b011: ALUCtrl = 5'd11; // ROL
                default: ALUCtrl = 5'd0;
            endcase
        end 
        else case (ALUOp)
            2'b00: ALUCtrl = 5'd0; // ADD (LW, SW, ADDI, MTSR)
            2'b01: ALUCtrl = 5'd1; // SUB (Branch)
            2'b10: begin // R-Type
                case (Funct)
                    3'b000: ALUCtrl = 5'd0; // ADD
                    3'b001: ALUCtrl = 5'd1; // SUB
                    3'b010: ALUCtrl = (IsSigned) ? 5'd15 : 5'd14; // MULT
                    3'b011: ALUCtrl = (IsSigned) ? 5'd17 : 5'd16; // DIV
                    // FIX LỖI Ở ĐÂY:
                    3'b100: ALUCtrl = (IsSigned) ? 5'd12 : 5'd4;  // SLT (Signed) vs AND
                    3'b101: ALUCtrl = (IsSigned) ? 5'd0  : 5'd5;  // SEQ (hoặc chưa dùng) vs OR
                    3'b110: ALUCtrl = (IsSigned) ? 5'd13 : 5'd7;  // SLTU vs NOR
                    3'b111: ALUCtrl = 5'd6; // XOR
                    default: ALUCtrl = 5'd0;
                endcase
            end
            2'b11: ALUCtrl = 5'd12; // SLTI
            default: ALUCtrl = 5'd0;
        endcase
    end

    // 4. INSTANTIATE ALU
    wire [15:0] Raw_Result;
    ALU_Shifter_16bit u_alu (
        .A(ALU_InA), .B(ALU_InB), .ALUCtrl(ALUCtrl),
        .Result(Raw_Result), .HI(HI_Out), .LO(LO_Out), .Zero(Zero)
    );

    assign ALU_Result = (IsMemOp) ? (Raw_Result << 1) : Raw_Result;
    assign WriteData_Mem = SrcB_Fwd;
    assign WriteReg_Out = (RegDst) ? rd_addr : rt_addr;

endmodule
