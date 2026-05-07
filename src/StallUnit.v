module Stall(
  input MEMR_EX,
  input [1:0] ForwardA,ForwardB,
  output reg stallSignal
); 

initial stallSignal = 1'b0;
	
 always @(*) begin 
    if (MEMR_EX ==1 && ((ForwardA == 1) || (ForwardB == 1)))   ///if the instruction is load and we need to take values from the ailu result 
      	stallSignal = 1; 
	else  stallSignal = 0;
		  
  end  
endmodule