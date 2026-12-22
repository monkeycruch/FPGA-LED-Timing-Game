module ram_memory(input clk, wren, input [3:0] address, data,
    output reg [3:0] q);
    (* ramstyle = "M10K" *) reg [3:0] memory [0:15]; // Request embedded memory
    always @(posedge clk) begin // Clocked single-port RAM
        if (wren) memory[address] <= data; // Write selected address
        else q <= memory[address]; // Read into registered output
    end
endmodule
