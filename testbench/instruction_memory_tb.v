`timescale 1ns/1ps

module instruction_memory_tb;

    reg [7:0] address;
    wire [15:0] instruction;

    integer errors;

    instruction_memory uut (
        .address(address),
        .instruction(instruction)
    );

    task check_instruction;
        input [7:0] test_address;
        input [15:0] expected;

        begin
            address = test_address;
            #10;

            if (instruction !== expected) begin
                $display("FAIL: Address=%h Expected=%h Got=%h",
                         test_address, expected, instruction);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Address=%h Instruction=%h",
                         test_address, instruction);
            end
        end
    endtask

    initial begin

        errors = 0;
        address = 0;

        $display("==============================");
        $display(" INSTRUCTION MEMORY TEST");
        $display("==============================");

        // Test 1-4: Read initialized instructions
        check_instruction(8'd0, 16'h0123);
        check_instruction(8'd1, 16'h4567);
        check_instruction(8'd2, 16'h89AB);
        check_instruction(8'd3, 16'hCDEF);

        // Test 5: Read an empty location
        check_instruction(8'd4, 16'h0000);

        // Test 6: Read another empty location
        check_instruction(8'd100, 16'h0000);

        // Test 7: Read maximum memory address
        check_instruction(8'd255, 16'h0000);

        $display("==============================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("==============================");

        $finish;

    end

endmodule