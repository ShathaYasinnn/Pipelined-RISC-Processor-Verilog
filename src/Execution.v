module ExecutionStage(
  input WE_ID, MEMW_ID, MEMR_ID, WB_ID,
  input [3:0] Rd_ID, ALUSignal_ID,
  input [31:0] IN1_ID, IN2_ID, Reg2_ID,
  output [3:0] Rd,
  output WE, MEMW, MEMR, ZeroFlag, WB, 
  output [31:0] Reg2, Result
);

  wire zero, negative, positive;

  ALU execution(IN1_ID, IN2_ID, ALUSignal_ID, Result, zero, negative, positive);

  assign Rd = Rd_ID;
  assign WE = WE_ID;
  assign MEMR = MEMR_ID;
  assign MEMW = MEMW_ID; 
  assign Reg2 = Reg2_ID;
  assign WB = WB_ID; 
  assign ZeroFlag = zero;  // propagate ALU zero flag

endmodule
////////
module ExecutionStage_test();

  // Inputs
  reg WE_ID, MEMW_ID, MEMR_ID, WB_ID;
  reg [3:0] Rd_ID, ALUSignal_ID;
  reg [31:0] IN1_ID, IN2_ID, Reg2_ID;

  // Outputs
  wire [3:0] Rd;
  wire WE, MEMW, MEMR, ZeroFlag, WB;
  wire [31:0] Reg2, Result;

  // Instantiate the ExecutionStage module
  ExecutionStage uut (
    .WE_ID(WE_ID), .MEMW_ID(MEMW_ID), .MEMR_ID(MEMR_ID), .WB_ID(WB_ID),
    .Rd_ID(Rd_ID), .ALUSignal_ID(ALUSignal_ID),
    .IN1_ID(IN1_ID), .IN2_ID(IN2_ID), .Reg2_ID(Reg2_ID),
    .Rd(Rd), .WE(WE), .MEMW(MEMW), .MEMR(MEMR), .ZeroFlag(ZeroFlag),
    .WB(WB), .Reg2(Reg2), .Result(Result)
  );

  initial begin
    // Setup initial control signals
    WE_ID = 1; MEMW_ID = 0; MEMR_ID = 1; WB_ID = 1;
    Rd_ID = 4'd2; // Assume writing to register 2
    Reg2_ID = 32'hAABBCCDD;

    IN1_ID = 32'd20; IN2_ID = 32'd10;

    $monitor("Time %0d: ALU_OP=%0d, IN1=%0d, IN2=%0d => Result=%0d, ZeroFlag=%b, Rd=%0d, WE=%b, MEMR=%b, MEMW=%b, WB=%b", 
      $time, ALUSignal_ID, IN1_ID, IN2_ID, Result, ZeroFlag, Rd, WE, MEMR, MEMW, WB);

    // Test OR
    ALUSignal_ID = 3'd0; #10;

    // Test ADD
    ALUSignal_ID = 3'd1; #10;

    // Test SUB
    ALUSignal_ID = 3'd2; #10;

    // Test CMP with unequal
    IN1_ID = 32'd5; IN2_ID = 32'd10;
    ALUSignal_ID = 3'd3; #10;

    // Test CMP with equal
    IN1_ID = 32'd10; IN2_ID = 32'd10;
    ALUSignal_ID = 3'd3; #10;

    // Test ORI
    IN1_ID = 32'h0F0F0F0F; IN2_ID = 32'hF0F0F0F0;
    ALUSignal_ID = 3'd4; #10;

    // Test ADDI
    IN1_ID = 32'd50; IN2_ID = 32'd25;
    ALUSignal_ID = 3'd5; #10;

    $finish;
  end
endmodule
