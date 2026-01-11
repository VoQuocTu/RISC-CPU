`timescale 1ns / 1ps
`include "defines.vh"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: SpecialRegs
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


module SpecialRegs (
    input wire clk,
    input wire reset,

    // --- Cập nhật từ ALU (cho lệnh MULT, DIV) ---
    input wire [15:0] ALU_HI,
    input wire [15:0] ALU_LO,
    input wire        ALU_Update_En, // Tín hiệu báo có lệnh Mult/Div hoàn tất

    // --- Cập nhật từ lệnh MTSR (Move To Special Register) ---
    input wire [15:0] MTSR_Data,     // Dữ liệu từ thanh ghi $rt (ở tầng WB)
    input wire        MTSR_Write_En, // Tín hiệu SpecialRegWrite từ WB
    input wire [2:0]  Select_Reg,    // Funct code để chọn thanh ghi ghi vào

    // --- Outputs (Đọc ra cho lệnh MFSR tại tầng WB) ---
    output wire [15:0] HI_Out,
    output wire [15:0] LO_Out,
    output wire [15:0] RA_Out,
    output wire [15:0] AT_Out,
    output wire [15:0] ZERO_Out      // Luôn là 0
);

    // Khai báo thanh ghi
    reg [15:0] HI, LO, RA, AT;

    // $ZERO luôn là 0
    assign ZERO_Out = 16'h0000;
    
    // Output giá trị hiện tại
    assign HI_Out = HI;
    assign LO_Out = LO;
    assign RA_Out = RA;
    assign AT_Out = AT;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            HI <= 0; LO <= 0; RA <= 0; AT <= 0;
        end
        else begin
            // 1. Ưu tiên cập nhật từ ALU (MULT/DIV)
            if (ALU_Update_En) begin
                HI <= ALU_HI;
                LO <= ALU_LO;
            end
            
            // 2. Cập nhật từ lệnh MTSR (Ghi đè nếu có)
            if (MTSR_Write_En) begin
                case (Select_Reg)
                    3'b010: RA <= MTSR_Data; // mtra
                    3'b011: AT <= MTSR_Data; // mtat
                    3'b100: HI <= MTSR_Data; // mthi
                    3'b101: LO <= MTSR_Data; // mtlo
                    // Các trường hợp khác (000, 001...) không làm gì hoặc không xác định
                endcase
            end
        end
    end

endmodule


