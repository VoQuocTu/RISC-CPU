`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: IF_ID_Reg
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


module IF_ID_Reg (
    input wire clk,
    input wire reset,

    // --- Tín hiệu điều khiển Pipeline ---
    input wire en,      // Enable (Active High): Thường nối với (!stall)
    input wire flush,   // Flush (Active High): Xóa lệnh (khi sai dự đoán nhánh)

    // --- Data Inputs (Từ tầng IF) ---
    input wire [15:0] PC_Plus_2_In,  // Địa chỉ PC kế tiếp (PC + 2)
    input wire [15:0] Instr_In,      // Lệnh vừa đọc từ bộ nhớ

    // --- Data Outputs (Sang tầng ID) ---
    output reg [15:0] PC_Plus_2_Out,
    output reg [15:0] Instr_Out
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Khi Reset: Xóa toàn bộ dữ liệu
            PC_Plus_2_Out <= 16'd0;
            Instr_Out     <= 16'd0; // Lệnh NOP (add $0, $0, $0)
        end
        else if (flush) begin
            // Khi Flush (ví dụ: Branch taken):
            // Xóa lệnh hiện tại để tránh thực thi sai, thay bằng NOP
            PC_Plus_2_Out <= 16'd0; // Hoặc giữ nguyên PC tùy chiến lược, nhưng Instr phải là NOP
            Instr_Out     <= 16'd0; 
        end
        else if (en) begin
            // Khi Enable (Không bị Stall): Cập nhật dữ liệu mới từ IF
            PC_Plus_2_Out <= PC_Plus_2_In;
            Instr_Out     <= Instr_In;
        end
        // Nếu (!en) tức là Stall: Giữ nguyên giá trị cũ (Latch)
    end

endmodule

