module clkdiv_tick #(
    parameter DIV = 5000
)(
    input  wire clk,
    input  wire rst_n,
    output reg  tick
);
    localparam integer W = $clog2(DIV);
    reg [W-1:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt  <= 0;
            tick <= 1'b0;
        end else begin
            if (cnt == DIV-1) begin
                cnt  <= 0;
                tick <= 1'b1;
            end else begin
                cnt  <= cnt + 1'b1;
                tick <= 1'b0;
            end
        end
    end
endmodule
