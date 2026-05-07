module Forwarding_Unit(
    input WE_EX, WE_MEM, WE_WB,
    input [3:0] Rs, Rd_EX, Rd_MEM, Rd_WB,
    output reg [1:0] Forward
);

    always @(*) begin
        if ((Rs != 0) && (Rs == Rd_EX) && WE_EX)
            Forward = 2'b01; // Forward from EX stage
        else if ((Rs != 0) && (Rs == Rd_MEM) && WE_MEM)
            Forward = 2'b10; // Forward from MEM stage
        else if ((Rs != 0) && (Rs == Rd_WB) && WE_WB)
            Forward = 2'b11; // Forward from WB stage
        else
            Forward = 2'b00; // No forwarding needed
    end

endmodule
////////
`timescale 1ns/1ps

module tb_Forwarding_Unit();

    // Inputs
    reg WE_EX, WE_MEM, WE_WB;
    reg [3:0] Rs;
    reg [3:0] Rd_EX, Rd_MEM, Rd_WB;

    // Output
    wire [1:0] Forward;

    // Instantiate the Unit Under Test (UUT)
    Forwarding_Unit uut (
        .WE_EX(WE_EX), .WE_MEM(WE_MEM), .WE_WB(WE_WB),
        .Rs(Rs),
        .Rd_EX(Rd_EX), .Rd_MEM(Rd_MEM), .Rd_WB(Rd_WB),
        .Forward(Forward)
    );

    initial begin
        $display("==== Forwarding Unit Test ====");

        // Test Case 1: Forward from EX
        Rs = 4'd5; Rd_EX = 4'd5; Rd_MEM = 4'd0; Rd_WB = 4'd0;
        WE_EX = 1; WE_MEM = 0; WE_WB = 0;
        #10 $display("EX Forward: Rs=5, Rd_EX=5 => Forward = %b (Expected: 01)", Forward);

        // Test Case 2: Forward from MEM
        Rs = 4'd6; Rd_EX = 4'd0; Rd_MEM = 4'd6; Rd_WB = 4'd0;
        WE_EX = 0; WE_MEM = 1; WE_WB = 0;
        #10 $display("MEM Forward: Rs=6, Rd_MEM=6 => Forward = %b (Expected: 10)", Forward);

        // Test Case 3: Forward from WB
        Rs = 4'd7; Rd_EX = 4'd0; Rd_MEM = 4'd0; Rd_WB = 4'd7;
        WE_EX = 0; WE_MEM = 0; WE_WB = 1;
        #10 $display("WB Forward: Rs=7, Rd_WB=7 => Forward = %b (Expected: 11)", Forward);

        // Test Case 4: No forwarding
        Rs = 4'd8; Rd_EX = 4'd1; Rd_MEM = 4'd2; Rd_WB = 4'd3;
        WE_EX = 1; WE_MEM = 1; WE_WB = 1;
        #10 $display("No Forward: Rs=8, != Rd_X => Forward = %b (Expected: 00)", Forward);

        // Test Case 5: Rs == 0 => No forwarding even if Rd matches
        Rs = 4'd0; Rd_EX = 4'd0; Rd_MEM = 4'd0; Rd_WB = 4'd0;
        WE_EX = 1; WE_MEM = 1; WE_WB = 1;
        #10 $display("Rs = 0 (ignored): Forward = %b (Expected: 00)", Forward);

        $display("==== Test Complete ====");
        $finish;
    end

endmodule