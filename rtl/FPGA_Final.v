module FPGA_Final #(parameter CLOCK_HZ=50000000,
    parameter DEBOUNCE_CYCLES=CLOCK_HZ/100)( // Nominal 10 ms debounce
    input CLOCK_50, input [1:0] SW, input [3:0] KEY,
    output [9:0] LEDR, output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5);
    wire rst_n, start_press, hit_press, pause_press; wire [1:0] difficulty;
    wire [3:0] position, ram_address, ram_data, target;
    wire position_clear, position_enable, round_clear, round_enable, ram_wren;
    wire [3:0] score_tens, score_ones;
    wire score_clear, score_enable, hit_match, hit_error;
    wire [31:0] move_period; // Selected period in clock cycles
    wire move_tick, move_clear, move_run, feedback_done, feedback_run;
    wire blink_phase, led_visible; wire [2:0] display_mode;
    wire [19:0] message; // Four 5-bit display symbols
    reset_sync reset_module(.clk(CLOCK_50),.reset_key_n(KEY[3]),.rst_n(rst_n));
    switch_sync switch_module(.clk(CLOCK_50),.rst_n(rst_n),.SW(SW),
        .difficulty(difficulty)); // Synchronize difficulty selection
    button_debounce #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) hit_button(
        .clk(CLOCK_50),.rst_n(rst_n),.key_n(KEY[0]),.press(hit_press));
    button_debounce #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) start_button(
        .clk(CLOCK_50),.rst_n(rst_n),.key_n(KEY[1]),.press(start_press));
    button_debounce #(.DEBOUNCE_CYCLES(DEBOUNCE_CYCLES)) pause_button(
        .clk(CLOCK_50),.rst_n(rst_n),.key_n(KEY[2]),.press(pause_press));
    counter4 #(.DOWN(1),.MAX_COUNT(4'd9),.RESET_VALUE(4'd9))
        led_position_counter(.clk(CLOCK_50),.rst_n(rst_n),
        .clear(position_clear),.enable(position_enable),.count(position));
    counter4 #(.DOWN(0),.MAX_COUNT(4'd15),.RESET_VALUE(4'd0))
        round_counter(.clk(CLOCK_50),.rst_n(rst_n),
        .clear(round_clear),.enable(round_enable),.count(ram_address));
    target_sequence target_generator(.address(ram_address),.data(ram_data));
    ram_memory target_ram(.clk(CLOCK_50),.wren(ram_wren),
        .address(ram_address),.data(ram_data),.q(target));
    error_detector comparator(.position(position),.target(target),
        .match(hit_match),.error(hit_error));
    bcd_counter score_counter(.clk(CLOCK_50),.rst_n(rst_n),
        .clear(score_clear),.enable(score_enable),.tens(score_tens),.ones(score_ones));
    speed_mux #(.CLOCK_HZ(CLOCK_HZ)) speed_selector( // Select LED movement speed
        .difficulty(difficulty),.move_period(move_period));
    message_mux message_selector(.mode(display_mode),.target(target),.message(message));
    real_timer #(.CLEAR_WHEN_DISABLED(0),.RESET_PHASE(0)) movement_timer(
        .clk(CLOCK_50),.rst_n(rst_n),.clear(move_clear),.enable(move_run),
        .period(move_period),.tick(move_tick),.phase()); // Movement clock enable
    real_timer #(.CLEAR_WHEN_DISABLED(1),.RESET_PHASE(0)) feedback_timer(
        .clk(CLOCK_50),.rst_n(rst_n),.clear(1'b0),.enable(feedback_run),
        .period(CLOCK_HZ+CLOCK_HZ/2),.tick(feedback_done),.phase());
    real_timer #(.CLEAR_WHEN_DISABLED(1),.RESET_PHASE(1)) blink_timer(
        .clk(CLOCK_50),.rst_n(rst_n),.clear(1'b0),.enable(led_visible),
        .period(CLOCK_HZ/4),.tick(),.phase(blink_phase));
    led_decoder led_output(.position(position),.target(target),
        .visible(led_visible),.target_blink(blink_phase),.LEDR(LEDR));
    game_fsm controller(.clk(CLOCK_50),.rst_n(rst_n), // Main game controller
        .start_press(start_press),.hit_press(hit_press),.pause_press(pause_press),
        .ram_address(ram_address),.hit_match(hit_match),.hit_error(hit_error),
        .move_tick(move_tick),.feedback_done(feedback_done),.ram_wren(ram_wren),
        .round_clear(round_clear),.round_enable(round_enable),
        .position_clear(position_clear),.position_enable(position_enable),
        .score_clear(score_clear),.score_enable(score_enable),
        .move_clear(move_clear),.move_run(move_run),.feedback_run(feedback_run),
        .led_visible(led_visible),.display_mode(display_mode));
    seven_seg_decoder decoder0(.symbol({1'b0,score_ones}),.HEX(HEX0));
    seven_seg_decoder decoder1(.symbol({1'b0,score_tens}),.HEX(HEX1));
    seven_seg_decoder decoder2(.symbol(message[4:0]),.HEX(HEX2));
    seven_seg_decoder decoder3(.symbol(message[9:5]),.HEX(HEX3));
    seven_seg_decoder decoder4(.symbol(message[14:10]),.HEX(HEX4));
    seven_seg_decoder decoder5(.symbol(message[19:15]),.HEX(HEX5));
endmodule
