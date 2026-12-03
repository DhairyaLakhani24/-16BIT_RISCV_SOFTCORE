module program_counter (
    input wire clk,
    input wire reset,
    input wire pc_write,
    input wire pc_branch,
    input wire [7:0] branch_address,
    output reg [7:0] pc
);

    always @(posedge clk) begin

        if (reset) begin
            pc <= 8'b0;
        end

        else if (pc_write) begin

            if (pc_branch)
                pc <= branch_address;

            else
                pc <= pc + 1'b1;

        end

    end

endmodule