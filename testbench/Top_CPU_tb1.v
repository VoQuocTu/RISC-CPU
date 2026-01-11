`timescale 1ns / 1ps

module tb_Top_CPU();

    reg clk;
    reg reset;
    
    // Instance CPU
    Top_CPU uut (
        .clk(clk),
        .reset(reset)
    );

    // Clock 10ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    integer i;

    initial begin
        // 1. Reset hệ thống
        $display("========================================");
        $display("   TEST CASE: LOOP SUM (1+2+3 = 6)      ");
        $display("========================================");
        reset = 1;
        #20;
        reset = 0;
        $display("[Time %0t] Reset released. CPU running...", $time);

        // 2. Chờ chương trình chạy
        // Vòng lặp chạy 3 lần, mỗi lần tốn vài chu kỳ + stall do branch.
        // Ta chờ khoảng 500ns là dư dả.
        #500;
        
        // 3. KIỂM TRA KẾT QUẢ
        $display("----------------------------------------");
        $display("           CHECKING RESULTS             ");
        $display("----------------------------------------");

        // Kiểm tra thanh ghi $2 (Chứa tổng) - Đường dẫn tùy vào tên biến của bạn
        if (uut.id_stage.reg_file.registers[2] === 16'd6) 
            $display("[PASS] Register $2 contains 6 (Correct Sum).");
        else 
            $display("[FAIL] Register $2 contains %d (Expected: 6).", uut.id_stage.reg_file.registers[2]);

        // Kiểm tra Bộ nhớ tại địa chỉ 20 (Index 10 vì mảng word 16-bit)
        // Lệnh SH $2, $0, 10 -> Addr = (0+10)<<1 = 20.
        // Trong DataMemory module, index = Addr >> 1 = 10.
        if (uut.mem_stage.dmem.memory[10] === 16'd6) 
            $display("[PASS] Memory[20] contains 6 (Store worked).");
        else 
            $display("[FAIL] Memory[20] contains %d (Expected: 6).", uut.mem_stage.dmem.memory[10]);

        $display("========================================");
        $stop;
    end
    
    // Monitor để xem PC chạy thế nào (Debug)
    initial begin
        $monitor("Time: %0t | PC: %h | Instr: %h | R1(n): %d | R2(Sum): %d", 
                 $time, uut.if_stage.PC, uut.if_stage.Instruction, 
                 uut.id_stage.reg_file.registers[1], 
                 uut.id_stage.reg_file.registers[2]);
    end

endmodule