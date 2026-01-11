`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: IF_Stage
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


module IF_Stage (
    input wire clk,
    input wire reset,
    
    // --- Tín hiệu điều khiển từ Hazard Unit ---
    input wire stall,           // 1: Giữ nguyên PC (Freeze), 0: Cập nhật bình thường
    
    // --- Tín hiệu từ Control Unit / Branch Logic (ở tầng ID hoặc EX) ---
    input wire PCSrc,           // 1: Branch taken (Điều kiện rẽ nhánh đúng)
    input wire Jump,            // 1: Lệnh Jump thường (JUMP)
    input wire JumpRegister,    // 1: Lệnh Jump Register (JR $rs) - Opcode ALU1, funct 111 
    
    // --- Các địa chỉ đích ---
    input wire [15:0] BranchAddr,    // Địa chỉ tính từ Branch Target (PC + offset)
    input wire [15:0] JumpAddr,      // Địa chỉ tính từ Jump Target (PC[15:13] || imm) 
    input wire [15:0] JumpRegAddr,   // Giá trị đọc từ thanh ghi $rs (cho lệnh JR)
    
    // --- Outputs gửi sang tầng ID ---
    output wire [15:0] PC_Out,       // Giá trị PC hiện tại
    output wire [15:0] PC_Plus_2,    // PC kế tiếp (dùng để lưu vào $RA nếu cần hoặc chuyển tiếp)
    output wire [15:0] Instruction   // Lệnh 16-bit lấy từ bộ nhớ
);

    // Khai báo thanh ghi PC
    reg [15:0] PC;
    reg [15:0] Next_PC;

    // 1. Bộ cộng PC + 2 (Adder + 2) 
    // Kiến trúc 16-bit nhưng đánh địa chỉ theo byte, nên lệnh kế tiếp cách 2 đơn vị
    assign PC_Plus_2 = PC + 16'd2;

    // 2. PCSrc_MUX: Logic chọn PC tiếp theo
    // Thứ tự ưu tiên: Reset (xử lý ở dưới) > Jump Register > Jump > Branch > PC+2
    always @(*) begin
        if (JumpRegister)
            Next_PC = JumpRegAddr;      // Nhảy đến địa chỉ trong thanh ghi $rs
        else if (Jump)
            Next_PC = JumpAddr;         // Lệnh JUMP
        else if (PCSrc)
            Next_PC = BranchAddr;       // Lệnh Branch (BNEQ, BGTZ) thỏa điều kiện
        else
            Next_PC = PC_Plus_2;        // Mặc định nạp lệnh tuần tự
    end

    // 3. PC Register Logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            PC <= 16'd0;                // Reset về địa chỉ 0
        end 
        else if (!stall) begin          // Chỉ cập nhật khi không bị Stall
            PC <= Next_PC;
        end
        // Nếu stall == 1, giữ nguyên giá trị PC cũ
    end

    // Output giá trị PC hiện tại
    assign PC_Out = PC;

    // 4. Kết nối Instruction Memory
    // Gọi module bộ nhớ lệnh (Cần file Instruction_Memory.v riêng hoặc code trực tiếp ROM ở đây)
    Instruction_Memory inst_mem (
        .addr(PC),
        .instruction(Instruction)
    );

endmodule
