module switch_sync(input clk, rst_n, input [1:0] SW,
    output reg [1:0] difficulty);
    reg [1:0] stage1; // First synchronization stage
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin stage1<=2'b00; difficulty<=2'b00; end
        else begin stage1<=SW; difficulty<=stage1; end
    end
endmodule
