module error_detector(input [3:0] position, target,
    output match, error);
    wire e0,e1,e2,e3; // One mismatch signal per bit
    xor XOR0(e0,position[0],target[0]);
    xor XOR1(e1,position[1],target[1]);
    xor XOR2(e2,position[2],target[2]);
    xor XOR3(e3,position[3],target[3]);
    or OR0(error,e0,e1,e2,e3); // Any unequal bit means error
    not NOT0(match,error); // Match when no error
endmodule
