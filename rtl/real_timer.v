module real_timer #(parameter CLEAR_WHEN_DISABLED=0,
    parameter RESET_PHASE=0)(input clk, rst_n, clear, enable,
    input [31:0] period, output tick, output reg phase);
    reg [31:0] count; // Counts master-clock cycles
    assign tick = rst_n && enable && !clear &&
        ((period <= 32'd1) || (count >= period - 32'd1));
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin count<=32'd0; phase<=RESET_PHASE; end
        else if (clear || (CLEAR_WHEN_DISABLED && !enable)) begin
            count<=32'd0; phase<=RESET_PHASE;
        end else if (enable) begin // Run only while enabled
            if (tick) begin count<=32'd0; phase<=~phase; end
            else count<=count+32'd1;
        end
    end
endmodule
