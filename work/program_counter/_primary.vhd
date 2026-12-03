library verilog;
use verilog.vl_types.all;
entity program_counter is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        pc_write        : in     vl_logic;
        pc_branch       : in     vl_logic;
        branch_address  : in     vl_logic_vector(7 downto 0);
        pc              : out    vl_logic_vector(7 downto 0)
    );
end program_counter;
