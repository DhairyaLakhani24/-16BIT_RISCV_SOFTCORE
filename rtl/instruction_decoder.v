module instruction_decoder (
    input wire [15:0] instruction,

    output wire [3:0] opcode,
    output wire [2:0] rd,
    output wire [2:0] rs1,
    output wire [2:0] rs2,
    output wire [2:0] funct,
    output wire [5:0] immediate,
    output wire [8:0] jump_immediate,

    output reg valid_instruction
);

    // =====================================
    // INSTRUCTION FIELD EXTRACTION
    // =====================================

    assign opcode = instruction[15:12];

    assign rd     = instruction[11:9];
    assign rs1    = instruction[8:6];
    assign rs2    = instruction[5:3];

    assign funct  = instruction[2:0];

    assign immediate = instruction[5:0];

    assign jump_immediate =
        (opcode == 4'b1000) ?
        instruction[11:3] :
        instruction[8:0];

    // =====================================
    // INSTRUCTION VALIDITY CHECKING
    // =====================================

    always @(*) begin

        valid_instruction = 1'b0;

        case (opcode)

            // R-Type instructions
            4'b0000:
                valid_instruction = 1'b1;

            // I-Type instructions
            4'b0001:
                valid_instruction = 1'b1;

            4'b0010:
                valid_instruction = 1'b1;

            4'b0011:
                valid_instruction = 1'b1;

            // Branch instructions
            4'b0100:
                valid_instruction = 1'b1;

            4'b0101:
                valid_instruction = 1'b1;

            4'b0110:
                valid_instruction = 1'b1;

            4'b0111:
                valid_instruction = 1'b1;

            // JUMP: lower 3 bits must be zero
            4'b1000: begin
                valid_instruction =
                    (instruction[2:0] == 3'b000);
            end

            // JAL
            4'b1001:
                valid_instruction = 1'b1;

            // SRL: lower 3 bits must be zero
            4'b1010: begin
                valid_instruction =
                    (instruction[2:0] == 3'b000);
            end

            // HALT: lower 12 bits must be zero
            4'b1111: begin
                valid_instruction =
                    (instruction[11:0] == 12'b0);
            end

            // All other opcodes are invalid
            default:
                valid_instruction = 1'b0;

        endcase

    end

endmodule