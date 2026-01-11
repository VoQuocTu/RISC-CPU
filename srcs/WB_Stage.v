`timescale 1ns / 1ps
`include "defines.vh"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: WB_Stage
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


module WB_Stage (
    input wire clk,
    input wire reset,

    // --- Inputs từ MEM_WB Register ---
    input wire [15:0] ALU_Result,     // Kết quả tính toán từ EX (hoặc địa chỉ)
    input wire [15:0] Mem_ReadData,   // Dữ liệu đọc từ bộ nhớ (cho Load)
    input wire [2:0]  WriteReg_In,    // Địa chỉ thanh ghi đích ($rd hoặc $rt)
    input wire [15:0] PC_Current,     // PC của lệnh hiện tại (để hỗ trợ mfpc)
    
    // --- Control Signals (Được truyền từ ID -> EX -> MEM -> WB) ---
    input wire       RegWrite_In,
    input wire       MemtoReg,        // 0: ALU, 1: Mem
    input wire       IsMFSR,          // 1: Là lệnh Move From Special Register
    input wire [2:0] MFSR_Select,     // Funct code của lệnh MFSR (để chọn nguồn)

    // --- Inputs từ khối Special Registers (Đọc giá trị để ghi vào GPR) ---
    // Các giá trị này được nối từ module SpecialRegs.v ở Top_CPU
    input wire [15:0] HI_Data,
    input wire [15:0] LO_Data,
    input wire [15:0] RA_Data,
    input wire [15:0] AT_Data,
    
    // --- Outputs đi về Register File (Tại ID Stage) ---
    output wire [15:0] WB_Final_Data, // Dữ liệu chốt để ghi vào Register File
    output wire [2:0]  WB_WriteReg,   // Địa chỉ ghi
    output wire        WB_RegWrite,   // Tín hiệu cho phép ghi

    // --- Output hồi tiếp (Forwarding) ---
    output wire [15:0] Forward_Result_WB
);

    reg [15:0] Mux_Special_Out;
    wire [15:0] Mux_AluMem_Out;
    
    // 1. WB_MUX: Chọn giữa ALU Result và Memory Data
    // (Kiến trúc MIPS chuẩn)
    assign Mux_AluMem_Out = (MemtoReg) ? Mem_ReadData : ALU_Result;

    // 2. MFSR_MUX: Chọn nguồn từ thanh ghi đặc biệt
    // Dựa trên bảng Funct của lệnh MFSR [cite: 333]
    // 000: ZERO, 001: PC, 010: RA, 011: AT, 100: HI, 101: LO
    always @(*) begin
        case (MFSR_Select)
            3'b000: Mux_Special_Out = 16'h0000;   // $ZERO
            3'b001: Mux_Special_Out = PC_Current; // $PC
            3'b010: Mux_Special_Out = RA_Data;    // $RA
            3'b011: Mux_Special_Out = AT_Data;    // $AT
            3'b100: Mux_Special_Out = HI_Data;    // $HI
            3'b101: Mux_Special_Out = LO_Data;    // $LO
            default: Mux_Special_Out = 16'h0000;
        endcase
    end

    // 3. Final_WB_MUX: Chọn kết quả cuối cùng
    // Nếu là lệnh MFSR thì lấy từ Mux_Special, ngược lại lấy từ ALU/Mem
    assign WB_Final_Data = (IsMFSR) ? Mux_Special_Out : Mux_AluMem_Out;

    // 4. Các tín hiệu Pass-through về ID Stage
    assign WB_WriteReg = WriteReg_In;
    assign WB_RegWrite = RegWrite_In;

    // 5. Output cho Forwarding Unit (Hồi tiếp về EX và MEM)
    assign Forward_Result_WB = WB_Final_Data;

endmodule


