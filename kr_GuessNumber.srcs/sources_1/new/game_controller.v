// game_controller.v
module game_controller(
    input wire clk,
    input wire reset_n,
    input wire start_game,
    input wire [9:0] user_guess,  // 10 бит для диапазона 0-1024
    input wire guess_submit,
    input wire [31:0] random_in,
    input wire random_valid,
    output reg [9:0] target_number,
    output reg [2:0] attempts_left,
    output reg game_active,
    output reg [1:0] game_state,  // 0: idle, 1: playing, 2: win, 3: lose
    output reg [3:0] hint,        // 0: no hint, 1: higher, 2: lower
    output reg display_number,
    output reg green_led,
    output reg red_led
);

    // Parameters
    parameter MAX_ATTEMPTS = 4 ;
    parameter MIN_RANGE = 0;
    parameter MAX_RANGE = 1024;  // 2^10
    
    // Internal signals
    reg [9:0] generated_number;
    reg number_generated;
    reg waiting_for_random;
    
    // States
    localparam IDLE = 2'b00;
    localparam PLAYING = 2'b01;
    localparam WIN = 2'b10;
    localparam LOSE = 2'b11;
    
    initial begin
        green_led <= 0;
        red_led <= 0;
    end
    // Game logic
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            target_number <= 0;
            attempts_left <= MAX_ATTEMPTS;
            game_active <= 0;
            game_state <= IDLE;
            hint <= 0;
            display_number <= 0;
            generated_number <= 0;
            number_generated <= 0;
            waiting_for_random <= 0;
        end else begin
            case (game_state)
                IDLE: begin
                    attempts_left <= MAX_ATTEMPTS;
                    game_active <= 0;
                    hint <= 0;
                    display_number <= 0;
                    number_generated <= 0;
                    
                    if (start_game && !waiting_for_random && (user_guess == 0)) begin
                        waiting_for_random <= 1;
                        game_state <= IDLE;  // Ожидаем генерации числа
                    end
                end
                
                PLAYING: begin
                    game_active <= 1;
                    display_number <= 0;
                    
                    if (guess_submit && attempts_left > 0) begin
                        if (user_guess == target_number) begin
                            // Win condition
                            game_state <= WIN;
                            display_number <= 1;
                        end else begin
                            // Wrong guess
                            attempts_left <= attempts_left - 1;
                            red_led <= 1;
                            green_led <= 0;
                            // Provide hint
                            if (user_guess < target_number) begin
                                hint <= 2'b01;  // higher
                            end else begin
                                hint <= 2'b10;  // lower
                            end
                            
                            // Check if out of attempts
                            if (attempts_left == 1) begin
                                game_state <= LOSE;
                                display_number <= 1;
                            end
                        end
                    end
                end
                
                WIN: begin
                    red_led <= 0;
                    green_led <= 1;
                    game_active <= 0;
                    display_number <= 1;
                    hint <= 0;
                    
                    if (start_game) begin
                        game_state <= IDLE;
                        waiting_for_random <= 0;
                    end
                end
                
                LOSE: begin
                    red_led <= 1;
                    green_led <= 0;
                    game_active <= 0;
                    display_number <= 1;
                    hint <= 0;
                    
                    if (start_game) begin
                        game_state <= IDLE;
                        waiting_for_random <= 0;
                    end
                end
            endcase
            
            // Handle random number generation
            if (waiting_for_random && random_valid && (user_guess == 0)) begin
                // Scale random number to our range (0-1024)
                target_number <= random_in % (MAX_RANGE + 1);
                number_generated <= 1;
                waiting_for_random <= 0;
                game_state <= PLAYING;
            end
        end
    end

endmodule