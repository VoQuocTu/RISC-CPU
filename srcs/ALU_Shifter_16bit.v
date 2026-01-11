`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: ALU_Shifter_16bit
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


module ALU_Shifter_16bit (
    input  [15:0] A,             // $rs (Hoặc Base Address đã chia đôi)
    input  [15:0] B,             // $rt hoặc Immediate
    input  [4:0]  ALUCtrl,       // Tín hiệu điều khiển
    
    output reg  [15:0] Result,      
    output reg  [15:0] HI,          
    output reg  [15:0] LO,          
    output wire        Zero,        
    output wire        Negative     
);

    // Lấy 4 bit cuối của A làm lượng dịch (theo spec ALU2: A là rs, B là rt) 
    wire [3:0] shamt = A[3:0];
    
    // Biến tạm cho phép tính có dấu
    reg signed [15:0] signed_A, signed_B;
    reg signed [31:0] signed_mul;
    reg        [31:0] unsigned_mul;

    always @(*) begin
        // Mặc định giữ giá trị cũ để tránh latch không mong muốn
        Result = 0; HI = 0; LO = 0;
        signed_A = A;
        signed_B = B;

        case (ALUCtrl)
            // --- ARITHMETIC ---
            5'd0: Result = A + B;        // ADD
            5'd1: Result = A - B;        // SUB
            
            // --- LOGIC ---
            5'd4: Result = A & B;        // AND
            5'd5: Result = A | B;        // OR
            5'd6: Result = A ^ B;        // XOR
            5'd7: Result = ~(A | B);     // NOR

            // --- SHIFT / ROTATE  ---
            5'd8: Result = B >> shamt;   // SHR (Shift Right Logical)
            5'd9: Result = B << shamt;   // SHL (Shift Left Logical)
            5'd10: Result = (B >> shamt) | (B << (16 - shamt)); // ROR
            5'd11: Result = (B << shamt) | (B >> (16 - shamt)); // ROL

            // --- COMPARISON (SLT) ---
            5'd12: Result = (signed_A < signed_B) ? 16'd1 : 16'd0; // SLT Signed
            5'd13: Result = (A < B) ? 16'd1 : 16'd0;               // SLT Unsigned

            // --- MULTIPLY ---
            5'd14: begin // MULTU (Unsigned)
                unsigned_mul = A * B;
                HI = unsigned_mul[31:16];
                LO = unsigned_mul[15:0];
            end
            5'd15: begin // MULT (Signed) 
                signed_mul = signed_A * signed_B;
                HI = signed_mul[31:16];
                LO = signed_mul[15:0];
            end

            // --- DIVIDE ---
            5'd16: begin // DIVU
                if(B != 0) begin
                    LO = A / B;
                    HI = A % B;
                end
            end
            5'd17: begin // DIV [cite: 298]
                if(B != 0) begin
                    LO = signed_A / signed_B;
                    HI = signed_A % signed_B;
                end
            end
            
            default: Result = 0;
        endcase
    end

    // Các cờ trạng thái
    assign Zero = (Result == 16'd0);
    assign Negative = Result[15]; // Bit dấu

endmodule
