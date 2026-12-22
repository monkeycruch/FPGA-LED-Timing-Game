module message_mux(input [2:0] mode, input [3:0] target,
    output reg [19:0] message);
    always @(*) begin // Select display message
        case (mode) // Four 5-bit character codes
            3'd0: message={5'd16,5'd17,5'd18,5'd31}; // rdY
            3'd1: message={5'd19,5'd20,5'd0,{1'b0,target}}; // t-0X
            3'd2: message={5'd10,5'd11,5'd12,5'd12}; // PASS
            3'd3: message={5'd13,5'd11,5'd14,5'd15}; // FAIL
            3'd4: message={5'd10,5'd11,5'd21,5'd12}; // PAUS
            3'd5: message={5'd20,5'd20,5'd20,5'd20};
            default: message={5'd31,5'd31,5'd31,5'd31};
        endcase
    end
endmodule
