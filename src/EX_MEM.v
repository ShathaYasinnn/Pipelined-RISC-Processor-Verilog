//Execution - Memory Buffer ==> EX_MEM
module EX_MEM(input clk,WE_EX, MEMR_EX, MEMW_EX, zeroFlag_EX ,pos_EX , neg_EX, WB_EX,
              input [3:0] Rd_EX,
              input [31:0] data2write_EX, Result_EX,
              output reg WE_MEM, MEMR_MEM, MEMW_MEM, zeroFlag_MEM ,pos_MEM , neg_MEM, WB_MEM,
              output reg [3:0] Rd_MEM,
              output reg [31:0] data2write_MEM, Result_MEM);
  
  always @(posedge clk) begin
    WE_MEM <= WE_EX; 
    MEMR_MEM <= MEMR_EX; 
    MEMW_MEM <= MEMW_EX;
    zeroFlag_MEM <= zeroFlag_EX; 
    WB_MEM <= WB_EX;
    Rd_MEM <= Rd_EX;
    data2write_MEM <= data2write_EX;
    Result_MEM <= Result_EX;
  end
endmodule