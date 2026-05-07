//module to Split the instruction into OpCode, Registers, ...
module Split(Inst,OPCode, Rd, Rs, Rt,Imm);
  input [31:0] Inst;
  output [5:0] OPCode;
  output [3:0] Rt, Rs, Rd;
  output [13:0] Imm;
  
  assign OPCode = Inst[31:26];
  assign Rd = Inst[25:22];
  assign Rs = Inst[21:18];
  assign Rt = Inst[17:14];
  assign Imm = Inst[13:0];
  
endmodule

module Splitter_test();
    reg [31:0] Inst;
    wire [5:0] OPCode;
    wire [3:0] Rd, Rs, Rt;
    wire [13:0] Imm;

    // Instantiate the splitter
    Split SP(
        .Inst(Inst),
        .OPCode(OPCode),
        .Rd(Rd),
        .Rs(Rs),
        .Rt(Rt),
        .Imm(Imm)
    );

    initial begin
        $display("==== Testing Splitter for Single-Type Instructions ====");

        // Test 1: Sample ADD instruction
        // OPCode = 000000, Rd = 0001, Rs = 0010, Rt = 0011, Imm = 00000000000011
        Inst = 32'b000000_0001_0010_0011_00000000000011;
        #10;
        $display("Instruction : %b", Inst);
        $display("OPCode  = %b", OPCode);
        $display("Rd      = %b", Rd);
        $display("Rs      = %b", Rs);
        $display("Rt      = %b", Rt);
        $display("Imm     = %b\n", Imm);

        // Test 2: Another sample instruction
        // OPCode = 000001, Rd = 0100, Rs = 0101, Rt = 0110, Imm = 00000000111111
        Inst = 32'b000001_0100_0101_0110_00000000111111;
        #10;
        $display("Instruction : %b", Inst);
        $display("OPCode  = %b", OPCode);
        $display("Rd      = %b", Rd);
        $display("Rs      = %b", Rs);
        $display("Rt      = %b", Rt);
        $display("Imm     = %b\n", Imm);

        // Test 3: Max values
        Inst = 32'b111111_1111_1111_1111_11111111111111;
        #10;
        $display("Instruction : %b", Inst);
        $display("OPCode  = %b", OPCode);
        $display("Rd      = %b", Rd);
        $display("Rs      = %b", Rs);
        $display("Rt      = %b", Rt);
        $display("Imm     = %b\n", Imm);

        $display("==== Test Complete ====");
        $finish;
    end
endmodule

  
	  