module button_debounce #(parameter DEBOUNCE_CYCLES=500000)(
    input clk, rst_n, key_n, output reg press);
    reg sync0, sync1, stable; // Synchronizer and stable state
    reg [31:0] count; // Debounce duration counter
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin sync0<=1'b0; sync1<=1'b0; end
        else begin sync0<=~key_n; sync1<=sync0; end
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin stable<=1'b0; count<=32'd0; press<=1'b0; end
        else begin
            press<=1'b0; // Default: no press pulse
            if (sync1==stable) count<=32'd0; // No state change: reset count
            else if (count>=DEBOUNCE_CYCLES-1) begin
                stable<=sync1; count<=32'd0;
                if (sync1) press<=1'b1; // Pulse on stable press only
            end else count<=count+32'd1;
        end
    end
endmodule
