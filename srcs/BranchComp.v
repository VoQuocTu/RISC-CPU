`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:09:24 PM
// Design Name: 
// Module Name: BranchComp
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


module BranchComp (
    input wire [15:0] A,
    input wire [15:0] B,
    
    output wire BrEq,     // Báo hiệu A == B
    output wire BrGt,     // Báo hiệu A > B (Signed)
    output wire BrGtZero  // Báo hiệu A > 0 (Signed) - Cho BGTZ
);

    assign BrEq = (A == B);
    assign BrGt = ($signed(A) > $signed(B));
    assign BrGtZero = ($signed(A) > 16'sd0);

endmodule
