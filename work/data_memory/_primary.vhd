library verilog;
use verilog.vl_types.all;
entity data_memory is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        Mem_Read        : in     vl_logic;
        Mem_Write       : in     vl_logic;
        address         : in     vl_logic_vector(7 downto 0);
        write_data      : in     vl_logic_vector(15 downto 0);
        read_data       : out    vl_logic_vector(15 downto 0)
    );
end data_memory;
