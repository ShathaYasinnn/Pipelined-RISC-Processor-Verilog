module register_file (
    input clk,
    input reset,
    input [3:0] read_reg1,
    input [3:0] read_reg2,
    input [3:0] write_reg,
    input [31:0] write_data,
    input reg_write,
    input [31:0] pc_in,      // PC input for R15
    output [31:0] read_data1,
    output [31:0] read_data2,
    output [31:0] pc_out     // PC output from R15
);
    reg [31:0] registers [0:15];
    integer i;	
	
    
    // Initialize registers
    initial begin
        for (i = 0; i < 16; i = i + 1) begin
            registers[i] = 32'h00000000;
        end
    end	
	always @(posedge clk) begin
  if (reg_write) begin
    $display("REGISTER_FILE: WRITE R[%0d] <= %h", write_reg, write_data);
  end
end
	initial begin
    registers[2] = 32'h0F0F0F0F;
    registers[3] = 32'hF0F0F0F0;
end
    
    // R15 is hardwired to PC
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 15; i = i + 1) begin
                registers[i] <= 32'h00000000;
            end
            registers[15] <= 32'h00000000; // PC starts at 0
        end else begin
            registers[15] <= pc_in; // Always update PC
            if (reg_write && ( write_reg != 4'hF && write_reg != 4'h0)) begin // Don't write to R15,R0 through normal write
                registers[write_reg] <= write_data;
            end
        end
    end
    
    assign read_data1 = (read_reg1 == 4'hF) ? pc_in : registers[read_reg1];
    assign read_data2 = (read_reg2 == 4'hF) ? pc_in : registers[read_reg2];
    assign pc_out = registers[15];
endmodule	  

//////////////////////
`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg reset;
    reg [3:0] read_reg1, read_reg2, write_reg;
    reg [31:0] write_data;
    reg reg_write;
    reg [31:0] pc_in;

    wire [31:0] read_data1, read_data2, pc_out;

    // Instantiate the register file
    register_file uut (
        .clk(clk),
        .reset(reset),
        .read_reg1(read_reg1),
        .read_reg2(read_reg2),
        .write_reg(write_reg),
        .write_data(write_data),
        .reg_write(reg_write),
        .pc_in(pc_in),
        .read_data1(read_data1),
        .read_data2(read_data2),
        .pc_out(pc_out)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        $monitor("Time=%0t | WriteReg=%0d | WriteData=0x%h | RegWrite=%b | ReadReg1=%0d | ReadReg2=%0d | ReadData1=0x%h | ReadData2=0x%h | PC=0x%h",
                 $time, write_reg, write_data, reg_write, read_reg1, read_reg2, read_data1, read_data2, pc_out);

        // Initial values
        clk = 0;
        reset = 1;
        reg_write = 0;
        write_data = 32'h0;
        pc_in = 32'h1000;
        write_reg = 0;
        read_reg1 = 0;
        read_reg2 = 0;

        // Hold reset
        #10 reset = 0;

        // Set PC
        pc_in = 32'h2000;
        #10;

        // Write 0x12345678 into R1
        write_reg = 4'd1;
        write_data = 32'h12345678;
        reg_write = 1;
        #10;

        // Disable write, read from R1 and R2
        reg_write = 0;
        read_reg1 = 4'd1;
        read_reg2 = 4'd2;  // Should be 0
        #10;

        // Try writing to R15 (should not happen)
        write_reg = 4'd15;
        write_data = 32'hCAFEBABE;
        reg_write = 1;
        #10;

        // Check PC is updated
        pc_in = 32'h3000;
        reg_write = 0;
        read_reg1 = 4'd15;
        #10;

        $finish;
    end

endmodule
