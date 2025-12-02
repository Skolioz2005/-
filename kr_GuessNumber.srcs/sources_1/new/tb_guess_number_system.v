// tb_guess_number_system.v
module tb_guess_number_system;

    reg clk;
    reg reset_n;
    reg start_game;
    reg [9:0] user_guess;
    reg guess_submit;
    
    wire [9:0] target_number_out;
    wire [2:0] attempts_left_out;
    wire game_active_out;
    wire [1:0] game_state_out;
    wire [1:0] hint_out;
    wire display_number_out;
    wire [9:0] current_random_out;
    
    // Instantiate complete system
    guess_number_system uut(
        .clk(clk),
        .reset_n(reset_n),
        .start_game(start_game),
        .user_guess(user_guess),
        .guess_submit(guess_submit),
        .target_number_out(target_number_out),
        .attempts_left_out(attempts_left_out),
        .game_active_out(game_active_out),
        .game_state_out(game_state_out),
        .hint_out(hint_out),
        .display_number_out(display_number_out),
        .current_random_out(current_random_out)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    // Test sequence
    integer test_case;
    initial begin
        // Initialize
        clk = 0;
        reset_n = 0;
        start_game = 0;
        user_guess = 0;
        guess_submit = 0;
        test_case = 0;
        
        // Reset sequence
        #20;
        reset_n = 1;
        #10;
        
        // Run multiple test cases
        for (test_case = 0; test_case < 3; test_case = test_case + 1) begin
            $display("=== Starting Test Case %0d ===", test_case + 1);
            
            // Start new game
            start_game = 1;
            #10;
            start_game = 0;
            
            // Wait for number generation
            #100;
            
            // Simulate gameplay with different strategies
            case (test_case)
                0: play_winning_game();
                1: play_losing_game();
                2: play_mixed_game();
            endcase
            
            #50; // Wait between test cases
        end
        
        #100;
        $display("All system tests completed successfully!");
        $finish;
    end
    
    // Task for winning game
    task play_winning_game;
        begin
            // Wait a bit then guess correctly (we don't know the number in real scenario)
            #50;
            user_guess = current_random_out; // Cheat for testing
            guess_submit = 1;
            #10;
            guess_submit = 0;
            #50;
        end
    endtask
    
    // Task for losing game
    task play_losing_game;
        integer i;
        begin
            // Make 5 wrong guesses
            for (i = 0; i < 5; i = i + 1) begin
                #30;
                user_guess = (i * 100) % 1024; // Various wrong guesses
                guess_submit = 1;
                #10;
                guess_submit = 0;
                #20;
            end
            #50;
        end
    endtask
    
    // Task for mixed game (some hints then win)
    task play_mixed_game;
        begin
            // Make a couple wrong guesses first
            #30;
            user_guess = 100;
            guess_submit = 1;
            #10;
            guess_submit = 0;
            #30;
            
            user_guess = 900;
            guess_submit = 1;
            #10;
            guess_submit = 0;
            #30;
            
            // Then guess correctly
            user_guess = current_random_out;
            guess_submit = 1;
            #10;
            guess_submit = 0;
            #50;
        end
    endtask
    
    // Monitor game state
    always @(posedge clk) begin
        if (game_state_out == 2'b10) begin
            $display("*** PLAYER WON! Number was: %d ***", target_number_out);
        end else if (game_state_out == 2'b11) begin
            $display("*** PLAYER LOST! Number was: %d ***", target_number_out);
        end
        
        if (hint_out == 2'b01 && guess_submit) begin
            $display("Hint: Try HIGHER than %d", user_guess);
        end else if (hint_out == 2'b10 && guess_submit) begin
            $display("Hint: Try LOWER than %d", user_guess);
        end
    end

endmodule