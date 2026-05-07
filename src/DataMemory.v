//Module for Data Memory
module Data_MEM(clk,data_in,address,MEM_W,MEM_R,data_out);
  input clk, MEM_W, MEM_R;
  input [31:0] data_in, address;
  output reg [31:0] data_out;
  
  reg [31:0] memory[16383:0];
  initial begin
    $readmemh("DataFile.dat",memory);
  end 
  			  
  //reading from the data memeory (without clock)
	assign data_out =MEM_R? memory[address[15:2]] :32'hxxxx;
  
  //when writing to the memory only the clock needed 
  always @(posedge clk) begin //first half of the clock	
	  
	if(MEM_W) begin
      
	 memory[address[13:2]] <= data_in;
	  end  
  end
endmodule

//test bench for the Data Memory
module DataMemory_test(); 
	reg clk, MEMW, MEMR;
	reg [31:0] address, data_in;
	wire [31:0] data_out;
	
	Data_MEM MEMData(clk, data_in, address,MEMW, MEMR, data_out);
	
	initial begin
		$monitor("time = %0d| 	Address = %h| Data_in = %h|MEM_Write = %b| MEM_Read = %b| Data_out = %h",$time, address, data_in, MEMW, MEMR, data_out);
		clk = 0;
		//test write at MEM[0] the Data (0000aaaa)
		#20; address = 0; MEMW = 1; MEMR = 0; data_in = 32'h00abcd00;  
		
		//test Read at sMEM[0] ==> must return (0000aaaa)
		#20; address = 0; MEMW = 0; MEMR = 1; data_in = 32'hxxxxxxxx;
		
		#30 $finish;
	end	
	always #5 clk = ~clk;
		
endmodule