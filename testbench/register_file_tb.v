`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg reset;

    reg [2:0] read_reg1;
    reg [2:0] read_reg2;

    reg [2:0] write_reg;
    reg [15:0] write_data;
    reg reg_write;

    wire [15:0] read_data1;
    wire [15:0] read_data2;

    integer errors;

    register_file uut (
        .clk(clk),
        .reset(reset),
        .read_reg1(read_reg1),
        .read_reg2(read_reg2),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Check read output
    task check_read;
        input [15:0] expected1;
        input [15:0] expected2;

        begin
            #1;

            if (read_data1 !== expected1 ||
                read_data2 !== expected2) begin

                $display("FAIL: Expected R1=%h R2=%h, Got R1=%h R2=%h",
                         expected1, expected2,
                         read_data1, read_data2);

                errors = errors + 1;
            end
            else begin
                $display("PASS: Read1=%h Read2=%h",
                         read_data1, read_data2);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 0;
        read_reg1 = 0;
        read_reg2 = 0;
        write_reg = 0;
        write_data = 0;
        reg_write = 0;
        errors = 0;

        $display("================================");
        $display(" REGISTER FILE TEST STARTED");
        $display("================================");

        // Test 1: Reset
        reset = 1;
        @(posedge clk);
        #1;
        reset = 0;

        // Test 2: R0 must always be zero
        read_reg1 = 0;
        read_reg2 = 0;
        check_read(16'h0000, 16'h0000);

        // Test 3: Write 10 into R1
        @(negedge clk);
        write_reg = 1;
        write_data = 16'd10;
        reg_write = 1;

        @(posedge clk);
        #1;
        reg_write = 0;

        // Test 4: Write 20 into R2
        @(negedge clk);
        write_reg = 2;
        write_data = 16'd20;
        reg_write = 1;

        @(posedge clk);
        #1;
        reg_write = 0;

        // Test 5: Read R1 and R2
        read_reg1 = 1;
        read_reg2 = 2;
        check_read(16'd10, 16'd20);

        // Test 6: Attempt to write 100 into R0
        @(negedge clk);
        write_reg = 0;
        write_data = 16'd100;
        reg_write = 1;

        @(posedge clk);
        #1;
        reg_write = 0;

        // Test 7: Verify R0 remains zero
        read_reg1 = 0;
        read_reg2 = 1;
        check_read(16'd0, 16'd10);

        // Test 8: Overwrite R1 with 50
        @(negedge clk);
        write_reg = 1;
        write_data = 16'd50;
        reg_write = 1;

        @(posedge clk);
        #1;
        reg_write = 0;

        read_reg1 = 1;
        read_reg2 = 2;
        check_read(16'd50, 16'd20);

        // Test 9: Reset all registers again
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;
        reset = 0;

        read_reg1 = 1;
        read_reg2 = 2;
        check_read(16'd0, 16'd0);

        // Final result
        $display("================================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("================================");

        $finish;

    end

endmodule