`timescale 1ns/1ps

module branch_unit_tb;

    reg [15:0] A, B;
    reg Branch;
    reg [1:0] Branch_Type;
    wire Branch_Taken;

    integer passed, failed;

    branch_unit uut (
        .A(A),
        .B(B),
        .Branch(Branch),
        .Branch_Type(Branch_Type),
        .Branch_Taken(Branch_Taken)
    );

    task check;
        input expected;
        input [255:0] test_name;
        begin
            #2;
            if (Branch_Taken === expected) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s | Expected=%b Actual=%b",
                         test_name, expected, Branch_Taken);
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        passed = 0;
        failed = 0;

        Branch = 1;
        A = 16'd10;
        B = 16'd10;

        Branch_Type = 2'b00;
        check(1, "BEQ equal values");

        Branch_Type = 2'b01;
        check(0, "BNE equal values");

        Branch_Type = 2'b10;
        check(0, "BLT equal values");

        Branch_Type = 2'b11;
        check(0, "BGT equal values");

        A = 16'd10;
        B = 16'd20;

        Branch_Type = 2'b00;
        check(0, "BEQ unequal values");

        Branch_Type = 2'b01;
        check(1, "BNE unequal values");

        Branch_Type = 2'b10;
        check(1, "BLT smaller value");

        Branch_Type = 2'b11;
        check(0, "BGT smaller value");

        A = 16'd30;
        B = 16'd20;

        Branch_Type = 2'b10;
        check(0, "BLT greater value");

        Branch_Type = 2'b11;
        check(1, "BGT greater value");

        // Signed negative number tests
        A = 16'hFFFF; // -1
        B = 16'd1;    // +1

        Branch_Type = 2'b10;
        check(1, "BLT negative compared with positive");

        Branch_Type = 2'b11;
        check(0, "BGT negative compared with positive");

        A = 16'd1;
        B = 16'hFFFF;

        Branch_Type = 2'b10;
        check(0, "BLT positive compared with negative");

        Branch_Type = 2'b11;
        check(1, "BGT positive compared with negative");

        // Branch disabled
        Branch = 0;
        A = 16'd10;
        B = 16'd10;
        Branch_Type = 2'b00;
        check(0, "Branch disabled");

        // Zero comparison
        Branch = 1;
        A = 0;
        B = 0;

        Branch_Type = 2'b00;
        check(1, "BEQ zero values");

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