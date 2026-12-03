`timescale 1ns/1ps

module decoder_tb;

    reg [15:0] instruction;

    wire [3:0] opcode;
    wire [2:0] rd;
    wire [2:0] rs1;
    wire [2:0] rs2;
    wire [2:0] funct;

    wire [5:0] immediate;
    wire [8:0] jump_immediate;

    wire valid_instruction;

    integer errors;

    instruction_decoder uut (
        .instruction(instruction),

        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct(funct),

        .immediate(immediate),
        .jump_immediate(jump_immediate),

        .valid_instruction(valid_instruction)
    );

    task check_valid;
        input [15:0] test_instruction;
        input expected_valid;

        begin
            instruction = test_instruction;
            #10;

            if (valid_instruction !== expected_valid) begin

                $display("FAIL: Instruction=%h Expected Valid=%b Got=%b",
                         test_instruction,
                         expected_valid,
                         valid_instruction);

                errors = errors + 1;

            end
            else begin

                $display("PASS: Instruction=%h Valid=%b",
                         test_instruction,
                         valid_instruction);

            end
        end
    endtask

    initial begin

        errors = 0;
        instruction = 0;

        $display("==============================");
        $display(" INSTRUCTION DECODER TEST");
        $display("==============================");

        // Test 1: R-Type ADD
        instruction = 16'b0000_001_010_011_000;
        #10;

        if (opcode == 4'b0000 &&
            rd == 3'b001 &&
            rs1 == 3'b010 &&
            rs2 == 3'b011 &&
            funct == 3'b000 &&
            valid_instruction == 1'b1)
            $display("PASS: R-Type ADD field extraction");
        else begin
            $display("FAIL: R-Type ADD field extraction");
            errors = errors + 1;
        end

        // Test 2: R-Type SUB
        instruction = 16'b0000_001_010_011_001;
        #10;

        if (funct == 3'b001 && valid_instruction)
            $display("PASS: SUB function extraction");
        else begin
            $display("FAIL: SUB function extraction");
            errors = errors + 1;
        end

        // Test 3: ADDI immediate extraction
        instruction = 16'b0001_001_010_000101;
        #10;

        if (opcode == 4'b0001 &&
            rd == 3'b001 &&
            rs1 == 3'b010 &&
            immediate == 6'b000101 &&
            valid_instruction)
            $display("PASS: ADDI field extraction");
        else begin
            $display("FAIL: ADDI field extraction");
            errors = errors + 1;
        end

        // Test 4: LOAD
        check_valid(16'b0010_001_010_000101, 1'b1);

        // Test 5: STORE
        check_valid(16'b0011_001_010_000101, 1'b1);

        // Test 6: BEQ
        check_valid(16'b0100_001_010_000101, 1'b1);

        // Test 7: JUMP
        instruction = 16'b1000_000001010_000;
        #10;

        if (opcode == 4'b1000 &&
            jump_immediate == 9'b000001010 &&
            valid_instruction)
            $display("PASS: JUMP field extraction");
        else begin
            $display("FAIL: JUMP field extraction");
            errors = errors + 1;
        end

        // Test 8: SRL
        check_valid(16'b1010_001_010_011_000, 1'b1);

        // Test 9: HALT
        check_valid(16'b1111_0000_0000_0000, 1'b1);

        // Test 10: Invalid opcode
        check_valid(16'b1011_0000_0000_0000, 1'b0);

        $display("==============================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("==============================");

        $finish;

    end

endmodule