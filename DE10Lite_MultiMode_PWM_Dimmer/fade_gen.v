module fade_gen (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick,        // slow tick
    output reg [6:0]  duty_fade    
);
    reg dir; // 0=up, 1=down

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            duty_fade <= 7'd0;
            dir       <= 1'b0;
        end else if (tick) begin
            if (!dir) begin
                if (duty_fade >= 7'd99) begin
                    duty_fade <= 7'd99;
                    dir       <= 1'b1;
                end else begin
                    duty_fade <= duty_fade + 1'b1;
                end
            end else begin
                if (duty_fade == 7'd0) begin
                    duty_fade <= 7'd0;
                    dir       <= 1'b0;
                end else begin
                    duty_fade <= duty_fade - 1'b1;
                end
            end
        end
    end
endmodule
