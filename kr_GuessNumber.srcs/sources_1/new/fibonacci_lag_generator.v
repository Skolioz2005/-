// fibonacci_lag_generator.v
module fibonacci_lag_generator(
    input wire clk,
    input wire reset_n,
    input wire enable,
    output reg [31:0] random_out,
    output reg valid_out
);

    // Состояние генератора (17 регистров для запаздывания)
    reg [31:0] state [0:16];
    reg [4:0] index;
    
    // Инициализация начальных значений
    integer i;
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            for (i = 0; i < 17; i = i + 1) begin
                state[i] <= i * 1103515245 + 12345;
            end
            index <= 0;
            random_out <= 0;
            valid_out <= 0;
        end else if (enable) begin
            // Генератор Фибоначчи с запаздыванием: x_n = (x_{n-5} + x_{n-17}) mod 2^31
            state[index] <= (state[(index + 12) % 17] + state[index]) % (2**31);
            random_out <= state[index];
            index <= (index + 1) % 17;
            valid_out <= 1;
        end else begin
            valid_out <= 0;
        end
    end

endmodule