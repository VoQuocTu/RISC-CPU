`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/08/2026 08:10:18 PM
// Design Name: 
// Module Name: Top_CPU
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


module Top_CPU (
    input wire clk,
    input wire reset
    // Có thể thêm output debug (LED, UART) nếu chạy trên FPGA
);

    // =========================================================================
    // 1. KHAI BÁO DÂY NỐI (INTERCONNECT WIRES)
    // =========================================================================

    // --- Hazard Control ---
    wire Stall, Flush_IF_ID, Flush_ID_EX;

    // --- IF Stage Wires ---
    wire [15:0] IF_Instr, IF_PC_Plus_2, IF_PC_Out;

    // --- IF/ID Register Wires ---
    wire [15:0] ID_Instr, ID_PC_Plus_2;

    // --- ID Stage Wires ---
    wire [15:0] ID_ReadData1, ID_ReadData2, ID_SignExtImm, ID_PC_Next;
    wire [15:0] ID_JumpTarget, ID_BranchAddr;
    wire [2:0]  ID_rs, ID_rt, ID_rd;
    wire        ID_RegDst, ID_ALUSrc, ID_MemtoReg, ID_RegWrite, ID_MemRead, ID_MemWrite;
    wire        ID_Branch, ID_Jump, ID_JumpRegister;
    wire [1:0]  ID_ALUOp;
    wire        ID_IsSigned, ID_IsShift, ID_IsMFSR, ID_SpecialRegWrite;
    wire        ID_PCSrc; // Logic Branch quyết định tại ID

    // --- ID/EX Register Wires ---
    wire [15:0] EX_ReadData1, EX_ReadData2, EX_SignExtImm, EX_PC_Next;
    wire [2:0]  EX_rs, EX_rt, EX_rd, EX_Funct;
    wire        EX_RegDst, EX_ALUSrc, EX_MemtoReg, EX_RegWrite, EX_MemRead, EX_MemWrite;
    wire        EX_IsSigned, EX_IsShift, EX_IsMFSR, EX_SpecialRegWrite;
    wire [1:0]  EX_ALUOp;

    // --- EX Stage Wires ---
    wire [15:0] EX_ALU_Result, EX_WriteData_Mem, EX_HI, EX_LO;
    wire [2:0]  EX_WriteReg_Out;
    wire        EX_Zero;
    
    // Tín hiệu cho phép ALU cập nhật Special Regs (Chỉ khi là lệnh Mult/Div)
    // Mult/Div là R-Type (ALUOp=10), không phải Shift, và Funct là 010 hoặc 011
    wire ALU_Update_Enable;
    assign ALU_Update_Enable = (EX_ALUOp == 2'b10) && (!EX_IsShift) && 
                               ((EX_Funct == 3'b010) || (EX_Funct == 3'b011));

    // --- EX/MEM Register Wires ---
    wire [15:0] MEM_ALU_Result, MEM_WriteData_Mem, MEM_PC_Current;
    wire [2:0]  MEM_WriteReg, MEM_MFSR_Select;
    wire        MEM_RegWrite, MEM_MemtoReg, MEM_IsMFSR, MEM_SpecialRegWrite, MEM_MemRead, MEM_MemWrite;

    // --- MEM Stage Wires ---
    wire [15:0] MEM_ReadData, MEM_ALU_Result_Out, MEM_Forward_Result;
    wire [2:0]  MEM_WriteReg_Out;
    wire        MEM_RegWrite_Out, MEM_MemtoReg_Out;

    // --- MEM/WB Register Wires ---
    wire [15:0] WB_ALU_Result, WB_Mem_ReadData, WB_PC_Current;
    wire [2:0]  WB_WriteReg, WB_MFSR_Select;
    wire        WB_RegWrite, WB_MemtoReg, WB_IsMFSR;

    // --- WB Stage Wires ---
    wire [15:0] WB_Final_Data, WB_Forward_Result;
    wire [2:0]  WB_Final_WriteReg;
    wire        WB_Final_RegWrite;

    // --- Special Registers Wires ---
    wire [15:0] SR_HI, SR_LO, SR_RA, SR_AT, SR_ZERO;

    // --- Forwarding Wires ---
    wire [1:0]  FwdA, FwdB;

    // =========================================================================
    // 2. MODULE INSTANTIATIONS (KẾT NỐI MODULE)
    // =========================================================================

    // --- Tầng IF ---
    IF_Stage if_stage (
        .clk(clk), .reset(reset), .stall(Stall),
        .PCSrc(ID_PCSrc), 
        .Jump(ID_Jump), 
        .JumpRegister(ID_JumpRegister),
        .BranchAddr(ID_BranchAddr), 
        .JumpAddr(ID_JumpTarget), 
        .JumpRegAddr(ID_ReadData1), // JR nhảy theo $rs
        .PC_Out(IF_PC_Out), 
        .PC_Plus_2(IF_PC_Plus_2), 
        .Instruction(IF_Instr)
    );

    // --- Thanh ghi IF/ID ---
    IF_ID_Reg if_id_reg (
        .clk(clk), .reset(reset), .en(!Stall), .flush(Flush_IF_ID),
        .PC_Plus_2_In(IF_PC_Plus_2), 
        .Instr_In(IF_Instr),
        .PC_Plus_2_Out(ID_PC_Plus_2), 
        .Instr_Out(ID_Instr)
    );

    // --- Tầng ID ---
    ID_Stage id_stage (
        .clk(clk), .reset(reset),
        .Instruction(ID_Instr), 
        .PC_Plus_2(ID_PC_Plus_2),
        // Hồi tiếp từ WB để ghi Register File
        .WB_WriteReg(WB_Final_WriteReg), 
        .WB_WriteData(WB_Final_Data), 
        .WB_RegWrite(WB_Final_RegWrite),
        // Hazard
        .Hazard_Stall(Stall), 
        .Hazard_Flush(Flush_IF_ID),
        // Outputs Data
        .ReadData1(ID_ReadData1), 
        .ReadData2(ID_ReadData2), 
        .SignExtImm(ID_SignExtImm),
        .rs(ID_rs), .rt(ID_rt), .rd(ID_rd), 
        .PC_Next_Out(ID_PC_Next),
        // Outputs Control
        .RegDst(ID_RegDst), .ALUSrc(ID_ALUSrc), .MemtoReg(ID_MemtoReg), 
        .RegWrite(ID_RegWrite), .MemRead(ID_MemRead), .MemWrite(ID_MemWrite),
        .Branch(ID_Branch), .Jump(ID_Jump), .JumpRegister(ID_JumpRegister),
        .ALUOp(ID_ALUOp), .IsSigned(ID_IsSigned), .IsShift(ID_IsShift),
        .IsMFSR(ID_IsMFSR), .SpecialRegWrite(ID_SpecialRegWrite),
        // Outputs Addr Calc
        .JumpTargetAddr(ID_JumpTarget), 
        .BranchAddr(ID_BranchAddr), 
        .PCSrc(ID_PCSrc)
    );

    // --- Thanh ghi ID/EX ---
    ID_EX_Reg id_ex_reg (
        .clk(clk), .reset(reset), .en(1'b1), .flush(Flush_ID_EX),
        // Inputs
        .RegWrite_In(ID_RegWrite), .MemtoReg_In(ID_MemtoReg), 
        .IsMFSR_In(ID_IsMFSR), .SpecialRegWrite_In(ID_SpecialRegWrite),
        .MemRead_In(ID_MemRead), .MemWrite_In(ID_MemWrite),
        .RegDst_In(ID_RegDst), .ALUSrc_In(ID_ALUSrc), 
        .ALUOp_In(ID_ALUOp), .IsSigned_In(ID_IsSigned), .IsShift_In(ID_IsShift),
        .ReadData1_In(ID_ReadData1), .ReadData2_In(ID_ReadData2),
        .SignExtImm_In(ID_SignExtImm), .PC_Next_In(ID_PC_Next),
        .rs_In(ID_rs), .rt_In(ID_rt), .rd_In(ID_rd), .Funct_In(ID_Instr[2:0]),
        // Outputs
        .RegWrite_Out(EX_RegWrite), .MemtoReg_Out(EX_MemtoReg), 
        .IsMFSR_Out(EX_IsMFSR), .SpecialRegWrite_Out(EX_SpecialRegWrite),
        .MemRead_Out(EX_MemRead), .MemWrite_Out(EX_MemWrite),
        .RegDst_Out(EX_RegDst), .ALUSrc_Out(EX_ALUSrc), 
        .ALUOp_Out(EX_ALUOp), .IsSigned_Out(EX_IsSigned), .IsShift_Out(EX_IsShift),
        .ReadData1_Out(EX_ReadData1), .ReadData2_Out(EX_ReadData2),
        .SignExtImm_Out(EX_SignExtImm), .PC_Next_Out(EX_PC_Next),
        .rs_Out(EX_rs), .rt_Out(EX_rt), .rd_Out(EX_rd), .Funct_Out(EX_Funct)
    );

    // --- Tầng EX ---
    EX_Stage ex_stage (
        .clk(clk), .reset(reset),
        .ReadData1(EX_ReadData1), .ReadData2(EX_ReadData2), .SignExtImm(EX_SignExtImm),
        .rs_addr(EX_rs), .rt_addr(EX_rt), .rd_addr(EX_rd), .Funct(EX_Funct),
        .RegDst(EX_RegDst), .ALUSrc(EX_ALUSrc), .ALUOp(EX_ALUOp),
        .IsSigned(EX_IsSigned), .IsShift(EX_IsShift), 
        .IsMFSR(EX_IsMFSR), .SpecialRegWrite(EX_SpecialRegWrite),
        .MemRead(EX_MemRead), .MemWrite(EX_MemWrite),
        .ForwardA(FwdA), .ForwardB(FwdB),
        .Result_MEM(MEM_Forward_Result), .Result_WB(WB_Forward_Result),
        // Outputs
        .ALU_Result(EX_ALU_Result), .WriteData_Mem(EX_WriteData_Mem), 
        .WriteReg_Out(EX_WriteReg_Out),
        .HI_Out(EX_HI), .LO_Out(EX_LO), .Zero(EX_Zero)
    );

    // --- Thanh ghi EX/MEM ---
    EX_MEM_Reg ex_mem_reg (
        .clk(clk), .reset(reset), .en(1'b1),
        // Inputs
        .RegWrite_In(EX_RegWrite), .MemtoReg_In(EX_MemtoReg), 
        .IsMFSR_In(EX_IsMFSR), .SpecialRegWrite_In(EX_SpecialRegWrite),
        .MemRead_In(EX_MemRead), .MemWrite_In(EX_MemWrite),
        .ALU_Result_In(EX_ALU_Result), .WriteData_Mem_In(EX_WriteData_Mem), 
        .PC_Current_In(EX_PC_Next),
        .WriteReg_In(EX_WriteReg_Out), .MFSR_Select_In(EX_Funct),
        // Outputs
        .RegWrite_Out(MEM_RegWrite), .MemtoReg_Out(MEM_MemtoReg), 
        .IsMFSR_Out(MEM_IsMFSR), .SpecialRegWrite_Out(MEM_SpecialRegWrite),
        .MemRead_Out(MEM_MemRead), .MemWrite_Out(MEM_MemWrite),
        .ALU_Result_Out(MEM_ALU_Result), .WriteData_Mem_Out(MEM_WriteData_Mem), 
        .PC_Current_Out(MEM_PC_Current),
        .WriteReg_Out(MEM_WriteReg), .MFSR_Select_Out(MEM_MFSR_Select)
    );

    // --- Tầng MEM ---
    MEM_Stage mem_stage (
        .clk(clk), .reset(reset),
        .ALU_Result(MEM_ALU_Result), .WriteData_Mem(MEM_WriteData_Mem), 
        .WriteReg_In(MEM_WriteReg),
        .RegWrite_In(MEM_RegWrite), .MemtoReg_In(MEM_MemtoReg), 
        .MemRead(MEM_MemRead), .MemWrite(MEM_MemWrite),
        // Outputs
        .Mem_ReadData(MEM_ReadData), .ALU_Result_Out(MEM_ALU_Result_Out), 
        .WriteReg_Out(MEM_WriteReg_Out),
        .RegWrite_Out(MEM_RegWrite_Out), .MemtoReg_Out(MEM_MemtoReg_Out), 
        .Forward_Result_MEM(MEM_Forward_Result)
    );

    // --- Thanh ghi MEM/WB ---
    MEM_WB_Reg mem_wb_reg (
        .clk(clk), .reset(reset), .en(1'b1),
        // Inputs
        .RegWrite_In(MEM_RegWrite_Out), .MemtoReg_In(MEM_MemtoReg_Out), 
        .IsMFSR_In(MEM_IsMFSR), .MFSR_Select_In(MEM_MFSR_Select), 
        .ALU_Result_In(MEM_ALU_Result_Out),
        .Mem_ReadData_In(MEM_ReadData), .PC_Current_In(MEM_PC_Current), 
        .WriteReg_In(MEM_WriteReg_Out),
        // Outputs
        .RegWrite_Out(WB_RegWrite), .MemtoReg_Out(WB_MemtoReg), 
        .IsMFSR_Out(WB_IsMFSR), .MFSR_Select_Out(WB_MFSR_Select), 
        .ALU_Result_Out(WB_ALU_Result), .Mem_ReadData_Out(WB_Mem_ReadData),
        .PC_Current_Out(WB_PC_Current), .WriteReg_Out(WB_WriteReg)
    );

    // --- Special Registers (HI, LO, RA...) ---
    SpecialRegs special_regs (
        .clk(clk), .reset(reset),
        // Update từ ALU (Mult/Div tại EX)
        .ALU_HI(EX_HI), .ALU_LO(EX_LO), 
        .ALU_Update_En(ALU_Update_Enable), // (Lưu ý: Bạn nên thêm logic enable từ EX nếu không muốn update liên tục)
        // Update từ lệnh MTSR (Lấy data từ WB - chính là $rt đã qua ALU)
        .MTSR_Data(MEM_ALU_Result), 
        .MTSR_Write_En(MEM_SpecialRegWrite), // Kích hoạt khi lệnh MTSR vừa qua khỏi MEM (vào WB)
        .Select_Reg(MEM_MFSR_Select),
        // Read Outputs
        .HI_Out(SR_HI), .LO_Out(SR_LO), 
        .RA_Out(SR_RA), .AT_Out(SR_AT), .ZERO_Out(SR_ZERO)
    );

    // --- Tầng WB ---
    WB_Stage wb_stage (
        .clk(clk), .reset(reset),
        .ALU_Result(WB_ALU_Result), .Mem_ReadData(WB_Mem_ReadData), 
        .WriteReg_In(WB_WriteReg),
        .PC_Current(WB_PC_Current), 
        .RegWrite_In(WB_RegWrite), .MemtoReg(WB_MemtoReg),
        .IsMFSR(WB_IsMFSR), .MFSR_Select(WB_MFSR_Select),
        .HI_Data(SR_HI), .LO_Data(SR_LO), .RA_Data(SR_RA), .AT_Data(SR_AT),
        // Outputs Final
        .WB_Final_Data(WB_Final_Data), 
        .WB_WriteReg(WB_Final_WriteReg), 
        .WB_RegWrite(WB_Final_RegWrite),
        .Forward_Result_WB(WB_Forward_Result)
    );

    // --- Hazard & Forwarding Units ---
    HazardUnit hazard_unit (
        .ID_rs(ID_rs), .ID_rt(ID_rt), 
        .EX_rt(EX_rt), .EX_MemRead(EX_MemRead),
        .PCSrc(ID_PCSrc), .Jump(ID_Jump),
        .Stall(Stall), .Flush_IF_ID(Flush_IF_ID), .Flush_ID_EX(Flush_ID_EX)
    );

    ForwardingUnit fwd_unit (
        .ID_EX_rs(EX_rs), .ID_EX_rt(EX_rt),
        .EX_MEM_rd(MEM_WriteReg_Out), .EX_MEM_RegWrite(MEM_RegWrite_Out),
        .MEM_WB_rd(WB_Final_WriteReg), .MEM_WB_RegWrite(WB_Final_RegWrite),
        .ForwardA(FwdA), .ForwardB(FwdB)
    );

endmodule
