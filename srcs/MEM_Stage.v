`timescale 1ns / 1ps
`include "defines.vh"

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: MEM_Stage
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


module MEM_Stage (
    input wire clk,
    input wire reset,

    // --- Inputs từ EX_MEM Register ---
    input wire [15:0] ALU_Result,     // Địa chỉ bộ nhớ (hoặc kết quả tính toán R-type)
    input wire [15:0] WriteData_Mem,  // Dữ liệu cần ghi vào bộ nhớ (Store value)
    input wire [2:0]  WriteReg_In,    // Địa chỉ thanh ghi đích ($rd hoặc $rt)

    // --- Control Signals (Nhận từ EX) ---
    input wire RegWrite_In,
    input wire MemtoReg_In,
    input wire MemRead,
    input wire MemWrite,

    // --- Outputs sang MEM_WB Register ---
    output wire [15:0] Mem_ReadData,   // Dữ liệu đọc được từ DataMemory
    output wire [15:0] ALU_Result_Out, // Pass-through kết quả ALU (để ghi vào Reg nếu không phải Load)
    output wire [2:0]  WriteReg_Out,   // Pass-through địa chỉ ghi
    output wire        RegWrite_Out,
    output wire        MemtoReg_Out,

    // --- Output cho Forwarding Unit (Hồi tiếp về EX) ---
    // (Dùng để giải quyết Data Hazard khi lệnh ở MEM cần dùng ngay cho lệnh sau ở EX)
    output wire [15:0] Forward_Result_MEM // Chính là ALU_Result
);

    // 1. Kết nối Data Memory
    // Lưu ý: Địa chỉ vào là byte-address, nhưng bộ nhớ tổ chức theo word 16-bit
    DataMemory dmem (
        .clk(clk),
        .Address(ALU_Result),       // Địa chỉ từ ALU
        .WriteData(WriteData_Mem),  // Dữ liệu từ thanh ghi $rt (đã qua forwarding ở EX)
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ReadData(Mem_ReadData)
    );

    // 2. Truyền tín hiệu sang tầng sau (Pass-through)
    assign ALU_Result_Out = ALU_Result;
    assign WriteReg_Out   = WriteReg_In;
    assign RegWrite_Out   = RegWrite_In;
    assign MemtoReg_Out   = MemtoReg_In;

    // 3. Output cho Forwarding
    // Với lệnh R-Type, kết quả tính toán đã có ngay tại ALU_Result ở tầng này.
    assign Forward_Result_MEM = ALU_Result;

endmodule

