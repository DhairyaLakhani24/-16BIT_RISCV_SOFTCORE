`timescale 1ns/1ps

module processor_tb;

    reg clk;
    reg reset;

    wire [7:0] PC;
    wire halted;

    integer passed;
    integer failed;
    integer i;

    processor_top uut (
        .clk(clk),
        .reset(reset),
        .PC(PC),
        .halted(halted)
    );

    always #5 clk = ~clk;

    // =====================================
    // TEST CHECK TASK
    // =====================================

    task check;
        input condition;
        input [255:0] test_name;

        begin
            if (condition === 1'b1) begin
                $display("PASS: %0s", test_name);
                passed = passed + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                failed = failed + 1;
            end
        end
    endtask

    // =====================================
    // RESET PROCESSOR
    // =====================================

    task processor_reset;
        begin
            reset = 1;
            @(posedge clk);
            #1;
            reset = 0;
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        passed = 0;
        failed = 0;

        // =====================================
        // TEST 1: MAIN INSTRUCTION TEST
        // =====================================

        $display("");
        $display("================================");
        $display("TEST 1: MAIN INSTRUCTION TEST");
        $display("================================");

        // Arithmetic initialization
        uut.u_instruction_memory.memory[0]  = 16'h120C; // ADDI R1,R0,12
        uut.u_instruction_memory.memory[1]  = 16'h1403; // ADDI R2,R0,3

        // ADD
        uut.u_instruction_memory.memory[2]  = 16'h0650;
        uut.u_instruction_memory.memory[3]  = 16'h3600;

        // SUB
        uut.u_instruction_memory.memory[4]  = 16'h0651;
        uut.u_instruction_memory.memory[5]  = 16'h3601;

        // MUL
        uut.u_instruction_memory.memory[6]  = 16'h0652;
        uut.u_instruction_memory.memory[7]  = 16'h3602;

        // AND
        uut.u_instruction_memory.memory[8]  = 16'h0653;
        uut.u_instruction_memory.memory[9]  = 16'h3603;

        // OR
        uut.u_instruction_memory.memory[10] = 16'h0654;
        uut.u_instruction_memory.memory[11] = 16'h3604;

        // XOR
        uut.u_instruction_memory.memory[12] = 16'h0655;
        uut.u_instruction_memory.memory[13] = 16'h3605;

        // NOT
        uut.u_instruction_memory.memory[14] = 16'h0646;
        uut.u_instruction_memory.memory[15] = 16'h3606;

        // SLL
        uut.u_instruction_memory.memory[16] = 16'h0657;
        uut.u_instruction_memory.memory[17] = 16'h3607;

        // SRL
        uut.u_instruction_memory.memory[18] = 16'hA650;
        uut.u_instruction_memory.memory[19] = 16'h3608;

        // LOAD
        uut.u_instruction_memory.memory[20] = 16'h2800;
        uut.u_instruction_memory.memory[21] = 16'h3809;

        // BEQ true
        uut.u_instruction_memory.memory[22] = 16'h1205;
        uut.u_instruction_memory.memory[23] = 16'h1405;
        uut.u_instruction_memory.memory[24] = 16'h4281;
        uut.u_instruction_memory.memory[25] = 16'h320A;

        // BNE false
        uut.u_instruction_memory.memory[26] = 16'h5281;
        uut.u_instruction_memory.memory[27] = 16'h320B;

        // BNE true
        uut.u_instruction_memory.memory[28] = 16'h1406;
        uut.u_instruction_memory.memory[29] = 16'h5281;
        uut.u_instruction_memory.memory[30] = 16'h320C;

        // BLT true
        uut.u_instruction_memory.memory[31] = 16'h6281;
        uut.u_instruction_memory.memory[32] = 16'h320D;

        // BGT false
        uut.u_instruction_memory.memory[33] = 16'h7281;
        uut.u_instruction_memory.memory[34] = 16'h320E;

        // BGT true
        uut.u_instruction_memory.memory[35] = 16'h1207;
        uut.u_instruction_memory.memory[36] = 16'h7281;
        uut.u_instruction_memory.memory[37] = 16'h320F;

        // JUMP forward
        uut.u_instruction_memory.memory[38] = 16'h8010;
        uut.u_instruction_memory.memory[39] = 16'h3210;
        uut.u_instruction_memory.memory[40] = 16'h3210;

        // Invalid instruction
        uut.u_instruction_memory.memory[41] = 16'hB200;

        // STORE after invalid instruction
        uut.u_instruction_memory.memory[42] = 16'h3212;

        // JAL
        uut.u_instruction_memory.memory[43] = 16'h9C01;
        uut.u_instruction_memory.memory[44] = 16'h3C10;
        uut.u_instruction_memory.memory[45] = 16'h3C11;

        // R0 protection
        uut.u_instruction_memory.memory[46] = 16'h1009;
        uut.u_instruction_memory.memory[47] = 16'h1201;
        uut.u_instruction_memory.memory[48] = 16'h3213;

        // HALT
        uut.u_instruction_memory.memory[49] = 16'hF000;

        processor_reset;

        repeat (55) @(posedge clk);
        #2;

        // =====================================
        // ARITHMETIC RESULTS
        // =====================================

        check(uut.u_data_memory.memory[0] == 16'd15,
              "ADD");

        check(uut.u_data_memory.memory[1] == 16'd9,
              "SUB");

        check(uut.u_data_memory.memory[2] == 16'd36,
              "MUL");

        check(uut.u_data_memory.memory[3] == 16'd0,
              "AND");

        check(uut.u_data_memory.memory[4] == 16'd15,
              "OR");

        check(uut.u_data_memory.memory[5] == 16'd15,
              "XOR");

        check(uut.u_data_memory.memory[6] == 16'hFFF3,
              "NOT");

        check(uut.u_data_memory.memory[7] == 16'd96,
              "SLL");

        check(uut.u_data_memory.memory[8] == 16'd1,
              "SRL");

        // =====================================
        // LOAD AND STORE
        // =====================================

        check(uut.u_data_memory.memory[9] == 16'd15,
              "LOAD");

        // =====================================
        // BRANCH RESULTS
        // =====================================

        check(uut.u_data_memory.memory[10] == 16'd0,
              "BEQ skipped instruction");

        check(uut.u_data_memory.memory[11] == 16'd5,
              "BNE false executed next instruction");

        check(uut.u_data_memory.memory[12] == 16'd0,
              "BNE true skipped instruction");

        check(uut.u_data_memory.memory[13] == 16'd0,
              "BLT true skipped instruction");

        check(uut.u_data_memory.memory[14] == 16'd5,
              "BGT false executed next instruction");

        check(uut.u_data_memory.memory[15] == 16'd0,
              "BGT true skipped instruction");

        // =====================================
        // JUMP AND INVALID INSTRUCTION
        // =====================================

        check(uut.u_data_memory.memory[16] == 16'd0,
              "JUMP skipped instructions");

        check(uut.u_data_memory.memory[18] == 16'd7,
              "Invalid instruction did not stop execution");

        // =====================================
        // JAL AND R0
        // =====================================

        check(uut.u_data_memory.memory[17] == 16'd44,
              "JAL return address");

        check(uut.u_data_memory.memory[19] == 16'd1,
              "R0 remains zero");

        check(halted == 1'b1,
              "HALT execution");

        check(PC == 8'd49,
              "PC held at HALT");

        // =====================================
        // TEST 2: SIGNED COMPARISON
        // =====================================

        $display("");
        $display("================================");
        $display("TEST 2: SIGNED COMPARISON");
        $display("================================");

        uut.u_instruction_memory.memory[0] = 16'h123F; // ADDI R1,R0,-1
        uut.u_instruction_memory.memory[1] = 16'h1401; // ADDI R2,R0,1
        uut.u_instruction_memory.memory[2] = 16'h6281; // BLT R1,R2,+1
        uut.u_instruction_memory.memory[3] = 16'h3214; // Skipped
        uut.u_instruction_memory.memory[4] = 16'h7281; // BGT R1,R2,+1
        uut.u_instruction_memory.memory[5] = 16'h3215; // Executed
        uut.u_instruction_memory.memory[6] = 16'hF000; // HALT

        processor_reset;

        repeat (10) @(posedge clk);
        #2;

        check(uut.u_data_memory.memory[20] == 16'd0,
              "Signed BLT negative versus positive");

        check(uut.u_data_memory.memory[21] == 16'hFFFF,
              "Signed BGT negative versus positive");

        check(halted == 1'b1,
              "Signed comparison program halted");

        // =====================================
        // TEST 3: NEGATIVE BRANCH OFFSET
        // =====================================

        $display("");
        $display("================================");
        $display("TEST 3: NEGATIVE BRANCH OFFSET");
        $display("================================");

        uut.u_instruction_memory.memory[0] = 16'h1200; // R1=0
        uut.u_instruction_memory.memory[1] = 16'h1403; // R2=3
        uut.u_instruction_memory.memory[2] = 16'h1241; // R1=R1+1
        uut.u_instruction_memory.memory[3] = 16'h62BE; // BLT R1,R2,-2
        uut.u_instruction_memory.memory[4] = 16'h3216; // STORE R1,[22]
        uut.u_instruction_memory.memory[5] = 16'hF000; // HALT

        processor_reset;

        repeat (15) @(posedge clk);
        #2;

        check(uut.u_data_memory.memory[22] == 16'd3,
              "Negative branch offset loop");

        check(halted == 1'b1,
              "Negative branch program halted");

        // =====================================
        // TEST 4: NEGATIVE JUMP OFFSET
        // =====================================

        $display("");
        $display("================================");
        $display("TEST 4: NEGATIVE JUMP OFFSET");
        $display("================================");

        uut.u_instruction_memory.memory[0] = 16'h8010; // JUMP +2
        uut.u_instruction_memory.memory[1] = 16'h3217; // Skipped
        uut.u_instruction_memory.memory[2] = 16'hF000; // HALT
        uut.u_instruction_memory.memory[3] = 16'h8FF0; // JUMP -2

        processor_reset;

        repeat (8) @(posedge clk);
        #2;

        check(halted == 1'b1,
              "Negative jump reached HALT");

        check(PC == 8'd2,
              "Negative jump target address");

        check(uut.u_data_memory.memory[23] == 16'd0,
              "Negative jump skipped instruction");

                // =====================================
        // TEST 5: MALFORMED INSTRUCTION CHECKS
        // =====================================

        $display("");
        $display("================================");
        $display("TEST 5: MALFORMED INSTRUCTIONS");
        $display("================================");

        // Initialize test program

        uut.u_instruction_memory.memory[0] = 16'h1205; // ADDI R1,R0,5
        uut.u_instruction_memory.memory[1] = 16'h1402; // ADDI R2,R0,2
        uut.u_instruction_memory.memory[2] = 16'h1609; // ADDI R3,R0,9

        uut.u_instruction_memory.memory[3] = 16'hA651; // Invalid SRL
        uut.u_instruction_memory.memory[4] = 16'h3618; // STORE R3,[24]

        uut.u_instruction_memory.memory[5] = 16'h8011; // Invalid JUMP
        uut.u_instruction_memory.memory[6] = 16'h3219; // STORE R1,[25]

        uut.u_instruction_memory.memory[7] = 16'hF001; // Invalid HALT
        uut.u_instruction_memory.memory[8] = 16'h321A; // STORE R1,[26]

        uut.u_instruction_memory.memory[9] = 16'hF000; // Valid HALT

        processor_reset;

        repeat (11) begin
            @(posedge clk);
            #1;

          $display(
            "PC=%0d | Instruction=%h | DecoderValid=%b | ControlValid=%b | EffectiveValid=%b | RegWrite=%b | MemWrite=%b | Halt=%b",
            PC,
            uut.instruction,
            uut.valid_instruction,
            uut.Valid_Instruction,
            (uut.valid_instruction && uut.Valid_Instruction),
            uut.Reg_Write,
            uut.Mem_Write,
            halted
        );
        end

        #2;
        check(uut.u_register_file.registers[3] == 16'd9,
              "Malformed SRL did not modify register");

        check(uut.u_data_memory.memory[24] == 16'd9,
              "Execution continued after malformed SRL");

        check(uut.u_data_memory.memory[25] == 16'd5,
              "Malformed JUMP did not change PC");

        check(uut.u_data_memory.memory[26] == 16'd5,
              "Malformed HALT did not stop execution");

        check(halted == 1'b1,
              "Valid HALT executed after malformed instructions");

        check(PC == 8'd9,
              "PC held at valid HALT");

        // =====================================
        // FINAL RESULTS
        // =====================================

        $display("");
        $display("================================");
        $display("COMPREHENSIVE VERIFICATION");
        $display("================================");

        $display("Total Passed: %0d", passed);
        $display("Total Failed: %0d", failed);

        if (failed == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $display("================================");

        $finish;

    end

endmodule