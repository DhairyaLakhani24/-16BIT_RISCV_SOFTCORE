library verilog;
use verilog.vl_types.all;
entity immediate_generator is
    port(
        immediate_in    : in     vl_logic_vector(5 downto 0);
        immediate_out   : out    vl_logic_vector(15 downto 0)
    );
end immediate_generator;
