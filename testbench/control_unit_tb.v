`timescale 1ns/1ps

module control_unit_tb;

reg [3:0] opcode;
reg [2:0] funct;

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
wire Valid_Instruction;

integer passed;
integer failed;

control_unit uut (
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

task check;
    input condition;
    input [255:0] test_name;
    begin
        if (condition) begin
            $display("PASS: %0s", test_name);
            passed = passed + 1;
        end
        else begin
            $display("FAIL: %0s", test_name);
            failed = failed + 1;
        end
    end
endtask

initial begin

    passed = 0;
    failed = 0;
    opcode = 0;
    funct = 0;

    // R-Type tests
    opcode = 4'b0000;

    funct = 3'b000; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0000,
          "ADD control");

    funct = 3'b001; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0001,
          "SUB control");

    funct = 3'b010; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0010,
          "MUL control");

    funct = 3'b011; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0011,
          "AND control");

    funct = 3'b100; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0100,
          "OR control");

    funct = 3'b101; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0101,
          "XOR control");

    funct = 3'b110; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0110,
          "NOT control");

    funct = 3'b111; #10;
    check(Valid_Instruction && Reg_Write && ALU_Control == 4'b0111,
          "SLL control");

    // ADDI
    opcode = 4'b0001; #10;
    check(Valid_Instruction && ALU_Src && Reg_Write &&
          ALU_Control == 4'b0000,
          "ADDI control");

    // LOAD
    opcode = 4'b0010; #10;
    check(Valid_Instruction && ALU_Src && Reg_Write &&
          Mem_Read && Mem_to_Reg && !Mem_Write,
          "LOAD control");

    // STORE
    opcode = 4'b0011; #10;
    check(Valid_Instruction && ALU_Src && Mem_Write &&
          !Reg_Write && !Mem_Read,
          "STORE control");

    // BEQ
    opcode = 4'b0100; #10;
    check(Valid_Instruction && Branch && Branch_Type == 2'b00,
          "BEQ control");

    // BNE
    opcode = 4'b0101; #10;
    check(Valid_Instruction && Branch && Branch_Type == 2'b01,
          "BNE control");

    // BLT
    opcode = 4'b0110; #10;
    check(Valid_Instruction && Branch && Branch_Type == 2'b10,
          "BLT control");

    // BGT
    opcode = 4'b0111; #10;
    check(Valid_Instruction && Branch && Branch_Type == 2'b11,
          "BGT control");

    // JUMP
    opcode = 4'b1000; #10;
    check(Valid_Instruction && Jump && !JAL && !Reg_Write,
          "JUMP control");

    // JAL
    opcode = 4'b1001; #10;
    check(Valid_Instruction && Jump && JAL && Reg_Write,
          "JAL control");

    // SRL
    opcode = 4'b1010; #10;
    check(Valid_Instruction && Reg_Write &&
          ALU_Control == 4'b1000,
          "SRL control");

    // HALT
    opcode = 4'b1111; #10;
    check(Valid_Instruction && Halt && !Reg_Write,
          "HALT control");

    // Invalid opcode
    opcode = 4'b1011; #10;
    check(!Valid_Instruction && !Reg_Write && !Mem_Write &&
          !Mem_Read && !Jump && !Branch && !Halt,
          "Invalid instruction control");

    $display("--------------------------------");
    $display("Total Passed: %0d", passed);
    $display("Total Failed: %0d", failed);
    $display("--------------------------------");

    if (failed == 0)
        $display("ALL TESTS PASSED!");
    else
        $display("SOME TESTS FAILED!");

    $finish;

end

endmodule