// tb_game_controller.v
module tb_game_controller;

    reg clk;
    reg reset_n;
    reg start_game;
    reg [9:0] user_guess;
    reg guess_submit;
    reg [31:0] random_in;
    reg random_valid;
    
    wire [9:0] target_number;
    wire [2:0] attempts_left;
    wire game_active;
    wire [1:0] game_state;
    wire [1:0] hint;
    wire display_number;
    
    // Instantiate game controller
    game_controller uut(
        .clk(clk),
        .reset_n(reset_n),
        .start_game(start_game),
        .user_guess(user_guess),
        .guess_submit(guess_submit),
        .random_in(random_in),
        .random_valid(random_valid),
        .target_number(target_number),
        .attempts_left(attempts_left),
        .game_active(game_active),
        .game_state(game_state),
        .hint(hint),
        .display_number(display_number)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Test sequence
    initial begin
        // Initialize
        clk = 0;
        reset_n = 0;
        start_game = 0;
        user_guess = 0;
        guess_submit = 0;
        random_in = 0;
        random_valid = 0;
        
        // Reset
        #20;
        reset_n = 1;
        #10;
        
        // Test 1: Start game and win on first try
        $display("=== Test 1: Win on first try ===");
        start_game = 1;
        #10;
        start_game = 0;
        random_in = 500;  // Fixed number for testing
        random_valid = 1;
        #10;
        random_valid = 0;
        
        // Make correct guess
        #20;
        user_guess = 500;
        guess_submit = 1;
        #10;
        guess_submit = 0;
        #50;
        
        // Test 2: Start new game and test hints
        $display("=== Test 2: Test hints ===");
        start_game = 1;
        #10;
        start_game = 0;
        random_in = 750;
        random_valid = 1;
        #10;
        random_valid = 0;
        
        // Make wrong guesses
        #20;
        user_guess = 500;  // Too low
        guess_submit = 1;
        #10;
        guess_submit = 0;
        #30;
        
        user_guess = 900;  // Too high
        guess_submit = 1;
        #10;
        guess_submit = 0;
        #30;
        
        user_guess = 750;  // Correct
        guess_submit = 1;
        #10;
        guess_submit = 0;
        #50;
        
        // Test 3: Lose by running out of attempts
        $display("=== Test 3: Lose game ===");
        start_game = 1;
        #10;
        start_game = 0;
        random_in = 300;
        random_valid = 1;
        #10;
        random_valid = 0;
        
        // Make 5 wrong guesses
        repeat(5) begin
            #20;
            user_guess = 100;  // Always wrong
            guess_submit = 1;
            #10;
            guess_submit = 0;
            #30;
        end
        
        #100;
        $display("All tests completed");
        $finish;
    end
    
    // Monitor
    always @(posedge clk) begin
        if (uut.game_state == 2'b10) begin
            $display("Game WON! Target number: %d", uut.target_number);
        end else if (uut.game_state == 2'b11) begin
            $display("Game LOST! Target number: %d", uut.target_number);
        end
        
        if (uut.hint == 2'b01) begin
            $display("Hint: Number is HIGHER than %d", user_guess);
        end else if (uut.hint == 2'b10) begin
            $display("Hint: Number is LOWER than %d", user_guess);
        end
    end

endmodule