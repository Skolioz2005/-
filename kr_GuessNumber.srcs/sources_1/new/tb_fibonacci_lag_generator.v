// tb_fibonacci_lag_generator.v
module tb_fibonacci_lag_generator;

    reg clk;
    reg reset_n;
    reg enable;
    wire [31:0] random_out;
    wire valid_out;
    
    // Instantiate the generator
    fibonacci_lag_generator uut(
        .clk(clk),
        .reset_n(reset_n),
        .enable(enable),
        .random_out(random_out),
        .valid_out(valid_out)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    initial begin
        // Initialize signals
        clk = 0;
        reset_n = 0;
        enable = 0;
        
        // Reset sequence
        #20;
        reset_n = 1;
        #10;
        enable = 1;
        
        // Generate 20 random numbers
        #200;
        
        // Disable and re-enable
        enable = 0;
        #50;
        enable = 1;
        #100;
        
        $display("Fibonacci generator test completed");
        $finish;
    end
    
    // Monitor output
    always @(posedge clk) begin
        if (valid_out) begin
            $display("Time: %0t, Random number: %d", $time, random_out);
        end
    end

endmodule