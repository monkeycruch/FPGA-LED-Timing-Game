module counter4 #(parameter DOWN=0, parameter [3:0] MAX_COUNT=4'd15,
    parameter [3:0] RESET_VALUE=4'd0)(
    input clk, rst_n, clear, enable, output reg [3:0] count);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) count <= RESET_VALUE; // Asynchronous reset
        else if (clear) count <= RESET_VALUE; // Synchronous clear has priority
        else if (enable) begin // Hold count when disabled
            if (DOWN) begin // LED position counts down
                if (count == 4'd0) count <= MAX_COUNT;
                else count <= count - 4'd1;
            end else begin // RAM address counts up
                if (count == MAX_COUNT) count <= 4'd0;
                else count <= count + 4'd1;
            end
        end
    end
endmodule
