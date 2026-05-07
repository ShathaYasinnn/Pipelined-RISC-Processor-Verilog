module control_unit (
    input [5:0] opcode,
    output reg [1:0] PCSrc,
    output reg RegDst,
    output reg RegWrite,
    output reg [1:0] ALUSrc,
    output reg MemRead,
    output reg MemWrite,
    output reg [1:0] WBdata,
    output reg TL_sel,
    output reg extOP   // 1 for sign-extend, 0 for zero-extend
);

    always @(*) begin
        // Default values for all signals (safe values)
        PCSrc     = 2'b0;
        RegDst    = 2'b0;
        RegWrite  = 1'b0;
        ALUSrc    = 2'b0;
        MemRead   = 1'b0;
        MemWrite  = 1'b0;
        WBdata    = 2'b0;
        TL_sel    = 1'b0;
        extOP     = 1'b0;

        case (opcode)
            6'd0, 6'd1, 6'd2, 6'd3: begin // OR, ADD, SUB, CMP
                PCSrc     = 2'b0;
				RegDst    = 2'b0;
				RegWrite = 1'b1;
                ALUSrc   = 2'b10;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b1; 
				TL_sel = 1'bx;
				extOP = 1'bx; 
				
            end

            6'd4: begin // ORI
                PCSrc     = 2'b0;
				RegDst    = 2'b0;
				RegWrite = 1'b1;
                ALUSrc   = 2'b0;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b1; 
				TL_sel = 1'bx;
				extOP = 1'b0; 
            end

            6'd5: begin // ADDI
                PCSrc     = 2'b0;
				RegDst    = 2'b0;
				RegWrite = 1'b1;
                ALUSrc   = 2'b0;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b1; 
				TL_sel = 1'bx;
				extOP = 1'b1; 
            end

            6'd6: begin // LW
                PCSrc     = 2'b0;
				RegDst    = 2'b0;
				RegWrite = 1'b1;
                ALUSrc   = 2'b0;
				MemRead   = 1'b1;
                MemWrite  = 1'b0;
                WBdata   = 2'b10; 
				TL_sel = 1'bx;
				extOP = 1'b1;
            end

            6'd7: begin // SW
                PCSrc     = 2'b0;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'b0;
				MemRead   = 1'b0;
                MemWrite  = 1'b1;
                WBdata   = 2'bx; 
				TL_sel = 1'bx;
				extOP = 1'b1;
            end

            6'd8: begin // LDW (load double)
                PCSrc     = 2'b10;
				RegDst    = 2'b0;
				RegWrite = 1'b1;
                ALUSrc   = 2'b0;
				MemRead   = 1'b1;
                MemWrite  = 1'b0;
                WBdata   = 2'b10; 
				TL_sel = 1'bx;
				extOP = 1'b1;
				if(PCSrc == 2'b10)begin 
				PCSrc     = 2'b0;
				RegDst    = 2'b1;
				RegWrite = 1'b1;
                ALUSrc   = 2'b1;
				MemRead   = 1'b1;
                MemWrite  = 1'b0;
                WBdata   = 2'b10; 
				TL_sel = 1'bx;
				extOP = 1'b1;	
				end
					
            end

            6'd9: begin // SDW 
                PCSrc     = 2'b10;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'b0;
				MemRead   = 1'b0;
                MemWrite  = 1'b1;
                WBdata   = 2'bx; 
				TL_sel = 1'bx;
				extOP = 1'b1;
				if(PCSrc == 2'b10)begin 
				PCSrc     = 2'b0;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'b1;
				MemRead   = 1'b0;
                MemWrite  = 1'b1;
                WBdata   = 2'bx; 
				TL_sel = 1'bx;
				extOP = 1'b1;	
				end
            end

            6'd10, 6'd11, 6'd12: begin // BZ, BGZ, BLZ
                PCSrc     = 2'b1;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'bx;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b1x; 
				TL_sel = 1'b1;
				extOP = 1'bx;
            end

            6'd13: begin // JR
                PCSrc     = 2'b1;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'bx;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b1x; 
				TL_sel = 1'b0;
				extOP = 1'bx;
            end

            6'd14: begin // J
                PCSrc     = 2'b1;
				RegDst    = 2'bx;
				RegWrite = 1'b0;
                ALUSrc   = 2'bx;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'bx; 
				TL_sel = 1'b1;
				extOP = 1'b1;
            end

            6'd15: begin // CLL
                PCSrc     = 2'b1;
				RegDst    = 2'b10;
				RegWrite = 1'b1;
                ALUSrc   = 2'bx;
				MemRead   = 1'b0;
                MemWrite  = 1'b0;
                WBdata   = 2'b0; 
				TL_sel = 1'b1;
				extOP = 1'b1;
            end

            default: begin
                // NOP or invalid opcode
            end
        endcase
    end
endmodule

//////////////////////////////////////////////////////////
module tb_control_unit;
    reg [5:0] opcode;
    wire [1:0] PCSrc, ALUSrc, WBdata;
    wire RegDst, RegWrite, MemRead, MemWrite, TL_sel, extOP;

    control_unit uut (
        .opcode(opcode), .PCSrc(PCSrc), .RegDst(RegDst),
        .RegWrite(RegWrite), .ALUSrc(ALUSrc),
        .MemRead(MemRead), .MemWrite(MemWrite),
        .WBdata(WBdata), .TL_sel(TL_sel), .extOP(extOP)
    );

    initial begin
        opcode = 6'd1; #5;
        $display("ADD -> RegWrite: %b, ALUSrc: %b", RegWrite, ALUSrc);

        opcode = 6'd7; #5;
        $display("SW -> MemWrite: %b", MemWrite);

        opcode = 6'd10; #5;
        $display("BZ -> PCSrc: %b, TL_sel: %b", PCSrc, TL_sel);

        $finish;
    end
endmodule