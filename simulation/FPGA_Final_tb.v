`timescale 1ns / 1ps
module FPGA_Final_tb;
    reg CLOCK_50; reg [1:0] SW; reg [3:0] KEY;
    wire [9:0] LEDR; wire [6:0] HEX0,HEX1,HEX2,HEX3,HEX4,HEX5;
    reg [3:0] saved_position; integer write_count,i; // Test variables
    FPGA_Final #(.CLOCK_HZ(160),.DEBOUNCE_CYCLES(2)) dut(
        .CLOCK_50(CLOCK_50),.SW(SW),.KEY(KEY),.LEDR(LEDR),
        .HEX0(HEX0),.HEX1(HEX1),.HEX2(HEX2),.HEX3(HEX3),.HEX4(HEX4),.HEX5(HEX5));
    initial CLOCK_50=0; // Initialize simulation clock
    always #5 CLOCK_50=~CLOCK_50; // 10 ns simulation clock
    always @(posedge CLOCK_50) begin
        if (dut.rst_n && dut.ram_wren) begin // Monitor RAM writes
            if (dut.ram_address !== write_count[3:0]) begin
                $display("FAIL: RAM address order"); $finish;
            end
            write_count=write_count+1;
        end
    end
    task press_key; input integer key_number; // Simulate a button press
        begin
            @(negedge CLOCK_50); KEY[key_number]=0; // Press active-low key
            repeat(8) @(negedge CLOCK_50); KEY[key_number]=1;
            repeat(8) @(negedge CLOCK_50); // Allow debouncer to settle
        end
    endtask
    task check_result; input condition; input [767:0] description;
        begin
            if (condition !== 1'b1) begin
                $display("TEST FAILED: %s",description); $finish;
            end else $display("TEST PASSED: %s",description);
        end
    endtask
    initial begin // Run scenario checks
        write_count=0; SW=2'b00; KEY=4'b0111;
        repeat(10) @(negedge CLOCK_50); KEY=4'b1111;
        repeat(10) @(negedge CLOCK_50);
        check_result(dut.score_tens==0 && dut.score_ones==0,"Initial score 00");
        check_result(dut.display_mode==0,"System starts in IDLE");
        press_key(1); wait(dut.display_mode==1); @(negedge CLOCK_50);
        check_result(write_count==16,"All 16 RAM locations written");
        check_result(dut.target_ram.memory[0]==4 && dut.target_ram.memory[15]==7,
            "RAM first and last values correct");
        check_result(dut.target==4,"First RAM target is LEDR4");
        wait(dut.position==4); press_key(0); wait(dut.display_mode==2);
        @(negedge CLOCK_50); // Sample stable output
        check_result(dut.score_ones==1 && dut.score_tens==0,"Correct hit score 01");
        check_result(HEX5==7'b0001100 && HEX4==7'b0001000 &&
            HEX3==7'b0010010 && HEX2==7'b0010010,"Display PASS");
        repeat(20) @(negedge CLOCK_50);
        check_result(dut.score_ones==1,"Score increments only once");
        wait(dut.display_mode==1 && dut.target==7); @(negedge CLOCK_50);
        check_result(dut.ram_address==1,"RAM address advances to 1");
        wait(dut.position==9); press_key(0); wait(dut.display_mode==3);
        @(negedge CLOCK_50); // Sample failure result
        check_result(dut.score_ones==1,"Incorrect hit retains score");
        check_result(HEX5==7'b0001110 && HEX4==7'b0001000 &&
            HEX3==7'b1111001 && HEX2==7'b1000111,"Display FAIL");
        wait(dut.display_mode==1 && dut.target==2); press_key(2);
        wait(dut.display_mode==4); @(negedge CLOCK_50);
        saved_position=dut.position; repeat(100) @(negedge CLOCK_50);
        check_result(dut.position==saved_position,"Pause freezes moving LED");
        press_key(2); wait(dut.display_mode==1); @(negedge CLOCK_50);
        check_result(dut.score_ones==1,"Resume retains score");
        repeat(81) @(negedge CLOCK_50);
        check_result(dut.position!=saved_position,"LED movement resumes");
        for(i=2;i<16;i=i+1) begin // Exercise remaining targets
            wait(dut.display_mode==1 && dut.ram_address==i);
            if(dut.target==9) wait(dut.position==8);
            else wait(dut.position==9);
            press_key(0); wait(dut.display_mode==3); @(negedge CLOCK_50);
            check_result(dut.score_ones==1,"Score remains unchanged");
        end
        wait(dut.display_mode==1 && dut.ram_address==0); @(negedge CLOCK_50);
        check_result(dut.target==4,"RAM wraps from 15 to 0");
        @(negedge CLOCK_50); KEY[3]=0; // Assert reset
        repeat(10) @(negedge CLOCK_50); KEY[3]=1;
        repeat(10) @(negedge CLOCK_50);
        check_result(dut.score_tens==0 && dut.score_ones==0,"Reset clears score");
        check_result(dut.display_mode==0,"Reset returns system to IDLE");
        $display("ALL GAME TESTS PASSED"); $finish; // Finish on successful checks
    end
    initial begin #1000000; $display("TEST FAILED: Timeout"); $finish; end
endmodule
