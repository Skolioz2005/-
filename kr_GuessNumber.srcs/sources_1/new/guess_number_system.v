// guess_number_system.v
module guess_number_system(
    input wire clk,
    input wire reset_n,
    input wire start_game,
    input wire [9:0] user_guess,
    input wire guess_submit,
    output wire [9:0] target_number_out,
    output wire [2:0] attempts_left_out,
    output wire game_active_out,
    output wire [1:0] game_state_out,
    output wire [1:0] hint_out,
    output wire display_number_out,
    output wire [9:0] current_random_out,
    output wire red, green
);

    // Internal wires
    wire [31:0] random_number;
    wire random_valid;
    wire [9:0] scaled_random;
    wire scaled_valid;
    
    // Instantiate modules
    fibonacci_lag_generator random_gen(
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),  // Always enabled for simplicity
        .random_out(random_number),
        .valid_out(random_valid)
    );
    
    range_controller range_ctrl(
        .clk(clk),
        .reset_n(reset_n),
        .random_value(random_number),
        .random_valid(random_valid),
        .scaled_value(scaled_random),
        .scaled_valid(scaled_valid)
    );
    wire LED16_G, LED16_R;
    
    game_controller game_ctrl(
        .clk(clk),
        .reset_n(reset_n),
        .start_game(start_game),
        .user_guess(user_guess),
        .guess_submit(guess_submit),
        .random_in({22'b0, scaled_random}),  // Extend to 32 bits
        .random_valid(scaled_valid),
        .target_number(target_number_out),
        .attempts_left(attempts_left_out),
        .game_active(game_active_out),
        .game_state(game_state_out),
        .hint(hint_out),
        .display_number(display_number_out),
        .green_led(green),
        .red_led(red)
    );
    
    assign current_random_out = scaled_random;

endmodule