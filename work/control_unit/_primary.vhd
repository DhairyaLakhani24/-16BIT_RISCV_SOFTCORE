library verilog;
use verilog.vl_types.all;
entity control_unit is
    port(
        opcode          : in     vl_logic_vector(3 downto 0);
        funct           : in     vl_logic_vector(2 downto 0);
        ALU_Control     : out    vl_logic_vector(3 downto 0);
        ALU_Src         : out    vl_logic;
        Reg_Write       : out    vl_logic;
        Mem_Read        : out    vl_logic;
        Mem_Write       : out    vl_logic;
        Mem_to_Reg      : out    vl_logic;
        Branch          : out    vl_logic;
        Branch_Type     : out    vl_logic_vector(1 downto 0);
        Jump            : out    vl_logic;
        JAL             : out    vl_logic;
        Halt            : out    vl_logic;
        Valid_Instruction: out    vl_logic
    );
end control_unit;
