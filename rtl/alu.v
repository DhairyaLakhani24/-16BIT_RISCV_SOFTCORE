module alu (
    input  wire [15:0] A,
    input  wire [15:0] B,
    input  wire [3:0]  ALU_Control,

    output reg  [15:0] Result,
    output wire        Zero
);

    always @(*) begin

        case (ALU_Control)

            // ADD
            4'b0000:
                Result = A + B;

            // SUB
            4'b0001:
                Result = A - B;

            // MUL - Lower 16 bits
            4'b0010:
                Result = A * B;

            // AND
            4'b0011:
                Result = A & B;

            // OR
            4'b0100:
                Result = A | B;

            // XOR
            4'b0101:
                Result = A ^ B;

            // NOT
            4'b0110:
                Result = ~A;

            // Shift Left Logical
            4'b0111:
                Result = A << B[3:0];

            // Shift Right Logical
            4'b1000:
                Result = A >> B[3:0];

            // Default
            default:
                Result = 16'b0;

        endcase

    end

    assign Zero = (Result == 16'b0);

endmodule