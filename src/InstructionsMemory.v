//Module for instruction memory
module Inst_MEM(address, inst);
  input [31:0] address;
  output reg [31:0] inst;
  
  reg [31:0] memory[16383:0]; //2^14 cells(14 bit for immediate feild )
  
  initial begin 
    $readmemh("InstFile.dat",memory);
  end
  
 always @(*) begin
    inst = memory[address[15:2]];
end

  
endmodule

//test bench for the Instructions Memory
module InstructionMemory_test();
    reg [31:0] address;
    wire [31:0] inst;

    Inst_MEM MEM(address, inst);

    integer i;

    initial begin
        $display("Starting Instruction Memory Testbench");
        for (i = 0; i < 10; i = i + 1) begin
            address = i * 4;
            #10;  // wait for instruction to stabilize
            $display("Time: %0t | Address: %h | Instruction: %h", $time, address, inst);
        end
        $display("Testbench completed.");
        $finish;
    end
endmodule
