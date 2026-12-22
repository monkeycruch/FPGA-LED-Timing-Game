module target_sequence(input [3:0] address, output reg [3:0] data);
    always @(*) begin // Combinational target lookup
        case (address) // Select target using address
            4'd0: data=4'd4;   4'd1: data=4'd7;
            4'd2: data=4'd2;   4'd3: data=4'd6;
            4'd4: data=4'd3;   4'd5: data=4'd8;
            4'd6: data=4'd5;   4'd7: data=4'd1;
            4'd8: data=4'd9;   4'd9: data=4'd0;
            4'd10: data=4'd6;  4'd11: data=4'd4;
            4'd12: data=4'd8;  4'd13: data=4'd2;
            4'd14: data=4'd5;  4'd15: data=4'd7;
            default: data=4'd4;
        endcase
    end
endmodule
