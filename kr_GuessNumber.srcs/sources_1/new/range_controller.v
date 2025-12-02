// range_controller.v
module range_controller(
    input wire clk,
    input wire reset_n,
    input wire [31:0] random_value,
    input wire random_valid,
    output reg [9:0] scaled_value,
    output reg scaled_valid
);

    parameter MIN_RANGE = 0;
    parameter MAX_RANGE = 1024;
    
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            scaled_value <= 0;
            scaled_valid <= 0;
        end else begin
            scaled_valid <= 0;
            
            if (random_valid) begin
                // Scale random value to desired range
                //scaled_value <= MIN_RANGE + (random_value % (MAX_RANGE - MIN_RANGE + 1));
                scaled_value <= random_value % 10;
                scaled_valid <= 1;
            end
        end
    end

endmodule