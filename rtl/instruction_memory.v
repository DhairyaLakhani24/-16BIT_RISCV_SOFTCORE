module instruction_memory (
    input wire [7:0] address,
    output wire [15:0] instruction
);

    // 256 locations, each storing a 16-bit instruction
    reg [15:0] memory [0:255];

    integer i;

    // Initialize memory and load program
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 16'h0000;

        $readmemh("programs/test_program.mem", memory);
    end

    // Asynchronous instruction read
    assign instruction = memory[address];

endmodule