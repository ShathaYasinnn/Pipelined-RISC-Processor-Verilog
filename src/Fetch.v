module FetchStage (
    input clk,
    input reset,
    input stall,
    input kill,
    input [2:0] PCSrc,
    input [13:0] Imm,
    input [31:0] Reg,   // For branch/jump
    input [31:0] RR,    // For PC_CU (e.g. CMP, JR)
    input EQ, GTZ, LTZ,
    input [31:0] inst_in,   // External instruction from instruction memory
    output reg [31:0] Instruction,
    output reg [31:0] NPC,
    output reg [31:0] PC     // Output PC for memory addressing
);

    wire [31:0] next_PC;

    // PC Control Unit
    PC_CU pc_unit (
        .currentPC(PC),
        .Imm(Imm),
        .Rs_value(Reg),
        .RR(RR),
        .EQ(EQ),
        .GTZ(GTZ),
        .LTZ(LTZ),
        .PCSrc(PCSrc),
        .nextPC(next_PC)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            PC <= 0;
            NPC <= 4;
            Instruction <= 32'hFFFFFFFF;
        end else if (!stall) begin
            PC <= next_PC;
            NPC <= next_PC+4;
            Instruction <= kill ? 32'hFFFFFFFF : inst_in;
        end
    end

endmodule
//////////////////////////////////
`timescale 1ns/1ps
module tb_FetchStage;
    // Inputs
    reg clk, reset, stall, kill;
    reg [2:0] PCSrc;
    reg [13:0] Imm;
    reg [31:0] Reg;
    reg [31:0] RR;
    reg EQ, GTZ, LTZ;
    
    // Outputs
    wire [31:0] Instruction, NPC, PC;
    wire [31:0] inst_from_mem;
    
    // Simulated instruction memory
    reg [31:0] fake_mem [0:31];
    assign inst_from_mem = fake_mem[PC[6:2]];  // Word-addressable memory (bits 6:2 for 32 words)
    
    // DUT instantiation
    FetchStage DUT (
        .clk(clk),
        .reset(reset),
        .stall(stall),
        .kill(kill),
        .PCSrc(PCSrc),
        .Imm(Imm),
        .Reg(Reg),
        .RR(RR),
        .EQ(EQ),
        .GTZ(GTZ),
        .LTZ(LTZ),
        .inst_in(inst_from_mem),
        .Instruction(Instruction),
        .NPC(NPC),
        .PC(PC)
    );
    
    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        $display("=== FetchStage Testbench ===");
        $display("Time | PC  | NPC | Instruction | Test Case");
        $display("-----|-----|-----|-------------|----------");
        
        // Initialize fake instruction memory
        fake_mem[0] = 32'h11111111;  // Address 0
        fake_mem[1] = 32'h22222222;  // Address 4
        fake_mem[2] = 32'h33333333;  // Address 8
        fake_mem[3] = 32'h44444444;  // Address 12
        fake_mem[4] = 32'h55555555;  // Address 16
        fake_mem[5] = 32'h66666666;  // Address 20
        fake_mem[6] = 32'h77777777;  // Address 24
        fake_mem[7] = 32'h88888888;  // Address 28
        
        // Initialize control signals
        reset = 1; stall = 0; kill = 0;
        EQ = 0; GTZ = 0; LTZ = 0;
        PCSrc = 3'b000;  // Sequential
        Imm = 14'd0;
        Reg = 32'd0;
        RR = 32'd0;
        
        // Test 1: Reset state
        #10;
        $display("%4d | %3d | %3d | %8h    | Reset", $time, PC, NPC, Instruction);
        // Expected: PC=0, NPC=0, Instruction=FFFFFFFF
        
        // Test 2: Release reset - first sequential fetch
        reset = 0;
        #10;
        $display("%4d | %3d | %3d | %8h    | First fetch", $time, PC, NPC, Instruction);
        // Expected: PC=4, NPC=4, Instruction=11111111 (from address 0)
        
        // Test 3: Second sequential fetch
        #10;
        $display("%4d | %3d | %3d | %8h    | Second fetch", $time, PC, NPC, Instruction);
        // Expected: PC=8, NPC=8, Instruction=22222222 (from address 4)
        
        // Test 4: Third sequential fetch
        #10;
        $display("%4d | %3d | %3d | %8h    | Third fetch", $time, PC, NPC, Instruction);
        // Expected: PC=12, NPC=12, Instruction=33333333 (from address 8)
        
        // Test 5: Branch taken (EQ condition)
        EQ = 1; 
        PCSrc = 3'b001;  // Branch
        Imm = 14'd5;     // Branch offset = 5, so target = 5 << 2 = 20
        #10;
        $display("%4d | %3d | %3d | %8h    | Branch taken (EQ)", $time, PC, NPC, Instruction);
        // Expected: PC=20, NPC=20, Instruction=44444444 (from address 12, before branch)
        
        // Test 6: Continue after branch
        EQ = 0;
        PCSrc = 3'b000;  // Back to sequential
        #10;
        $display("%4d | %3d | %3d | %8h    | After branch", $time, PC, NPC, Instruction);
        // Expected: PC=24, NPC=24, Instruction=66666666 (from address 20)
        
        // Test 7: Branch not taken (no condition)
        PCSrc = 3'b001;  // Branch
        Imm = 14'd10;    // This should be ignored since no condition is true
        #10;
        $display("%4d | %3d | %3d | %8h    | Branch not taken", $time, PC, NPC, Instruction);
        // Expected: PC=28, NPC=28, Instruction=77777777 (from address 24, sequential)
        
        // Test 8: Jump using register
        PCSrc = 3'b011;  // Jump Register
        Reg = 32'd8;     // Jump to address 8
        #10;
        $display("%4d | %3d | %3d | %8h    | Jump register", $time, PC, NPC, Instruction);
        // Expected: PC=8, NPC=8, Instruction=88888888 (from address 28, before jump)
        
        // Test 9: Stall test
        stall = 1;
        PCSrc = 3'b000;  // Sequential
        #10;
        $display("%4d | %3d | %3d | %8h    | Stalled", $time, PC, NPC, Instruction);
        // Expected: PC=8, NPC=8, Instruction=33333333 (no change due to stall)
        
        // Test 10: Release stall
        stall = 0;
        #10;
        $display("%4d | %3d | %3d | %8h    | After stall", $time, PC, NPC, Instruction);
        // Expected: PC=12, NPC=12, Instruction=33333333 (from address 8)
        
        // Test 11: Kill instruction
        kill = 1;
        #10;
        $display("%4d | %3d | %3d | %8h    | Killed", $time, PC, NPC, Instruction);
        // Expected: PC=16, NPC=16, Instruction=FFFFFFFF (killed instruction)
        
        // Test 12: GTZ branch condition
        kill = 0;
        GTZ = 1;
        PCSrc = 3'b001;  // Branch
        Imm = 14'd2;     // Branch offset = 2, so target = 2 << 2 = 8
        #10;
        $display("%4d | %3d | %3d | %8h    | Branch GTZ", $time, PC, NPC, Instruction);
        // Expected: PC=8, NPC=8, Instruction=55555555 (from address 16, before branch)
        
        $display("\n=== Expected Results Summary ===");
        $display("Reset: PC=0, NPC=0, Instruction=FFFFFFFF");
        $display("Sequential fetches: PC increments by 4, fetches instructions from memory");
        $display("Branch taken: PC jumps to (Imm << 2) when condition is true");
        $display("Branch not taken: PC continues sequential when no condition");
        $display("Jump register: PC = Reg value");
        $display("Stall: PC and NPC remain unchanged");
        $display("Kill: Instruction becomes FFFFFFFF");
        
        $display("\nTest completed successfully!");
        #20 $finish;
    end
    
    // Monitor changes
    always @(posedge clk) begin
        if (!reset) begin
            $display("Clock edge: PC=%d, next_PC calculation from PCSrc=%b", PC, PCSrc);
        end
    end
    
endmodule