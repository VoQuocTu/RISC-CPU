`timescale 1ns / 1ps
`include "defines.vh"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: ControlUnit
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


module ControlUnit (
    input wire [3:0] Opcode,
    input wire [2:0] Funct,
    
    // Các tín hiệu cơ bản
    output reg RegDst,       // 0: rt, 1: rd
    output reg ALUSrc,       // 0: Reg, 1: Imm
    output reg MemtoReg,     // 0: ALU, 1: Mem
    output reg RegWrite,     // Ghi vào Register File ($0-$7)
    output reg MemRead,      // Đọc bộ nhớ
    output reg MemWrite,     // Ghi bộ nhớ
    output reg Branch,       // Lệnh rẽ nhánh (BNEQ, BGTZ)
    output reg Jump,         // Lệnh nhảy (JUMP)
    output reg JumpRegister, // Lệnh nhảy thanh ghi (JR)
    
    // Tín hiệu điều khiển ALU
    output reg [1:0] ALUOp,
    output reg IsSigned,     // Phép tính có dấu
    output reg IsShift,      // Phép dịch bit
    
    // Tín hiệu cho Thanh ghi đặc biệt (MỚI THÊM)
    output reg IsMFSR,          // 1: Chọn dữ liệu từ Special Regs để ghi vào GPR
    output reg SpecialRegWrite  // 1: Ghi dữ liệu vào Special Regs (lệnh MTSR)
);

    always @(*) begin
        // 1. Reset tất cả về 0 mặc định để tránh Latch
        {RegDst, ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, 
         Branch, Jump, JumpRegister, ALUOp, IsSigned, IsShift, 
         IsMFSR, SpecialRegWrite} = 0;

        case (Opcode)
            `OP_ALU0: begin // 0000: R-type Unsigned 
                RegDst = 1; RegWrite = 1; ALUOp = 2'b10; IsSigned = 0;
            end
            
            `OP_ALU1: begin // 0001: R-type Signed 
                ALUOp = 2'b10; IsSigned = 1;
                if (Funct == 3'b111) begin // Funct 111: JR (Jump Register)
                    JumpRegister = 1; 
                    RegWrite = 0; // Không ghi vào GPR
                end else begin
                    RegDst = 1; RegWrite = 1;
                end
            end
            
            `OP_ALU2: begin // 0010: Shift/Rotate [cite: 304]
                RegDst = 1; RegWrite = 1; ALUOp = 2'b10; IsShift = 1;
            end
            
            `OP_ADDI: begin // 0011: ADDI (Signed Imm) 
                ALUSrc = 1; RegWrite = 1; ALUOp = 2'b00; IsSigned = 1;
            end
            
            `OP_SLTI: begin // 0100: SLTI (Set Less Than Immediate) 
                ALUSrc = 1; RegWrite = 1; ALUOp = 2'b11; IsSigned = 1; 
                // ALUOp 11 sẽ kích hoạt logic so sánh SLT trong ALU
            end
            
            `OP_BNEQ, `OP_BGTZ: begin // 0101, 0110: Branch
                Branch = 1; ALUOp = 2'b01; // Dùng phép trừ để so sánh
            end
            
            `OP_JUMP: begin // 0111: JUMP
                Jump = 1;
            end
            
            `OP_LH: begin // 1000: Load Half-word
                ALUSrc = 1; MemtoReg = 1; RegWrite = 1; MemRead = 1; ALUOp = 2'b00;
            end
            
            `OP_SH: begin // 1001: Store Half-word
                ALUSrc = 1; MemWrite = 1; ALUOp = 2'b00;
            end
            
            `OP_MFSR: begin // 1010: Move From Special Register 
                RegDst = 1;     // Ghi vào rd (ví dụ mfz $rd) 
                RegWrite = 1;   // Cho phép ghi vào Register File
                IsMFSR = 1;     // Bật cờ này để WB Stage chọn MUX từ Special Regs
            end
            
            `OP_MTSR: begin // 1011: Move To Special Register 
                RegWrite = 0;        // KHÔNG ghi vào Register File thường
                SpecialRegWrite = 1; // Cho phép ghi vào khối Special Registers
                // MTSR dùng $rt làm nguồn dữ liệu (mtra $rt) 
            end
            
            `OP_HALT: begin // 1111: Halt
                // Không làm gì cả, hoặc có thể thêm tín hiệu dừng clock nếu muốn
            end
            
            default: begin
                // Giữ nguyên mặc định (all 0)
            end
        endcase
    end
endmodule

