module data_memory (
    input wire clk,
    input wire reset,
    input wire Mem_Read,
    input wire Mem_Write,
    input wire [7:0] address,
    input wire [15:0] write_data,
    output reg [15:0] read_data
);

    reg [15:0] memory [0:255];
    integer i;

    // Initialize memory on reset
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 256; i = i + 1)
                memory[i] <= 16'b0;
        end
        else if (Mem_Write) begin
            memory[address] <= write_data;
        end
    end

    // Asynchronous read
    always @(*) begin
        if (Mem_Read)
            read_data = memory[address];
        else
            read_data = 16'b0;
    end

endmodule