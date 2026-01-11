`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: ID_EX_Reg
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


module ID_EX_Reg (
    input wire clk,
    input wire reset,
    input wire en,      // Enable (Active high, nối với !stall)
    input wire flush,   // Flush (Active high, xóa tín hiệu khi sai nhánh)

    // ================= INPUTS (Từ ID Stage) =================
    
    // --- 1. Control Signals cho tầng WB ---
    input wire       RegWrite_In,
    input wire       MemtoReg_In,
    input wire       IsMFSR_In,          // Cho lệnh MFSR
    input wire       SpecialRegWrite_In, // Cho lệnh MTSR
    
    // --- 2. Control Signals cho tầng MEM ---
    input wire       MemRead_In,
    input wire       MemWrite_In,
    
    // --- 3. Control Signals cho tầng EX ---
    input wire       RegDst_In,
    input wire       ALUSrc_In,
    input wire [1:0] ALUOp_In,
    input wire       IsSigned_In,
    input wire       IsShift_In,
    
    // --- 4. Data Inputs ---
    input wire [15:0] ReadData1_In,   // Giá trị thanh ghi $rs
    input wire [15:0] ReadData2_In,   // Giá trị thanh ghi $rt
    input wire [15:0] SignExtImm_In,  // Immediate 16-bit
    input wire [15:0] PC_Next_In,     // PC+2 (có thể dùng cho jal hoặc debug)
    
    // --- 5. Address Inputs (Cho Forwarding & Mux WriteReg) ---
    input wire [2:0]  rs_In,
    input wire [2:0]  rt_In,
    input wire [2:0]  rd_In,
    input wire [2:0]  Funct_In,       // Cần thiết cho ALU Control & MFSR Select

    // ================= OUTPUTS (Sang EX Stage) =================
    
    // --- 1. Control Signals (WB) ---
    output reg       RegWrite_Out,
    output reg       MemtoReg_Out,
    output reg       IsMFSR_Out,
    output reg       SpecialRegWrite_Out,

    // --- 2. Control Signals (MEM) ---
    output reg       MemRead_Out,
    output reg       MemWrite_Out,

    // --- 3. Control Signals (EX) ---
    output reg       RegDst_Out,
    output reg       ALUSrc_Out,
    output reg [1:0] ALUOp_Out,
    output reg       IsSigned_Out,
    output reg       IsShift_Out,

    // --- 4. Data Outputs ---
    output reg [15:0] ReadData1_Out,
    output reg [15:0] ReadData2_Out,
    output reg [15:0] SignExtImm_Out,
    output reg [15:0] PC_Next_Out,

    // --- 5. Address Outputs ---
    output reg [2:0]  rs_Out,
    output reg [2:0]  rt_Out,
    output reg [2:0]  rd_Out,
    output reg [2:0]  Funct_Out
);

    always @(posedge clk or posedge reset) begin
        if (reset || flush) begin
            // Khi Reset hoặc Flush (Branch taken):
            // Xóa toàn bộ tín hiệu điều khiển quan trọng về 0 (tạo thành NOP)
            RegWrite_Out        <= 0;
            MemtoReg_Out        <= 0;
            IsMFSR_Out          <= 0;
            SpecialRegWrite_Out <= 0;
            
            MemRead_Out         <= 0;
            MemWrite_Out        <= 0;
            
            RegDst_Out          <= 0;
            ALUSrc_Out          <= 0;
            ALUOp_Out           <= 0;
            IsSigned_Out        <= 0;
            IsShift_Out         <= 0;
            
            // Dữ liệu và địa chỉ có thể giữ nguyên hoặc reset về 0
            ReadData1_Out       <= 0;
            ReadData2_Out       <= 0;
            SignExtImm_Out      <= 0;
            PC_Next_Out         <= 0;
            rs_Out              <= 0;
            rt_Out              <= 0;
            rd_Out              <= 0;
            Funct_Out           <= 0;
        end
        else if (en) begin
            // Hoạt động bình thường: Chuyển dữ liệu từ Input sang Output
            
            // WB
            RegWrite_Out        <= RegWrite_In;
            MemtoReg_Out        <= MemtoReg_In;
            IsMFSR_Out          <= IsMFSR_In;
            SpecialRegWrite_Out <= SpecialRegWrite_In;
            
            // MEM
            MemRead_Out         <= MemRead_In;
            MemWrite_Out        <= MemWrite_In;
            
            // EX
            RegDst_Out          <= RegDst_In;
            ALUSrc_Out          <= ALUSrc_In;
            ALUOp_Out           <= ALUOp_In;
            IsSigned_Out        <= IsSigned_In;
            IsShift_Out         <= IsShift_In;
            
            // Data
            ReadData1_Out       <= ReadData1_In;
            ReadData2_Out       <= ReadData2_In;
            SignExtImm_Out      <= SignExtImm_In;
            PC_Next_Out         <= PC_Next_In;
            
            // Address
            rs_Out              <= rs_In;
            rt_Out              <= rt_In;
            rd_Out              <= rd_In;
            Funct_Out           <= Funct_In;
        end
        // Nếu (!en): Giữ nguyên giá trị (Stall)
    end

endmodule


