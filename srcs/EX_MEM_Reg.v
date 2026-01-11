`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: EX_MEM_Reg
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


module EX_MEM_Reg (
    input wire clk,
    input wire reset,
    input wire en,      // Enable (Active high, nối với !stall)
    // EX/MEM thường ít khi cần flush trừ khi xử lý Exception, 
    // nhưng ta cứ giữ reset để đồng bộ.

    // ================= INPUTS (Từ EX Stage) =================

    // --- 1. Control Signals cho tầng WB (Pass-through) ---
    input wire       RegWrite_In,
    input wire       MemtoReg_In,
    input wire       IsMFSR_In,          // Cho lệnh MFSR
    input wire       SpecialRegWrite_In, // Cho lệnh MTSR (nếu ghi ở WB)

    // --- 2. Control Signals cho tầng MEM (Sử dụng tại tầng này) ---
    input wire       MemRead_In,
    input wire       MemWrite_In,

    // --- 3. Data Inputs ---
    input wire [15:0] ALU_Result_In,     // Kết quả ALU hoặc Địa chỉ bộ nhớ
    input wire [15:0] WriteData_Mem_In,  // Dữ liệu để Store vào bộ nhớ
    input wire [15:0] PC_Current_In,     // PC truyền từ ID/EX (cho mfpc)
    
    // --- 4. Address/Select Inputs ---
    input wire [2:0]  WriteReg_In,       // Địa chỉ thanh ghi đích ($rd hoặc $rt)
    input wire [2:0]  MFSR_Select_In,    // Chính là Funct code (để chọn nguồn cho MFSR)

    // ================= OUTPUTS (Sang MEM Stage) =================

    // --- 1. Control Signals (WB) ---
    output reg       RegWrite_Out,
    output reg       MemtoReg_Out,
    output reg       IsMFSR_Out,
    output reg       SpecialRegWrite_Out,

    // --- 2. Control Signals (MEM) ---
    output reg       MemRead_Out,
    output reg       MemWrite_Out,

    // --- 3. Data Outputs ---
    output reg [15:0] ALU_Result_Out,
    output reg [15:0] WriteData_Mem_Out,
    output reg [15:0] PC_Current_Out,

    // --- 4. Address/Select Outputs ---
    output reg [2:0]  WriteReg_Out,
    output reg [2:0]  MFSR_Select_Out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset toàn bộ tín hiệu điều khiển quan trọng về 0
            RegWrite_Out        <= 0;
            MemtoReg_Out        <= 0;
            IsMFSR_Out          <= 0;
            SpecialRegWrite_Out <= 0;
            
            MemRead_Out         <= 0;
            MemWrite_Out        <= 0;
            
            // Data reset về 0
            ALU_Result_Out      <= 0;
            WriteData_Mem_Out   <= 0;
            PC_Current_Out      <= 0;
            WriteReg_Out        <= 0;
            MFSR_Select_Out     <= 0;
        end
        else if (en) begin
            // Cập nhật dữ liệu từ EX
            RegWrite_Out        <= RegWrite_In;
            MemtoReg_Out        <= MemtoReg_In;
            IsMFSR_Out          <= IsMFSR_In;
            SpecialRegWrite_Out <= SpecialRegWrite_In;
            
            MemRead_Out         <= MemRead_In;
            MemWrite_Out        <= MemWrite_In;
            
            ALU_Result_Out      <= ALU_Result_In;
            WriteData_Mem_Out   <= WriteData_Mem_In;
            PC_Current_Out      <= PC_Current_In;
            
            WriteReg_Out        <= WriteReg_In;
            MFSR_Select_Out     <= MFSR_Select_In;
        end
        // Nếu (!en): Giữ nguyên (Stall)
    end

endmodule


