library verilog;
use verilog.vl_types.all;
entity instruction_decoder is
    port(
        instruction     : in     vl_logic_vector(15 downto 0);
        opcode          : out    vl_logic_vector(3 downto 0);
        rd              : out    vl_logic_vector(2 downto 0);
        rs1             : out    vl_logic_vector(2 downto 0);
        rs2             : out    vl_logic_vector(2 downto 0);
        funct           : out    vl_logic_vector(2 downto 0);
        immediate       : out    vl_logic_vector(5 downto 0);
        jump_immediate  : out    vl_logic_vector(8 downto 0);
        valid_instruction: out    vl_logic
    );
end instruction_decoder;
