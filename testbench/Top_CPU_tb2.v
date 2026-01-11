`timescale 1ns / 1ps

module tb_Top_CPU();

    reg clk;
    reg reset;
    
    Top_CPU uut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $display("============================================");
        $display(" TEST CASE: MEMORY, SHIFT & SPECIAL REGS    ");
        $display(" Goal: Load 5 -> Shift Left 4 -> Move to HI ");
        $display("============================================");

        // 1. Reset
        reset = 1;
        #20;
        reset = 0;
        $display("[Time %0t] Reset released. CPU running...", $time);

        // 2. Chờ chạy xong (Khoảng 200ns là đủ cho 10 lệnh)
        #250;
        
        // 3. CHECK KẾT QUẢ
        $display("--------------------------------------------");
        $display("              FINAL CHECK                   ");
        $display("--------------------------------------------");

        // Check 1: Load Memory (Thanh ghi $3 lúc đầu)
        // Lưu ý: $3 bị ghi đè bởi lệnh Shift sau đó, nên ta check gián tiếp qua kết quả Shift
        
        // Check 2: Shift Result ($3 sau khi shift)
        // Giá trị thanh ghi $3 có thể đã bị xóa ở lệnh số 8, nên ta check $5 (lấy từ HI)
        
        // Check 3: Special Register Flow ($5 lấy từ HI)
        if (uut.id_stage.reg_file.registers[5] === 16'd80) 
            $display("[PASS] Register $5 = 80 (Correct: 5 << 4).");
        else 
            $display("[FAIL] Register $5 = %d (Expected: 80).", uut.id_stage.reg_file.registers[5]);

        // Check 4: Kiểm tra ngầm trong Special Register HI
        if (uut.special_regs.HI === 16'd80)
            $display("[PASS] Internal HI Register = 80.");
        else
            $display("[FAIL] Internal HI Register = %d.", uut.special_regs.HI);

        $display("============================================");
        $stop;
    end
    
    // Monitor để debug từng lệnh
    initial begin
        $monitor("Time:%3d | PC:%h | Instr:%h | R3:%d | R5:%d | HI:%d", 
                 $time, uut.if_stage.PC, uut.if_stage.Instruction, 
                 uut.id_stage.reg_file.registers[3], 
                 uut.id_stage.reg_file.registers[5],
                 uut.special_regs.HI);
    end

endmodule