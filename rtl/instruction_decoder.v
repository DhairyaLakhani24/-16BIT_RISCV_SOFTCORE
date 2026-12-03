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

    // Extract instruction fields
    assign opcode = instruction[15:12];

    assign rd     = instruction[11:9];
    assign rs1    = instruction[8:6];
    assign rs2    = instruction[5:3];

    assign funct  = instruction[2:0];

    // Immediate fields
    assign immediate = instruction[5:0];

    assign jump_immediate = (opcode == 4'b1000) ?
                        instruction[11:3] :
                        instruction[8:0];
    // Instruction validity checking
    always @(*) begin

        valid_instruction = 1'b0;

        case (opcode)

            4'b0000: valid_instruction = 1'b1; // R-Type

            4'b0001: valid_instruction = 1'b1; // ADDI
            4'b0010: valid_instruction = 1'b1; // LOAD
            4'b0011: valid_instruction = 1'b1; // STORE

            4'b0100: valid_instruction = 1'b1; // BEQ
            4'b0101: valid_instruction = 1'b1; // BNE
            4'b0110: valid_instruction = 1'b1; // BLT
            4'b0111: valid_instruction = 1'b1; // BGT

            4'b1000: valid_instruction = 1'b1; // JUMP
            4'b1001: valid_instruction = 1'b1; // JAL

            4'b1010: valid_instruction = 1'b1; // SRL

            4'b1111: valid_instruction = 1'b1; // HALT

            default: valid_instruction = 1'b0;

        endcase

    end

endmodule