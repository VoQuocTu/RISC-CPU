`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: RegisterFile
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


module RegisterFile (
    input wire clk,
    input wire reset,
    input wire [2:0] ReadReg1,  // Địa chỉ đọc 1 ($rs)
    input wire [2:0] ReadReg2,  // Địa chỉ đọc 2 ($rt)
    input wire [2:0] WriteReg,  // Địa chỉ ghi ($rd hoặc $rt)
    input wire [15:0] WriteData,// Dữ liệu ghi
    input wire RegWrite,        // Tín hiệu cho phép ghi
    
    output wire [15:0] ReadData1,
    output wire [15:0] ReadData2
);

    reg [15:0] registers [0:7]; // 8 thanh ghi 16-bit
    integer i;

    // Logic Ghi
    always @(negedge clk or posedge reset) begin // Dùng negedge để fix Read-After-Write hazard đơn giản
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 16'b0;
        end
        else if (RegWrite && WriteReg != 3'b000) begin // $0 luôn là 0? Đề không nói $0 là hằng số 0, nhưng MIPS chuẩn là vậy.
             // Tuy nhiên, đề có thanh ghi đặc biệt $ZERO riêng. 
             // Với $0-$7 là GPR, ta cứ cho ghi bình thường trừ khi đề cấm.
             registers[WriteReg] <= WriteData;
        end
    end

    // Logic Đọc (Tổ hợp - xuất data ngay lập tức)
    assign ReadData1 = registers[ReadReg1];
    assign ReadData2 = registers[ReadReg2];

endmodule
