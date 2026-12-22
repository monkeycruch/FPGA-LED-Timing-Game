module led_decoder(input [3:0] position, target,
    input visible, target_blink, output [9:0] LEDR);
    wire [9:0] moving_led, target_led; // Separate one-hot LED patterns
    assign moving_led=(position <= 4'd9) ?
        (10'b0000000001 << position) : 10'b0000000000; // Moving LED position
    assign target_led=(target <= 4'd9 && target_blink) ?
        (10'b0000000001 << target) : 10'b0000000000; // Blink stored target
    assign LEDR=visible ? (moving_led | target_led) : 10'b0000000000;
endmodule
