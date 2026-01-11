`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: DataMemory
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


module DataMemory (
    input wire clk,
    input wire [15:0] Address,    // Địa chỉ Byte (nhưng truy cập Word)
    input wire [15:0] WriteData,  // Dữ liệu cần ghi
    input wire MemRead,
    input wire MemWrite,
    
    output reg [15:0] ReadData
);
    // Khai báo bộ nhớ: 1024 ô nhớ 16-bit (2KB)
    // Bạn có thể tăng size nếu FPGA đủ chỗ
    reg [15:0] memory [0:1023];

    // Logic Đọc (Asynchronous Read - Đọc ngay lập tức)
    // Để dữ liệu kịp chuẩn bị cho tầng WB trong cùng chu kỳ hoặc chu kỳ sau
    always @(*) begin
        if (MemRead)
            // Address[15:1] tương đương chia 2 để lấy chỉ số mảng (Word Index)
            ReadData = memory[Address[15:1]];
        else
            ReadData = 16'h0000;
    end

    // Logic Ghi (Synchronous Write - Ghi theo xung nhịp)
    always @(posedge clk) begin
        if (MemWrite) begin
            memory[Address[15:1]] <= WriteData;
            
            // (Optional) Debug: Hiển thị giá trị ghi lên Console khi mô phỏng
            // $display("Memory Write: Addr=%h, Data=%h", Address, WriteData);
        end
    end

endmodule

