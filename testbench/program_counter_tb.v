`timescale 1ns/1ps

module program_counter_tb;

    reg clk;
    reg reset;
    reg pc_write;
    reg pc_branch;
    reg [7:0] branch_address;

    wire [7:0] pc;

    integer errors;

    program_counter uut (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .pc_branch(pc_branch),
        .branch_address(branch_address),
        .pc(pc)
    );

    always #5 clk = ~clk;

    task check_pc;
        input [7:0] expected;

        begin
            #1;

            if (pc !== expected) begin
                $display("FAIL: Expected=%h Got=%h",
                         expected, pc);
                errors = errors + 1;
            end
            else begin
                $display("PASS: PC=%h", pc);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 0;
        pc_write = 0;
        pc_branch = 0;
        branch_address = 0;
        errors = 0;

        $display("==============================");
        $display(" PROGRAM COUNTER TEST STARTED");
        $display("==============================");

        // Test 1: Reset PC
        reset = 1;
        @(posedge clk);
        #1;
        reset = 0;
        check_pc(8'd0);

        // Test 2: Increment PC
        @(negedge clk);
        pc_write = 1;

        @(posedge clk);
        #1;
        check_pc(8'd1);

        // Test 3: Increment again
        @(posedge clk);
        #1;
        check_pc(8'd2);

        // Test 4: Hold PC
        @(negedge clk);
        pc_write = 0;

        @(posedge clk);
        #1;
        check_pc(8'd2);

        // Test 5: Branch to address 20
        @(negedge clk);
        pc_write = 1;
        pc_branch = 1;
        branch_address = 8'd20;

        @(posedge clk);
        #1;
        check_pc(8'd20);

        // Test 6: Increment after branch
        @(negedge clk);
        pc_branch = 0;

        @(posedge clk);
        #1;
        check_pc(8'd21);

        // Test 7: Jump to address 100
        @(negedge clk);
        pc_branch = 1;
        branch_address = 8'd100;

        @(posedge clk);
        #1;
        check_pc(8'd100);

        // Test 8: PC overflow
        @(negedge clk);
        branch_address = 8'd255;

        @(posedge clk);
        #1;
        check_pc(8'd255);

        @(negedge clk);
        pc_branch = 0;

        @(posedge clk);
        #1;
        check_pc(8'd0);

        // Final result
        $display("==============================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("==============================");

        $finish;

    end

endmodule