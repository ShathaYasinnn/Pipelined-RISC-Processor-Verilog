//Memory - Write Back Buffer ==> MEM_WB
// X_Y ===> X : Control Signal, Y : Stage 
module MEM_WB(input clk, WE_MEM,
              input [3:0] Rd_MEM,
              input [31:0] Data_MEM,
              output reg WE_WB,
              output reg [3:0] Rd_WB,
              output reg [31:0] Data_WB);
 always @(posedge clk) begin
    WE_WB <= WE_MEM;
    Rd_WB <= Rd_MEM;
    Data_WB <= Data_MEM;
    
    if (WE_MEM) begin
        $display("WB_STAGE: Rd=%0d, Data=%h", Rd_MEM, Data_MEM);
    end
end

endmodule