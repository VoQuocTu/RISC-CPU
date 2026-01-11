`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: Instruction_Memory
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


module Instruction_Memory (
    input wire [15:0] addr,       // Địa chỉ từ PC (Byte address)
    output reg [15:0] instruction // Lệnh 16-bit
);

    // Khai báo ROM: 1024 ô nhớ (2KB)
    reg [15:0] rom [0:1023];

    initial begin
        // Load mã máy từ file text hex (bạn cần tạo file này để chạy mô phỏng)
        // Cú pháp file .mem: Mỗi dòng là 1 mã hex 16-bit (ví dụ: 3001)
        $readmemh("program.mem", rom);
    end

    always @(*) begin
        // addr[15:1] tương đương chia 2
        // Vì PC nhảy 0 -> 2 -> 4 -> 6...
        // Index ROM: 0 -> 1 -> 2 -> 3...
        instruction = rom[addr[15:1]];
    end

endmodule

