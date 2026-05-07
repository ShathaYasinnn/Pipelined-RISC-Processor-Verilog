module ALU ( 
    input  [31:0] A, 
    input  [31:0] B, 
    input  [2:0] opcode, 
    output reg [31:0] result, 
    output reg zero, 	 // for compare result
    output reg negative, // for compare result 
    output reg positive  // for compare result
); 

    always @(*) begin 
        case (opcode) 
            3'd0: result = A | B;                  // OR 
            3'd1: result = A + B;                  // ADD 
            3'd2: result = A - B;                  // SUB 
            3'd3: begin                            // CMP 
                if (A == B) result = 32'd0; 
                else if ($signed(A) < $signed(B)) result = -1; 
                else result = 32'd1; 
            end 
            3'd4: result = A | B;                  // ORI 
            3'd5: result = A + B;                  // ADDI  
            default: result = 32'd0; 
        endcase 

        // flags for branch  
        zero     = (result == 0); 
        negative = ($signed(result) < 0); 
        positive = ($signed(result) > 0); 
    end 

endmodule


//test the ALU component
module ALU_test();
  reg [31:0] IN1, IN2;
  reg [2:0] ALU_OP;
  wire [31:0] Result;
  wire ZeroFlag;
  wire negative;
  wire positive;
  
  ALU test(IN1,IN2,ALU_OP,Result,ZeroFlag,negative,positive);
  initial begin
	  IN1 = 32'd32; IN2 = 32'd2;
	  $monitor("time = %0d, Input1 = %0d, Input2 = %0d, ALU_OP = %0d ===> Result = %0d, ZeroFlag = %b , negative = %b , positive =%b"
	  ,$time,IN1, IN2, ALU_OP, Result, ZeroFlag,negative,positive);
	  #10; $display("OR"); ALU_OP = 0;
	  #10; $display("ADD"); ALU_OP = 1;
	  #10; $display("SUB"); ALU_OP = 2;
	  #10; $display("CMP"); ALU_OP = 3;
	  #10; $display("ORI"); ALU_OP = 4;  
	  #10; $display("ADDI"); ALU_OP = 5;
	  #10; $finish;
  end
endmodule
