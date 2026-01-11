`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: ForwardingUnit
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


module ForwardingUnit (
    input wire [2:0] ID_EX_rs,    // Thanh ghi nguồn A tại EX
    input wire [2:0] ID_EX_rt,    // Thanh ghi nguồn B tại EX
    
    input wire [2:0] EX_MEM_rd,   // Thanh ghi đích tại MEM (Lệnh trước 1 chu kỳ)
    input wire       EX_MEM_RegWrite,
    
    input wire [2:0] MEM_WB_rd,   // Thanh ghi đích tại WB (Lệnh trước 2 chu kỳ)
    input wire       MEM_WB_RegWrite,
    
    output reg [1:0] ForwardA,    // Điều khiển MUX cho nguồn A
    output reg [1:0] ForwardB     // Điều khiển MUX cho nguồn B
);

    always @(*) begin
        // --- Forwarding cho Nguồn A (rs) ---
        ForwardA = 2'b00; // Mặc định: ID/EX

        // EX Hazard (Ưu tiên cao hơn MEM Hazard): Lệnh liền trước ghi vào rs
        if (EX_MEM_RegWrite && (EX_MEM_rd != 0) && (EX_MEM_rd == ID_EX_rs)) begin
            ForwardA = 2'b10; // Lấy từ MEM
        end
        // MEM Hazard: Lệnh trước nữa ghi vào rs (và không bị che bởi lệnh liền trước)
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 0) && (MEM_WB_rd == ID_EX_rs)) begin
            ForwardA = 2'b01; // Lấy từ WB
        end


        // --- Forwarding cho Nguồn B (rt) ---
        ForwardB = 2'b00; // Mặc định: ID/EX

        // EX Hazard
        if (EX_MEM_RegWrite && (EX_MEM_rd != 0) && (EX_MEM_rd == ID_EX_rt)) begin
            ForwardB = 2'b10; // Lấy từ MEM
        end
        // MEM Hazard
        else if (MEM_WB_RegWrite && (MEM_WB_rd != 0) && (MEM_WB_rd == ID_EX_rt)) begin
            ForwardB = 2'b01; // Lấy từ WB
        end
    end

endmodule


