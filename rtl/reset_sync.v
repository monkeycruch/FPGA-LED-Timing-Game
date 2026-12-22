module reset_sync(input clk, reset_key_n, output rst_n);
    reg stage1, stage2; // Two-stage reset synchronizer
    always @(posedge clk or negedge reset_key_n) begin
        if (!reset_key_n) begin stage1<=1'b0; stage2<=1'b0; end
        else begin stage1<=1'b1; stage2<=stage1; end
    end
    assign rst_n=stage2; // Synchronized active-low reset
endmodule
