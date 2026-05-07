// Memory Stage Module (from previous artifact)
module MemoryStage(
    input clk,
    input WE_EX,       // Write enable to register file
    input MEMR_EX,     // Memory read enable
    input MEMW_EX,     // Memory write enable
    input WB_EX,       // Write-back enable from MEM or ALU
    input [3:0] Rd_EX, // Destination register
    input [31:0] Reg2, // Data to write to memory
    input [31:0] Result,  // ALU result / memory address
    output [31:0] DATA,
    output WE,
    output [3:0] Rd
);

    wire [31:0] memoryData;
    wire [31:0] memDataIn;
    wire [31:0] memAddress;

    // Assign inputs for memory module
    assign memDataIn = Reg2;
    assign memAddress = Result;

    // Instantiate Data_MEM
    Data_MEM ReadData(
        .clk(clk),
        .MEM_W(MEMW_EX),
        .MEM_R(MEMR_EX),
        .data_in(memDataIn),
        .address(memAddress),
        .data_out(memoryData)
    );

    // Output assignments
    assign Rd = Rd_EX;
    assign WE = WE_EX;
    
    // Write-back data selection: memory data or ALU result
    assign DATA = WB_EX ? memoryData : Result;

endmodule

// Testbench for Memory Stage
module tb_MemoryStage;

    // Testbench signals
    reg clk;
    reg WE_EX;
    reg MEMR_EX;
    reg MEMW_EX;
    reg WB_EX;
    reg [3:0] Rd_EX;
    reg [31:0] Reg2;
    reg [31:0] Result;
    
    wire [31:0] DATA;
    wire WE;
    wire [3:0] Rd;
    
    // Instantiate the Unit Under Test (UUT)
    MemoryStage uut (
        .clk(clk),
        .WE_EX(WE_EX),
        .MEMR_EX(MEMR_EX),
        .MEMW_EX(MEMW_EX),
        .WB_EX(WB_EX),
        .Rd_EX(Rd_EX),
        .Reg2(Reg2),
        .Result(Result),
        .DATA(DATA),
        .WE(WE),
        .Rd(Rd)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns period
    end
    
    // Test sequence
    initial begin
        // Initialize signals
        WE_EX = 0;
        MEMR_EX = 0;
        MEMW_EX = 0;
        WB_EX = 0;
        Rd_EX = 4'h0;
        Reg2 = 32'h00000000;
        Result = 32'h00000000;
        
        $display("Time\tWE_EX\tMEMR\tMEMW\tWB_EX\tRd_EX\tReg2\t\tResult\t\tDATA\t\tWE\tRd");
        $display("----\t-----\t----\t----\t-----\t-----\t--------\t--------\t--------\t--\t--");
        
        // Wait for initial setup
        #10;
        
        // Test Case 1: ALU result pass-through (no memory operation)
        $display("\n=== Test Case 1: ALU Result Pass-through ===");
        WE_EX = 1;
        MEMR_EX = 0;
        MEMW_EX = 0;
        WB_EX = 0;  // Select ALU result
        Rd_EX = 4'h5;
        Result = 32'h12345678;
        Reg2 = 32'h00000000;
        #10;
        $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                 $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        
        // Test Case 2: Memory Read Operation
        $display("\n=== Test Case 2: Memory Read ===");
        WE_EX = 1;
        MEMR_EX = 1;  // Enable memory read
        MEMW_EX = 0;
        WB_EX = 1;    // Select memory data
        Rd_EX = 4'h3;
        Result = 32'h00000001;  // Address 1
        Reg2 = 32'h00000000;
        #10;
        $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                 $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        
        // Test Case 3: Memory Write Operation
        $display("\n=== Test Case 3: Memory Write ===");
        WE_EX = 0;    // Don't write to register file
        MEMR_EX = 0;
        MEMW_EX = 1;  // Enable memory write
        WB_EX = 0;
        Rd_EX = 4'h0;
        Result = 32'h00000008;  // Address 8
        Reg2 = 32'hDEADBEEF;    // Data to write
        #10;
        $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                 $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        
        // Test Case 4: Read back the written data
        $display("\n=== Test Case 4: Read Written Data ===");
        WE_EX = 1;
        MEMR_EX = 1;  // Enable memory read
        MEMW_EX = 0;
        WB_EX = 1;    // Select memory data
        Rd_EX = 4'h7;
        Result = 32'h00000008;  // Same address we wrote to
        Reg2 = 32'h00000000;
        #10;
        $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                 $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        
        // Test Case 5: Multiple memory addresses
        $display("\n=== Test Case 5: Read Different Addresses ===");
        for (integer i = 0; i < 4; i = i + 1) begin
            WE_EX = 1;
            MEMR_EX = 1;
            MEMW_EX = 0;
            WB_EX = 1;
            Rd_EX = 4'h2;
            Result = i;
            Reg2 = 32'h00000000;
            #10;
            $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                     $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        end
        
        // Test Case 6: No operation (all enables low)
        $display("\n=== Test Case 6: No Operation ===");
        WE_EX = 0;
        MEMR_EX = 0;
        MEMW_EX = 0;
        WB_EX = 0;
        Rd_EX = 4'h0;
        Result = 32'h12345678;
        Reg2 = 32'h87654321;
        #10;
        $display("%0t\t%b\t%b\t%b\t%b\t%h\t%h\t%h\t%h\t%b\t%h", 
                 $time, WE_EX, MEMR_EX, MEMW_EX, WB_EX, Rd_EX, Reg2, Result, DATA, WE, Rd);
        
        $display("\n=== Test Complete ===");
        $finish;
    end
    
    // Monitor changes
    initial begin
        $monitor("Time=%0t: WE=%b, Rd=%h, DATA=%h", $time, WE, Rd, DATA);
    end

endmodule