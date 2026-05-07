module PC_CU (
    input  [31:0] currentPC,
    input  [13:0] Imm,
    input  [31:0] Rs_value,
    input  [31:0] RR,
    input EQ, GTZ, LTZ,
    input [2:0] PCSrc,
    output reg [31:0] nextPC
);

    always @(*) begin
        case (PCSrc)
            3'b000: nextPC = currentPC + 4;                     // Normal PC+4
            3'b001: nextPC = (EQ || GTZ || LTZ) ? (currentPC + {{18{Imm[13]}}, Imm}) : currentPC + 4;
            3'b010: nextPC = Rs_value;                          // JR
            3'b011: nextPC = RR;         
		    3'b100: nextPC =( currentPC + {{18{Imm[13]}}, Imm}<<2);              //jump
            default: nextPC = currentPC;
        endcase
    end
endmodule
