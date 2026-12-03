module immediate_generator (
    input wire [5:0] immediate_in,
    output wire [15:0] immediate_out
);

    // Sign extension from 6 bits to 16 bits
    assign immediate_out = {{10{immediate_in[5]}}, immediate_in};

endmodule