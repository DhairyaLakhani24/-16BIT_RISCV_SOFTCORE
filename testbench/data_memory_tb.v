`timescale 1ns/1ps

module data_memory_tb;

    reg clk;
    reg reset;
    reg Mem_Read;
    reg Mem_Write;

    reg [7:0] address;
    reg [15:0] write_data;

    wire [15:0] read_data;

    integer passed;
    integer failed;

    data_memory uut (
        .clk(clk),
        .reset(reset),
        .Mem_Read(Mem_Read),
        .Mem_Write(Mem_Write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    // Clock generation
    always #5 clk = ~clk;

    task check;
        input condition;
        input [255:0] test_name;

        begin
            if (condition) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        Mem_Read = 0;
        Mem_Write = 0;
        address = 0;
        write_data = 0;

        passed = 0;
        failed = 0;

        // Reset memory
        #10;
        reset = 0;

        // Test 1: Write data to address 10
        address = 8'd10;
        write_data = 16'h1234;
        Mem_Write = 1;

        @(posedge clk);
        #1;
        Mem_Write = 0;

        check(uut.memory[10] == 16'h1234,
              "Write data to address 10");

        // Test 2: Read data from address 10
        Mem_Read = 1;
        #2;

        check(read_data == 16'h1234,
              "Read data from address 10");

        // Test 3: Write another value
        address = 8'd20;
        write_data = 16'hABCD;
        Mem_Write = 1;

        @(posedge clk);
        #1;
        Mem_Write = 0;

        check(uut.memory[20] == 16'hABCD,
              "Write data to address 20");

        // Test 4: Read second address
        address = 8'd20;
        Mem_Read = 1;
        #2;

        check(read_data == 16'hABCD,
              "Read data from address 20");

        // Test 5: Check first address remains unchanged
        address = 8'd10;
        #2;

        check(read_data == 16'h1234,
              "First address data preserved");

        // Test 6: Read disabled
        Mem_Read = 0;
        #2;

        check(read_data == 16'h0000,
              "Read disabled output is zero");

        // Test 7: Write disabled
        address = 8'd30;
        write_data = 16'hFFFF;
        Mem_Write = 0;

        @(posedge clk);
        #1;

        check(uut.memory[30] == 16'h0000,
              "Write disabled");

        // Test 8: Write zero
        address = 8'd40;
        write_data = 16'h0000;
        Mem_Write = 1;

        @(posedge clk);
        #1;
        Mem_Write = 0;

        check(uut.memory[40] == 16'h0000,
              "Write zero to memory");

        // Test 9: Test maximum address
        address = 8'd255;
        write_data = 16'hBEEF;
        Mem_Write = 1;

        @(posedge clk);
        #1;
        Mem_Write = 0;

        check(uut.memory[255] == 16'hBEEF,
              "Write to maximum address");

        // Test 10: Read maximum address
        Mem_Read = 1;
        #2;

        check(read_data == 16'hBEEF,
              "Read maximum address");

        // Test 11: Reset memory again
        Mem_Read = 0;
        reset = 1;

        @(posedge clk);
        #1;

        reset = 0;
        Mem_Read = 1;

        address = 8'd10;
        #2;

        check(read_data == 16'h0000,
              "Reset clears previous memory data");

        // Final results
        $display("--------------------------------");
        $display("Total Passed: %0d", passed);
        $display("Total Failed: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule