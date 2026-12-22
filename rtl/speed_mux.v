module speed_mux #(parameter CLOCK_HZ=50000000)(
    input [1:0] difficulty, output reg [31:0] move_period);
    always @(*) begin // Combinational speed selection
        case (difficulty) // Select interval from switches
            2'b00: move_period=CLOCK_HZ/2; // Easy
            2'b01: move_period=CLOCK_HZ/4; // Medium
            2'b10: move_period=CLOCK_HZ/8; // Hard
            2'b11: move_period=CLOCK_HZ/16; // Expert
            default: move_period=CLOCK_HZ/2;
        endcase
    end
endmodule
