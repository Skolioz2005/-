`timescale 1ns / 1ps

module clk_div# (MOD = 8) (
input wire clk,
output reg out
);
    wire [$clog2(MOD) - 1:0] out_count;
    initial
    out = 0;
    Counter#(.mod(MOD)) counter2(.clk(clk), .dir(0), .out(out_count));
    always@(negedge clk)
    begin
    if(out_count == 0)
    out <= ~out;
    end
endmodule
