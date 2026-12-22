module game_fsm(input clk, rst_n, start_press, hit_press, pause_press,
    input [3:0] ram_address, input hit_match, hit_error,
    input move_tick, feedback_done,
    output reg ram_wren, round_clear, round_enable,
    output reg position_clear, position_enable, score_clear, score_enable,
    output reg move_clear, move_run, feedback_run, led_visible,
    output reg [2:0] display_mode);
    localparam IDLE=3'd0, INIT_RAM=3'd1, LOAD_TARGET=3'd2,
        RUNNING=3'd3, PAUSED=3'd4, PASS_STATE=3'd5, FAIL_STATE=3'd6;
    reg [2:0] state, next_state; // State and next-state registers
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state<=IDLE;
        else state<=next_state; // Update FSM state on clock edge
    end
    always @(*) begin // Combinational control logic
        next_state=state; ram_wren=0; round_clear=0; round_enable=0;
        position_clear=0; position_enable=0; score_clear=0; score_enable=0;
        move_clear=1; move_run=0; feedback_run=0;
        led_visible=0; display_mode=3'd5;
        case (state) // Control by game state
            IDLE: begin // Reset round and score
                display_mode=3'd0; round_clear=1;
                position_clear=1; score_clear=1;
                if (start_press) next_state=INIT_RAM;
            end
            INIT_RAM: begin // Write all target values
                display_mode=3'd5; ram_wren=1;
                if (ram_address==4'd15) begin
                    round_clear=1; next_state=LOAD_TARGET;
                end else round_enable=1;
            end
            LOAD_TARGET: begin // Allow synchronous RAM read
                display_mode=3'd5; position_clear=1; next_state=RUNNING;
            end
            RUNNING: begin // Move LED and evaluate hit
                display_mode=3'd1; led_visible=1; move_clear=0; move_run=1;
                if (hit_press) begin // Hit has priority over pause
                    if (hit_match) begin score_enable=1; next_state=PASS_STATE; end
                    else if (hit_error) next_state=FAIL_STATE;
                end else if (pause_press) next_state=PAUSED;
                else if (move_tick) position_enable=1;
            end
            PAUSED: begin // Hold position while paused
                display_mode=3'd4; led_visible=1; move_clear=0;
                if (pause_press) next_state=RUNNING;
            end
            PASS_STATE: begin // Display success feedback
                display_mode=3'd2; led_visible=1; feedback_run=1;
                if (feedback_done) begin round_enable=1; next_state=LOAD_TARGET; end
            end
            FAIL_STATE: begin // Display failure feedback
                display_mode=3'd3; led_visible=1; feedback_run=1;
                if (feedback_done) begin round_enable=1; next_state=LOAD_TARGET; end
            end
            default: next_state=IDLE;
        endcase
    end
endmodule
