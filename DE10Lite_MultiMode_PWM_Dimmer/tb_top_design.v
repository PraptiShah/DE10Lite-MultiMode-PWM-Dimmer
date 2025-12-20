`timescale 1ns/1ps

module tb_top_de10lite;

  reg        CLK50   = 1'b0;
  reg        RESET_N = 1'b0;
  reg [5:0]  SW      = 6'b000000;

  wire [1:0] LEDR;
  wire [7:0] HEX0;
  wire [7:0] HEX1;

  always #10 CLK50 = ~CLK50; // 50MHz

  top_de10lite uut (
    .CLK50(CLK50),
    .RESET_N(RESET_N),
    .SW(SW),
    .LEDR(LEDR),
    .HEX0(HEX0),
    .HEX1(HEX1)
  );

  initial begin
    RESET_N = 1'b0;
    #200;
    RESET_N = 1'b1;

    #500;

    SW[5:4] = 2'b00;
    SW[3:0] = 4'd0;  #1_000_000;
    SW[3:0] = 4'd5;  #1_000_000;
    SW[3:0] = 4'd8;  #1_000_000;

    SW[5:4] = 2'b01;
    #10_000_000;

    SW[5:4] = 2'b10;
    #10_000_000;

    $finish;
  end

endmodule
