module branch_unit (
    input wire [15:0] A,
    input wire [15:0] B,
    input wire Branch,
    input wire [1:0] Branch_Type,
    output reg Branch_Taken
);

    always @(*) begin
        Branch_Taken = 1'b0;

        if (Branch) begin
            case (Branch_Type)

                2'b00: Branch_Taken = (A == B); // BEQ
                2'b01: Branch_Taken = (A != B); // BNE
                2'b10: Branch_Taken = ($signed(A) < $signed(B)); // BLT
                2'b11: Branch_Taken = ($signed(A) > $signed(B)); // BGT

                default: Branch_Taken = 1'b0;

            endcase
        end
    end

endmodule