module register_file (
    input wire clk,
    input wire reset,

    // Read ports
    input wire [2:0] read_reg1,
    input wire [2:0] read_reg2,

    // Write port
    input wire [2:0] write_reg,
    input wire [15:0] write_data,
    input wire reg_write,

    // Outputs
    output wire [15:0] read_data1,
    output wire [15:0] read_data2
);

    // Eight 16-bit registers
    reg [15:0] registers [0:7];

    integer i;

    // Synchronous reset and write
    always @(posedge clk) begin

        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 16'b0;
        end

        else if (reg_write && (write_reg != 3'b000)) begin
            registers[write_reg] <= write_data;
        end

    end

    // Two asynchronous read ports
    assign read_data1 = (read_reg1 == 3'b000) ?
                        16'b0 : registers[read_reg1];

    assign read_data2 = (read_reg2 == 3'b000) ?
                        16'b0 : registers[read_reg2];

endmodule