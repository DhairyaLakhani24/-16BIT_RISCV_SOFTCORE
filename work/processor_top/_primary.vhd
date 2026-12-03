library verilog;
use verilog.vl_types.all;
entity processor_top is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        PC              : out    vl_logic_vector(7 downto 0);
        halted          : out    vl_logic
    );
end processor_top;
