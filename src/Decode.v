module DecodeStage (
    input clk,
    input stall,
    input kill,
    input [31:0] instruction,
    input WE_WB,
    input [3:0] Rd_WB,
    input [31:0] Data_WB,
    input [31:0] PC_D,  // New input: PC value for register file (R15)
    
    output reg [2:0] ALUSignal_D,
    output reg [31:0] IN1_D, IN2_D, data2write_D,
    output reg [3:0] Rd_D,
    output reg WE_D, MEMR_D, MEMW_D, WB_D,
    output reg [13:0] Imm_out,
    output reg [5:0] opcode_out,
    output reg [3:0] Rs_out, Rt_out
);

    wire [5:0] opcode;
    wire [3:0] Rd, Rs, Rt;
    wire [13:0] Imm;

    // Extract fields from instruction
    Split split(instruction, opcode, Rd, Rs, Rt, Imm);

    // Control Signals
    wire [1:0] PCSrc, ALUSrc_sel, WBdata;
    wire RegDst, RegWrite, MemRead, MemWrite, TL_sel, extOP;

    control_unit CU (
        .opcode(opcode),
        .PCSrc(PCSrc), .RegDst(RegDst), .RegWrite(RegWrite),
        .ALUSrc(ALUSrc_sel), .MemRead(MemRead), .MemWrite(MemWrite),
        .WBdata(WBdata), .TL_sel(TL_sel), .extOP(extOP)
    );

    // Immediate extension
    wire [31:0] Imm_ext;
    Extend EXT(extOP, Imm, Imm_ext);

    // Register File Interface
    wire [31:0] regA, regB;
    wire [31:0] pc_dummy;
    register_file RF (
        .clk(clk), .reset(1'b0),
        .read_reg1(Rs), .read_reg2(Rt),
        .write_reg(Rd_WB), .write_data(Data_WB),
        .reg_write(WE_WB),
        .pc_in(PC_D),
        .read_data1(regA), .read_data2(regB),
        .pc_out(pc_dummy)
    );

    always @(*) begin
        opcode_out = opcode;
        Rd_D = Rd;
        Rs_out = Rs;
        Rt_out = Rt;
        Imm_out = Imm;

        // ALU Input Selection
        case (ALUSrc_sel)
            2'b00: begin IN1_D = regA; IN2_D = Imm_ext; end  // I-type
            2'b01: begin IN1_D = regA; IN2_D = 32'd1; end     // Special offset
            2'b10: begin IN1_D = regA; IN2_D = regB; end      // R-type
            default: begin IN1_D = 32'd0; IN2_D = 32'd0; end
        endcase

        data2write_D = regB;

        // Control signal propagation
        WE_D = RegWrite;
        MEMR_D = MemRead;
        MEMW_D = MemWrite;
        WB_D = (WBdata != 2'b00);

        // ALU signal encoding
        ALUSignal_D = {opcode == 6'd3, opcode[1:0]};  // Simplified mapping
    end

endmodule