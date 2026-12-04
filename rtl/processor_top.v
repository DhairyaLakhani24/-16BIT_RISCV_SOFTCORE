module processor_top (
    input wire clk,
    input wire reset,
    output wire [7:0] PC,
    output reg halted
);

    // =====================================
    // INTERNAL SIGNALS
    // =====================================

    wire [15:0] instruction;

    wire [3:0] opcode;
    wire [2:0] rd, rs1, rs2, funct;
    wire [5:0] immediate;
    wire [8:0] jump_immediate;

    wire valid_instruction;
    wire Valid_Instruction;

    wire instruction_valid;

    assign instruction_valid =
        valid_instruction && Valid_Instruction;

    wire [15:0] read_data1, read_data2;
    wire [15:0] immediate_extended;

    wire [15:0] alu_input_B;
    wire [15:0] alu_result;
    wire alu_zero;

    wire [3:0] ALU_Control;
    wire ALU_Src;
    wire Reg_Write;
    wire Mem_Read;
    wire Mem_Write;
    wire Mem_to_Reg;

    wire Branch;
    wire [1:0] Branch_Type;

    wire Jump;
    wire JAL;
    wire Halt;

    wire Branch_Taken;

    wire [15:0] memory_read_data;
    wire [15:0] write_back_data;

    wire [7:0] branch_address;
    wire [7:0] pc_offset;

    wire pc_write;
    wire pc_branch;

    wire [2:0] read_register1;
    wire [2:0] read_register2;

    // =====================================
    // REGISTER ADDRESS SELECTION
    // =====================================

    assign read_register1 =
        Branch ? rd : rs1;

    assign read_register2 =
        Branch ? rs1 :
        (opcode == 4'b0011) ? rd : rs2;

    // =====================================
    // PROGRAM COUNTER CONTROL
    // =====================================

    assign pc_write =
        !halted && !(Halt && instruction_valid);

    // Only a valid branch or valid jump
    // is allowed to redirect the PC.

    assign pc_branch =
        !halted &&
        instruction_valid &&
        (Jump || (Branch && Branch_Taken));

    // =====================================
    // INSTRUCTION MEMORY
    // =====================================

    instruction_memory u_instruction_memory (
        .address(PC),
        .instruction(instruction)
    );

    // =====================================
    // INSTRUCTION DECODER
    // =====================================

    instruction_decoder u_decoder (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .funct(funct),
        .immediate(immediate),
        .jump_immediate(jump_immediate),
        .valid_instruction(valid_instruction)
    );

    // =====================================
    // CONTROL UNIT
    // =====================================

    control_unit u_control_unit (
        .opcode(opcode),
        .funct(funct),

        .ALU_Control(ALU_Control),
        .ALU_Src(ALU_Src),
        .Reg_Write(Reg_Write),
        .Mem_Read(Mem_Read),
        .Mem_Write(Mem_Write),
        .Mem_to_Reg(Mem_to_Reg),

        .Branch(Branch),
        .Branch_Type(Branch_Type),

        .Jump(Jump),
        .JAL(JAL),
        .Halt(Halt),

        .Valid_Instruction(Valid_Instruction)
    );

    // =====================================
    // REGISTER FILE
    // =====================================

    register_file u_register_file (
        .clk(clk),
        .reset(reset),

        .read_reg1(read_register1),
        .read_reg2(read_register2),

        .write_reg(rd),
        .write_data(write_back_data),

        .reg_write(
            Reg_Write &&
            instruction_valid &&
            !halted
        ),

        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // =====================================
    // IMMEDIATE GENERATOR
    // =====================================

    immediate_generator u_immediate_generator (
        .immediate_in(immediate),
        .immediate_out(immediate_extended)
    );

    // =====================================
    // ALU INPUT SELECTION
    // =====================================

    assign alu_input_B =
        ALU_Src ? immediate_extended : read_data2;

    // =====================================
    // ALU
    // =====================================

    alu u_alu (
        .A(read_data1),
        .B(alu_input_B),
        .ALU_Control(ALU_Control),
        .Result(alu_result),
        .Zero(alu_zero)
    );

    // =====================================
    // DATA MEMORY
    // =====================================

    data_memory u_data_memory (
        .clk(clk),
        .reset(reset),

        .Mem_Read(
            Mem_Read &&
            instruction_valid &&
            !halted
        ),

        .Mem_Write(
            Mem_Write &&
            instruction_valid &&
            !halted
        ),

        .address(alu_result[7:0]),
        .write_data(read_data2),
        .read_data(memory_read_data)
    );

    // =====================================
    // BRANCH UNIT
    // =====================================

    branch_unit u_branch_unit (
        .A(read_data1),
        .B(read_data2),

        .Branch(
            Branch &&
            instruction_valid &&
            !halted
        ),

        .Branch_Type(Branch_Type),
        .Branch_Taken(Branch_Taken)
    );

    // =====================================
    // BRANCH / JUMP ADDRESS CALCULATION
    // =====================================

    assign pc_offset =
        Jump ? jump_immediate[7:0] :
               immediate_extended[7:0];

    assign branch_address =
        PC + 8'd1 + pc_offset;

    // =====================================
    // PROGRAM COUNTER
    // =====================================

    program_counter u_program_counter (
        .clk(clk),
        .reset(reset),
        .pc_write(pc_write),
        .pc_branch(pc_branch),
        .branch_address(branch_address),
        .pc(PC)
    );

    // =====================================
    // WRITE BACK SELECTION
    // =====================================

    assign write_back_data =
        JAL ? {8'b0, PC + 8'd1} :
        Mem_to_Reg ? memory_read_data :
                     alu_result;

    // =====================================
    // HALT CONTROL
    // =====================================

    always @(posedge clk) begin

        if (reset)
            halted <= 1'b0;

        else if (Halt && instruction_valid)
            halted <= 1'b1;

    end

endmodule