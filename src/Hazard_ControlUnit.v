//Hazard control unit (kill and stall)
module Hazard_CU(input MEMR_EX, z_flag,pos,neg,
				input [1:0] ForwardA, ForwardB,
                 input [5:0] OPCode,
                 output reg stallSignal, killSignal);
  
  Stall S(MEMR_EX, ForwardA, ForwardB, stallSignal); //check stall
  
  kill KILL(OPCode, z_flag,pos,neg, killSignal);	// check kill
  
endmodule
