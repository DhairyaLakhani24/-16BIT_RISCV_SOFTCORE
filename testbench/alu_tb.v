`timescale 1ns/1ps

module alu_tb;

    reg [15:0] A;
    reg [15:0] B;
    reg [3:0] ALU_Control;

    wire [15:0] Result;
    wire Zero;

    integer errors;

    alu uut (
        .A(A),
        .B(B),
        .ALU_Control(ALU_Control),
        .Result(Result),
        .Zero(Zero)
    );

    task check_result;

        input [15:0] expected;

        begin

            #10;

            if (Result !== expected) begin

                $display("FAIL: Control=%b A=%d B=%d Expected=%d Got=%d",
                         ALU_Control, A, B, expected, Result);

                errors = errors + 1;

            end

            else begin

                $display("PASS: Control=%b Result=%d",
                         ALU_Control, Result);

            end

        end

    endtask

    initial begin

        errors = 0;

        $display("================================");
        $display("       ALU TEST STARTED");
        $display("================================");

        // ADD
        A = 10;
        B = 5;
        ALU_Control = 4'b0000;
        check_result(15);

        // SUB
        A = 10;
        B = 5;
        ALU_Control = 4'b0001;
        check_result(5);

        // MUL
        A = 10;
        B = 5;
        ALU_Control = 4'b0010;
        check_result(50);

        // AND
        A = 16'h00FF;
        B = 16'h0F0F;
        ALU_Control = 4'b0011;
        check_result(16'h000F);

        // OR
        A = 16'h00F0;
        B = 16'h000F;
        ALU_Control = 4'b0100;
        check_result(16'h00FF);

        // XOR
        A = 16'h00FF;
        B = 16'h0F0F;
        ALU_Control = 4'b0101;
        check_result(16'h0FF0);

        // NOT
        A = 16'h000F;
        B = 0;
        ALU_Control = 4'b0110;
        check_result(16'hFFF0);

        // SLL
        A = 16'd5;
        B = 16'd2;
        ALU_Control = 4'b0111;
        check_result(20);

        // SRL
        A = 16'd20;
        B = 16'd2;
        ALU_Control = 4'b1000;
        check_result(5);

        // ZERO FLAG
        A = 16'd10;
        B = 16'd10;
        ALU_Control = 4'b0001;

        #10;

        if (Zero !== 1'b1) begin
            $display("FAIL: Zero flag test");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Zero flag test");
        end

        // OVERFLOW/TRUNCATION TEST
        A = 16'hFFFF;
        B = 16'h0002;
        ALU_Control = 4'b0010;
        check_result(16'hFFFE);

        $display("================================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d", errors);

        $display("================================");

        $finish;

    end

endmodule