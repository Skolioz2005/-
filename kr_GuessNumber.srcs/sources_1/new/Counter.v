`timescale 1ns / 1ps

module Counter#(step = 1, mod = 16)(
input wire dir,
input wire clk,
output reg [$clog2(mod) - 1:0] out
);
initial
    out = 0;
    always@(posedge clk)
    begin
    if (dir == 0)
    out <= (out + step) % mod;
    else
    out <= (out - step) % mod;
end
endmodule
