`timescale 1ns / 1ps

module main(
    input CLK100MHZ,
    input PS2_dat, PS2_clk,
    output [7:0] AN,
    output [6:0] SEG,
    output LED16_G, 
    output LED16_R
);

// Модуль управления PS/2 
PS2_Manager ps2_manager(
.clk(CLK100MHZ),
.PS2_dat(PS2_dat),
.PS2_clk(PS2_clk),
.R_O(key_ready),
.out(result),
.flags(key_flags)
);
    wire key_ready;
    reg clk;
    reg reset_n;
    wire [9:0] result;
    reg guess_submit;
    reg [31:0] shift_register;
    reg [7:0] an_mask;

    
    wire [9:0] target_number_out;
    wire [3:0] attempts_left_out;
    wire game_active_out;
    wire [1:0] game_state_out;
    wire [3:0] hint_out;
    wire display_number_out;
    wire [9:0] current_random_out;
   
initial
begin
  reset_n <= 0;
  an_mask <= 8'b11111111;
end

   // assign attempts_left_out = attempts_left_out;

    always @(posedge CLK100MHZ) 
    begin
        reset_n <=1;
        shift_register <= {4'b1111,attempts_left_out};//attempts_left_out,28'b0000000000000000000000000000,hint_out};   
        an_mask[7:0] <= {an_mask[5:0],2'b00};        //an_mask[0] <= 1'b0;
        
    end
    
 
    // Instantiate complete system
    guess_number_system uut(
        .clk(CLK100MHZ),
        .reset_n(reset_n),
        .start_game(key_ready),
        .user_guess(result),
        .guess_submit(key_ready),
        .target_number_out(target_number_out),
        .attempts_left_out(attempts_left_out),
        .game_active_out(game_active_out),
        .game_state_out(game_state_out),
        .hint_out(hint_out),
        .display_number_out(display_number_out),
        .current_random_out(current_random_out),
        .red(LED16_R),
        .green(LED16_G)
    );
    
    clk_div#(.MOD(1000)) clk_div1 (
    .clk(clk),
    .out(clk_div_out)
);
    
    SevenSegmentLED seg(
    .clk(clk_div_out),
    .RESET(1'b0),
    .NUMBER(shift_register),
    .AN_MASK(an_mask),
    .AN(AN),
    .SEG(SEG)
);

endmodule
