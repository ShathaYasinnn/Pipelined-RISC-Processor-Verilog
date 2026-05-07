// Decode - Execute Buffer ==> ID_EX
module ID_EX(
    input clk, 
    input stall, 
    input WE_D, MEMR_D, MEMW_D, WB_D,
    input [31:0] IN1_D, IN2_D, data2write_D,
    input [3:0] Rd_D,	
    input [2:0] ALUSignal_D,

    output reg WE_EX, MEMR_EX, MEMW_EX, WB_EX,
    output reg [31:0] IN1_EX, IN2_EX, data2write_EX, 
    output reg [3:0] Rd_EX,
    output reg [2:0] ALUSignal_EX
);

  always @(posedge clk) begin
    if (!stall) begin
      WE_EX         <= WE_D;
      MEMR_EX       <= MEMR_D;
      MEMW_EX       <= MEMW_D;
      WB_EX         <= WB_D;
      IN1_EX        <= IN1_D;
      IN2_EX        <= IN2_D;
      data2write_EX <= data2write_D;
      Rd_EX         <= Rd_D;
      ALUSignal_EX  <= ALUSignal_D;
    end else begin
      // Insert NOP-like behavior when stalling
      WE_EX         <= 1'b0;
      MEMR_EX       <= 1'b0;
      MEMW_EX       <= 1'b0;
      WB_EX         <= 1'b0;
      IN1_EX        <= IN1_D;             // still forward values
      IN2_EX        <= IN2_D;
      data2write_EX <= data2write_D;
      Rd_EX         <= Rd_D;
      ALUSignal_EX  <= 3'b000;            // correct width
    end
  end

endmodule
