//kill control unit
module kill(input [5:0] OPCode,
           input z_flag,pos,neg,
		   output reg killSignal);	

  always @(*) begin
	  killSignal = 0;
    if(OPCode == 6'd13 ||OPCode == 6'd14 ||OPCode == 6'd15 ) killSignal = 1; //Jump Instruction/JR/CLL
    else if(OPCode == 6'd10 && z_flag) killSignal = 1; //Bz Instruction and the branch is taken
    else if(OPCode == 6'd11 && pos) killSignal = 1; //BGZ Instruction and the branch is taken 
    else if(OPCode == 6'd12 && neg) killSignal = 1; //BLZ Instruction and the branch is taken
    else killSignal = 0; 
  end
endmodule