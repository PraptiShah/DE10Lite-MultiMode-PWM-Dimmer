module pwm_core #(
    parameter CTR_WIDTH = 16
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire [6:0]  duty_pct,   // 0..99
    input  wire        tick_pwm,   // tick for PWM counter
    output reg         pwm_out
);
    localparam integer MAX = (1 << CTR_WIDTH) - 1;

    reg [CTR_WIDTH-1:0] ctr;

    wire [CTR_WIDTH+6:0] mult   = duty_pct * MAX;
    wire [CTR_WIDTH-1:0] thresh = mult / 100;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ctr     <= {CTR_WIDTH{1'b0}};
            pwm_out <= 1'b0;
        end else if (tick_pwm) begin
            ctr     <= ctr + 1'b1;
            pwm_out <= (ctr < thresh);
        end
    end
endmodule
