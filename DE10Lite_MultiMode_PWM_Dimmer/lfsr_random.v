module lfsr_random (
    input  wire      clk,
    input  wire      rst_n,
    input  wire      tick,        // slow tick
    output reg [6:0] duty_rand    // 0..99 only
);
    reg [6:0] lfsr;

    wire feedback = lfsr[6] ^ lfsr[5];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lfsr <= 7'h5A; 
        end else if (tick) begin
            lfsr <= {lfsr[5:0], feedback};
        end
    end

    always @(*) begin
        integer tmp;
        tmp = lfsr;            
        if (tmp >= 100) tmp = tmp - 100; 
        duty_rand = tmp[6:0];  
    end
endmodule
