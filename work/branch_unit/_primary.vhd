library verilog;
use verilog.vl_types.all;
entity branch_unit is
    port(
        A               : in     vl_logic_vector(15 downto 0);
        B               : in     vl_logic_vector(15 downto 0);
        Branch          : in     vl_logic;
        Branch_Type     : in     vl_logic_vector(1 downto 0);
        Branch_Taken    : out    vl_logic
    );
end branch_unit;
