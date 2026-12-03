library verilog;
use verilog.vl_types.all;
entity alu is
    port(
        A               : in     vl_logic_vector(15 downto 0);
        B               : in     vl_logic_vector(15 downto 0);
        ALU_Control     : in     vl_logic_vector(3 downto 0);
        Result          : out    vl_logic_vector(15 downto 0);
        Zero            : out    vl_logic
    );
end alu;
