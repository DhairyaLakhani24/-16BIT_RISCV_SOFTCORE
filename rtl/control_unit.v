module control_unit (
    input wire [3:0] opcode,
    input wire [2:0] funct,

    output reg [3:0] ALU_Control,
    output reg ALU_Src,
    output reg Reg_Write,
    output reg Mem_Read,
    output reg Mem_Write,
    output reg Mem_to_Reg,

    output reg Branch,
    output reg [1:0] Branch_Type,

    output reg Jump,
    output reg JAL,
    output reg Halt,

    output reg Valid_Instruction
);

always @(*) begin

    // Default values
    ALU_Control = 4'b0000;
    ALU_Src = 1'b0;
    Reg_Write = 1'b0;
    Mem_Read = 1'b0;
    Mem_Write = 1'b0;
    Mem_to_Reg = 1'b0;

    Branch = 1'b0;
    Branch_Type = 2'b00;

    Jump = 1'b0;
    JAL = 1'b0;
    Halt = 1'b0;

    Valid_Instruction = 1'b0;

    case (opcode)

        // R-Type Instructions
        4'b0000: begin
            Valid_Instruction = 1'b1;
            Reg_Write = 1'b1;

            case (funct)
                3'b000: ALU_Control = 4'b0000; // ADD
                3'b001: ALU_Control = 4'b0001; // SUB
                3'b010: ALU_Control = 4'b0010; // MUL
                3'b011: ALU_Control = 4'b0011; // AND
                3'b100: ALU_Control = 4'b0100; // OR
                3'b101: ALU_Control = 4'b0101; // XOR
                3'b110: ALU_Control = 4'b0110; // NOT
                3'b111: ALU_Control = 4'b0111; // SLL
            endcase
        end

        // ADDI
        4'b0001: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0000;
            ALU_Src = 1'b1;
            Reg_Write = 1'b1;
        end

        // LOAD
        4'b0010: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0000;
            ALU_Src = 1'b1;
            Reg_Write = 1'b1;
            Mem_Read = 1'b1;
            Mem_to_Reg = 1'b1;
        end

        // STORE
        4'b0011: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0000;
            ALU_Src = 1'b1;
            Mem_Write = 1'b1;
        end

        // BEQ
        4'b0100: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0001;
            Branch = 1'b1;
            Branch_Type = 2'b00;
        end

        // BNE
        4'b0101: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0001;
            Branch = 1'b1;
            Branch_Type = 2'b01;
        end

        // BLT
        4'b0110: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0001;
            Branch = 1'b1;
            Branch_Type = 2'b10;
        end

        // BGT
        4'b0111: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b0001;
            Branch = 1'b1;
            Branch_Type = 2'b11;
        end

        // JUMP
        4'b1000: begin
            Valid_Instruction = 1'b1;
            Jump = 1'b1;
        end

        // JAL
        4'b1001: begin
            Valid_Instruction = 1'b1;
            Jump = 1'b1;
            JAL = 1'b1;
            Reg_Write = 1'b1;
        end

        // SRL - Separate opcode
        4'b1010: begin
            Valid_Instruction = 1'b1;
            ALU_Control = 4'b1000;
            Reg_Write = 1'b1;
        end

        // HALT
        4'b1111: begin
            Valid_Instruction = 1'b1;
            Halt = 1'b1;
        end

        // Invalid instruction
        default: begin
            Valid_Instruction = 1'b0;
        end

    endcase

end

endmodule