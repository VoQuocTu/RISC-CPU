`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: HazardUnit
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


module HazardUnit (
    // --- Inputs kiểm tra Load-Use Hazard ---
    input wire [2:0] ID_rs,       // Thanh ghi nguồn 1 đang giải mã
    input wire [2:0] ID_rt,       // Thanh ghi nguồn 2 đang giải mã
    input wire [2:0] EX_rt,       // Thanh ghi đích của lệnh trước đó (tại EX)
    input wire       EX_MemRead,  // Lệnh trước đó có phải là Load không?

    // --- Inputs kiểm tra Control Hazard (Branch/Jump) ---
    input wire PCSrc,             // 1: Có Branch/Jump (lấy từ Control Unit hoặc Branch Comp)
    input wire Jump,              // 1: Có lệnh Jump không điều kiện

    // --- Outputs điều khiển Pipeline ---
    output reg Stall,             // 1: Dừng PC và IF/ID
    output reg Flush_IF_ID,       // 1: Xóa lệnh tại IF/ID
    output reg Flush_ID_EX        // 1: Xóa lệnh tại ID/EX
);

    always @(*) begin
        // Mặc định không Stall, không Flush
        Stall = 0;
        Flush_IF_ID = 0;
        Flush_ID_EX = 0;

        // 1. LOAD-USE HAZARD DETECTION
        // Nếu lệnh ở EX là Load (MemRead=1) VÀ nó ghi vào thanh ghi mà ID đang cần đọc ($rs hoặc $rt)
        if (EX_MemRead && ((EX_rt == ID_rs) || (EX_rt == ID_rt))) begin
            Stall = 1;        // Freeze PC & IF/ID
            Flush_ID_EX = 1;  // Chèn NOP vào ID/EX (để lệnh Load đi tiếp, lệnh sau đứng lại)
        end

        // 2. CONTROL HAZARD (Branch/Jump Taken)
        // Nếu quyết định nhảy (PCSrc hoặc Jump), lệnh đang ở IF và ID là lệnh sai (tuần tự)
        // Cần xóa chúng đi.
        if (PCSrc || Jump) begin
            Flush_IF_ID = 1;
            // Nếu Branch quyết định ở giai đoạn EX, có thể cần Flush cả ID/EX
            // Tùy thuộc vào thiết kế "Branch Decision" nằm ở ID hay EX.
            // Ở đây giả sử Branch quyết định tại ID -> Chỉ cần Flush IF/ID
        end
    end

endmodule

