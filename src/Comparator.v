//Compare if Equal Module
module Comparator_EQ(input [31:0] A, B,
                     output reg EQ);
assign EQ = (A==B) ? 1 : 0;  
  
endmodule 

//comparator if equal or not equal test
module comparator_test();
	reg [31:0] A,B;
	wire EQ;
	
	Comparator_EQ C(A, B,EQ);
	
	initial begin
		A = 1;
		B = 3;
		$monitor("time = %0d, A = %0d, B = %0d ===> EQ = %b,  NEQ = %b",$time, A, B, EQ, ~EQ);
		#10; A = 3;
	end			   
endmodule
	
	