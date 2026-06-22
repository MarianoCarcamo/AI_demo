module fir_filter_round_sat_tb;

  localparam int P_TAP_N        = 4;
  localparam int P_X_W          = 8;
  localparam int P_C_W          = 8;
  localparam int P_Y_W          = 8;
  localparam int P_OUT_SHIFT    = 2;
  localparam int P_PIPE_STAGE_N = $clog2(P_TAP_N) + 2;
  localparam bit [P_PIPE_STAGE_N-1:0] P_PIPE_MASK = '0;

  logic                            i_clk;
  logic signed [P_X_W-1:0]         i_x;
  logic signed [P_TAP_N*P_C_W-1:0] i_c;
  logic signed [P_Y_W-1:0]         o_y;

  fir_filter #(
    .P_TAP_N        (P_TAP_N),
    .P_X_W          (P_X_W),
    .P_C_W          (P_C_W),
    .P_Y_W          (P_Y_W),
    .P_OUT_SHIFT    (P_OUT_SHIFT),
    .P_PIPE_STAGE_N (P_PIPE_STAGE_N),
    .P_PIPE_MASK    (P_PIPE_MASK)
  ) dut (
    .i_clk (i_clk),
    .i_x   (i_x),
    .i_c   (i_c),
    .o_y   (o_y)
  );

  initial begin
    i_clk = 1'b0;
    forever #5 i_clk = ~i_clk;
  end

  initial begin
    for (int tap_idx = 0; tap_idx < P_TAP_N; tap_idx++) begin
      i_c[tap_idx*P_C_W +: P_C_W] = 8'sd127;
    end

    i_x = 8'sd127;
    repeat (P_TAP_N + 2) @(posedge i_clk);
    #1;

    if (o_y !== 8'sd127) begin
      $error("Positive saturation failed: expected 127, got %0d", o_y);
      $finish;
    end

    i_x = -8'sd128;
    repeat (P_TAP_N + 2) @(posedge i_clk);
    #1;

    if (o_y !== -8'sd128) begin
      $error("Negative saturation failed: expected -128, got %0d", o_y);
      $finish;
    end

    $display("fir_filter_round_sat_tb passed");
    $finish;
  end

endmodule
