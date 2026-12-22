module bcd_counter(input clk, rst_n, clear, enable,
    output reg [3:0] tens, ones);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin tens <= 4'd0; ones <= 4'd0; end
        else if (clear) begin tens <= 4'd0; ones <= 4'd0; end
        else if (enable) begin // Count only on a correct hit
            if ((tens == 4'd9) && (ones == 4'd9)) begin
                tens <= 4'd9; ones <= 4'd9; // Saturate score at 99
            end else if (ones == 4'd9) begin
                ones <= 4'd0; tens <= tens + 4'd1; // Carry to tens
            end else ones <= ones + 4'd1; // Increment ones
        end
    end
endmodule
