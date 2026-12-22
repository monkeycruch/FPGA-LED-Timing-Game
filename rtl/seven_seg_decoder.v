module seven_seg_decoder(input [4:0] symbol, output reg [6:0] HEX);
    always @(*) begin // Active-low segment decoding
        case (symbol) // Select numeric or letter pattern
            5'd0: HEX=7'b1000000; // Digit zero
            5'd1: HEX=7'b1111001;
            5'd2: HEX=7'b0100100;
            5'd3: HEX=7'b0110000;
            5'd4: HEX=7'b0011001;
            5'd5: HEX=7'b0010010;
            5'd6: HEX=7'b0000010;
            5'd7: HEX=7'b1111000;
            5'd8: HEX=7'b0000000;
            5'd9: HEX=7'b0010000;
            5'd10: HEX=7'b0001100; // P
            5'd11: HEX=7'b0001000; // A
            5'd12: HEX=7'b0010010; // S
            5'd13: HEX=7'b0001110; // F
            5'd14: HEX=7'b1111001; // I
            5'd15: HEX=7'b1000111; // L
            5'd16: HEX=7'b0101111; // r
            5'd17: HEX=7'b0100001; // d
            5'd18: HEX=7'b0010001; // Y
            5'd19: HEX=7'b0000111; // t
            5'd20: HEX=7'b0111111; // -
            5'd21: HEX=7'b1000001; // U
            5'd31: HEX=7'b1111111; // Blank
            default: HEX=7'b1111111;
        endcase
    end
endmodule
