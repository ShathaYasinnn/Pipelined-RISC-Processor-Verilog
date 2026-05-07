module PipelinedProcessor(
    input clk,
    input reset
);

    // Internal Wires
    wire stall, kill;
    wire [31:0] PC, NPC, instruction, inst_in;
    wire [31:0] IN1_D, IN2_D, data2write_D, IN1_EX, IN2_EX, data2write_EX;
    wire [31:0] Result_EX, data2write_MEM, Result_MEM;
    wire [31:0] DATA_WB;
    wire [13:0] Imm;
    wire [5:0] opcode;
    wire [3:0] Rd_D, Rd_EX, Rd_MEM, Rd_WB;
    wire [3:0] Rs_D, Rt_D;
    wire [2:0] ALUSignal_D, ALUSignal_EX;
    wire WE_D, MEMR_D, MEMW_D, WB_D;
    wire WE_EX, MEMR_EX, MEMW_EX, WB_EX;
    wire WE_MEM, MEMR_MEM, MEMW_MEM, WB_MEM;
    wire WE_WB;
    wire zeroFlag_EX, zeroFlag_MEM;
    wire pos_EX, pos_MEM, neg_EX, neg_MEM;
    wire EQ, GTZ, LTZ;
    wire [2:0] PCSrc;
    wire [31:0] regJump, RR;

    // Fake instruction memory
    wire [31:0] inst_mem_out;
    Inst_MEM inst_mem(.address(PC), .inst(inst_mem_out));

    // Fetch Stage
    FetchStage fetch(
        .clk(clk), .reset(reset), .stall(stall), .kill(kill),
        .PCSrc(PCSrc), .Imm(Imm), .Reg(regJump), .RR(RR),
        .EQ(EQ), .GTZ(GTZ), .LTZ(LTZ),
        .inst_in(inst_mem_out), .Instruction(instruction), .NPC(NPC), .PC(PC)
    );

    // IF/ID Buffer
    wire [31:0] Instruction_D, PC_D;
    IF_ID if_id(
        .clk(clk), .Instruction_F(instruction), .PC_F(NPC),
        .stall(stall), .kill(kill),
        .Instruction_D(Instruction_D), .PC_D(PC_D)
    );

    // Decode Stage (MODIFIED)
    DecodeStage decode(
        .clk(clk), .stall(stall), .kill(kill),
        .instruction(Instruction_D),
        .WE_WB(WE_WB), .Rd_WB(Rd_WB), .Data_WB(DATA_WB),
        .PC_D(PC_D), // <-- PC value needed for register file (R15)
        .ALUSignal_D(ALUSignal_D), .IN1_D(IN1_D), .IN2_D(IN2_D),
        .data2write_D(data2write_D),
        .Rd_D(Rd_D), .WE_D(WE_D), .MEMR_D(MEMR_D), .MEMW_D(MEMW_D), .WB_D(WB_D),
        .Imm_out(Imm), .opcode_out(opcode), .Rs_out(Rs_D), .Rt_out(Rt_D)
    );

    // ID/EX Buffer
    ID_EX id_ex(
        .clk(clk), .stall(stall),
        .WE_D(WE_D), .MEMR_D(MEMR_D), .MEMW_D(MEMW_D), .WB_D(WB_D),
        .IN1_D(IN1_D), .IN2_D(IN2_D), .data2write_D(data2write_D),
        .Rd_D(Rd_D), .ALUSignal_D(ALUSignal_D),
        .WE_EX(WE_EX), .MEMR_EX(MEMR_EX), .MEMW_EX(MEMW_EX), .WB_EX(WB_EX),
        .IN1_EX(IN1_EX), .IN2_EX(IN2_EX), .data2write_EX(data2write_EX),
        .Rd_EX(Rd_EX), .ALUSignal_EX(ALUSignal_EX)
    );

    // Execution Stage
    ExecutionStage exec(
        .WE_ID(WE_EX), .MEMW_ID(MEMW_EX), .MEMR_ID(MEMR_EX), .WB_ID(WB_EX),
        .Rd_ID(Rd_EX), .ALUSignal_ID(ALUSignal_EX),
        .IN1_ID(IN1_EX), .IN2_ID(IN2_EX), .Reg2_ID(data2write_EX),
        .Rd(Rd_MEM), .WE(WE_MEM), .MEMW(MEMW_MEM), .MEMR(MEMR_MEM),
        .ZeroFlag(zeroFlag_EX), .WB(WB_MEM),
        .Reg2(data2write_MEM), .Result(Result_MEM)
    );

    assign zeroFlag_MEM = zeroFlag_EX;
    assign pos_MEM = (Result_MEM > 0);
    assign neg_MEM = Result_MEM[31];

    // EX/MEM Buffer
    EX_MEM ex_mem(
        .clk(clk),
        .WE_EX(WE_MEM), .MEMR_EX(MEMR_MEM), .MEMW_EX(MEMW_MEM),
        .zeroFlag_EX(zeroFlag_MEM), .pos_EX(pos_MEM), .neg_EX(neg_MEM),
        .WB_EX(WB_MEM), .Rd_EX(Rd_MEM),
        .data2write_EX(data2write_MEM), .Result_EX(Result_MEM),
        .WE_MEM(WE_MEM), .MEMR_MEM(MEMR_MEM), .MEMW_MEM(MEMW_MEM),
        .zeroFlag_MEM(zeroFlag_MEM), .pos_MEM(pos_MEM), .neg_MEM(neg_MEM),
        .WB_MEM(WB_MEM), .Rd_MEM(Rd_MEM),
        .data2write_MEM(data2write_MEM), .Result_MEM(Result_MEM)
    );

    // Memory Stage
    wire [31:0] memory_output;
    MemoryStage mem_stage(
        .clk(clk),
        .WE_EX(WE_MEM), .MEMR_EX(MEMR_MEM), .MEMW_EX(MEMW_MEM), .WB_EX(WB_MEM),
        .Rd_EX(Rd_MEM), .Reg2(data2write_MEM), .Result(Result_MEM),
        .DATA(memory_output), .WE(WE_WB), .Rd(Rd_WB)
    );

    assign DATA_WB = memory_output;

    // MEM/WB Buffer
    MEM_WB mem_wb(
        .clk(clk),
        .WE_MEM(WE_WB), .Rd_MEM(Rd_WB), .Data_MEM(DATA_WB),
        .WE_WB(WE_WB), .Rd_WB(Rd_WB), .Data_WB(DATA_WB)
    );

    // Hazard Control Unit
    wire [1:0] ForwardA, ForwardB;
    Hazard_CU hazard_unit(
        .MEMR_EX(MEMR_EX), .z_flag(zeroFlag_EX),
        .pos(pos_MEM), .neg(neg_MEM),
        .ForwardA(ForwardA), .ForwardB(ForwardB),
        .OPCode(opcode),
        .stallSignal(stall), .killSignal(kill)
    );

    // Comparators for branch logic
    Comparator_EQ cmp(.A(IN1_D), .B(IN2_D), .EQ(EQ));
    assign GTZ = (IN1_D[31] == 0) && (IN1_D != 0);
    assign LTZ = (IN1_D[31] == 1);

    // PC control signals
    assign regJump = IN1_D;
    assign RR = PC_D;

endmodule
/////////////////////
`timescale 1ns/1ps

module tb_OR_Instruction;

    reg clk, reset;
    integer i;

    // Instantiate the processor
    PipelinedProcessor uut (
        .clk(clk),
        .reset(reset)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;

        // === Load OR instruction into instruction memory ===
        // OR R1, R2, R3 -> opcode = 000000, R1 = 0001, R2 = 0010, R3 = 0011
        uut.inst_mem.memory[0] = 32'b000000_0001_0010_0011_00000000000000;

        // === Initialize source registers ===
        uut.decode.RF.registers[2] = 32'h0F0F0F0F; // R2
        uut.decode.RF.registers[3] = 32'hF0F0F0F0; // R3

        // Release reset
        #10 reset = 0;

        // Wait for a few cycles for instruction to propagate through pipeline
        #100;

        // === Check result ===
        $display("==== OR Instruction Test ====");
        $display("R2 = %h", uut.decode.RF.registers[2]);
        $display("R3 = %h", uut.decode.RF.registers[3]);
        $display("Expected R1 = FFFFFFFF");
        $display("Actual   R1 = %h", uut.decode.RF.registers[1]);

        if (uut.decode.RF.registers[1] == 32'hFFFFFFFF)
            $display("? Test PASSED");
        else
            $display("? Test FAILED");

        $finish;
    end

endmodule