`timescale 1ns / 1ps

module tb_Top_CPU();

    // 1. Khai báo tín hiệu
    reg clk;
    reg reset;

    // 2. Kết nối với CPU (Device Under Test)
    Top_CPU uut (
        .clk(clk),
        .reset(reset)
    );

    // 3. Tạo xung Clock (100MHz -> chu kỳ 10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Đảo trạng thái mỗi 5ns
    end

    // 4. Kịch bản chạy mô phỏng
    initial begin
        // Giai đoạn 1: Reset hệ thống
        $display("--- SIMULATION START ---");
        reset = 1;
        #20; // Giữ reset trong 20ns (2 chu kỳ)
        
        // Giai đoạn 2: Thả Reset cho CPU chạy
        reset = 0;
        $display("Reset released. CPU running...");

        // Giai đoạn 3: Chờ đủ lâu để chương trình chạy xong
        // (Chương trình có 4 lệnh, qua pipeline 5 tầng mất khoảng 10-15 chu kỳ)
        #200; 

        // Giai đoạn 4: Kiểm tra kết quả (Optional)
        // Xem giá trị thanh ghi số 3 ($3) trong Register File có bằng 8 không
        // Đường dẫn: uut -> id_stage -> reg_file -> registers[3]
        $display("Check Result in Register $3:");
        $display("Expected: 8, Actual: %d", uut.id_stage.reg_file.registers[3]);

        $display("--- SIMULATION END ---");
        $stop;
    end

endmodule