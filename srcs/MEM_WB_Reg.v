`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: MEM_WB_Reg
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


module MEM_WB_Reg (
    input wire clk,
    input wire reset,
    input wire en,      // Enable (Active high, nối với !stall)

    // ================= INPUTS (Từ MEM Stage) =================

    // --- 1. Control Signals cho tầng WB ---
    input wire       RegWrite_In,
    input wire       MemtoReg_In,
    input wire       IsMFSR_In,          // Cho lệnh MFSR
    input wire [2:0] MFSR_Select_In,     // Funct code (để chọn nguồn MFSR)

    // --- 2. Data Inputs ---
    input wire [15:0] ALU_Result_In,     // Kết quả tính toán (cho R-Type)
    input wire [15:0] Mem_ReadData_In,   // Dữ liệu đọc từ bộ nhớ (cho Load)
    input wire [15:0] PC_Current_In,     // PC (cho lệnh mfpc)
    
    // --- 3. Address Inputs ---
    input wire [2:0]  WriteReg_In,       // Địa chỉ thanh ghi đích ($rd hoặc $rt)

    // ================= OUTPUTS (Sang WB Stage) =================

    // --- 1. Control Signals (WB) ---
    output reg       RegWrite_Out,
    output reg       MemtoReg_Out,
    output reg       IsMFSR_Out,
    output reg [2:0] MFSR_Select_Out,

    // --- 2. Data Outputs ---
    output reg [15:0] ALU_Result_Out,
    output reg [15:0] Mem_ReadData_Out,
    output reg [15:0] PC_Current_Out,

    // --- 3. Address Outputs ---
    output reg [2:0]  WriteReg_Out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset tín hiệu điều khiển quan trọng
            RegWrite_Out     <= 0;
            MemtoReg_Out     <= 0;
            IsMFSR_Out       <= 0;
            MFSR_Select_Out  <= 0;
            
            // Reset dữ liệu
            ALU_Result_Out   <= 0;
            Mem_ReadData_Out <= 0;
            PC_Current_Out   <= 0;
            WriteReg_Out     <= 0;
        end
        else if (en) begin
            // Cập nhật dữ liệu từ MEM
            RegWrite_Out     <= RegWrite_In;
            MemtoReg_Out     <= MemtoReg_In;
            IsMFSR_Out       <= IsMFSR_In;
            MFSR_Select_Out  <= MFSR_Select_In;
            
            ALU_Result_Out   <= ALU_Result_In;
            Mem_ReadData_Out <= Mem_ReadData_In;
            PC_Current_Out   <= PC_Current_In;
            WriteReg_Out     <= WriteReg_In;
        end
        // Nếu (!en): Giữ nguyên giá trị (Stall)
    end

endmodule

