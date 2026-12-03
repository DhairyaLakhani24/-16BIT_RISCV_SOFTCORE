`timescale 1ns/1ps

module immediate_generator_tb;

    reg [5:0] immediate_in;
    wire [15:0] immediate_out;

    integer errors;

    immediate_generator uut (
        .immediate_in(immediate_in),
        .immediate_out(immediate_out)
    );

    task check_result;
        input [5:0] input_value;
        input [15:0] expected_value;

        begin
            immediate_in = input_value;
            #10;

            if (immediate_out !== expected_value) begin
                $display("FAIL: Input=%b Expected=%h Got=%h",
                         input_value, expected_value, immediate_out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Input=%b Output=%h",
                         input_value, immediate_out);
            end
        end
    endtask

    initial begin

        errors = 0;

        $display("==============================");
        $display(" IMMEDIATE GENERATOR TEST");
        $display("==============================");

        check_result(6'b000000, 16'h0000);
        check_result(6'b000001, 16'h0001);
        check_result(6'b000101, 16'h0005);
        check_result(6'b011111, 16'h001F);
        check_result(6'b111111, 16'hFFFF);
        check_result(6'b111110, 16'hFFFE);
        check_result(6'b100000, 16'hFFE0);
        check_result(6'b100001, 16'hFFE1);

        $display("==============================");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("==============================");

        $finish;

    end

endmodule