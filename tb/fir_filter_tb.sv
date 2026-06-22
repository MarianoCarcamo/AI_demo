module fir_filter_tb;

  localparam int P_TAP_N        = 32;
  localparam int P_X_W          = 8;
  localparam int P_C_W          = 8;
  localparam int P_Y_W          = 24;
  localparam int P_OUT_SHIFT    = 0;
  localparam int P_PIPE_STAGE_N = $clog2(P_TAP_N) + 2;
  localparam bit [P_PIPE_STAGE_N-1:0] P_PIPE_MASK = 7'b1011011;
  localparam int LP_LATENCY = popcount(P_PIPE_MASK);
  localparam int LP_CHECK_N = 96;

  logic                            i_clk;
  logic signed [P_X_W-1:0]         i_x;
  logic signed [P_TAP_N*P_C_W-1:0] i_c;
  logic signed [P_Y_W-1:0]         o_y;

  int signed sample_hist_q [P_TAP_N-1:0];
  int signed expected_pipe_q [LP_LATENCY:0];
  int cycle_q;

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

  function automatic int popcount(input bit [P_PIPE_STAGE_N-1:0] value);
    int count;
    begin
      count = 0;

      for (int idx = 0; idx < P_PIPE_STAGE_N; idx++) begin
        count += value[idx];
      end

      return count;
    end
  endfunction

  function automatic int signed coeff_value(input int tap_idx);
    begin
      coeff_value = (tap_idx % 5) - 2;
    end
  endfunction

  function automatic int signed sample_value(input int cycle);
    begin
      sample_value = (cycle % 17) - 8;
    end
  endfunction

  function automatic int signed reference_sum();
    int signed sum;
    begin
      sum = 0;

      for (int tap_idx = 0; tap_idx < P_TAP_N; tap_idx++) begin
        sum += sample_hist_q[tap_idx] * coeff_value(tap_idx);
      end

      return sum;
    end
  endfunction

  initial begin
    i_clk = 1'b0;
    forever #5 i_clk = ~i_clk;
  end

  initial begin
    for (int tap_idx = 0; tap_idx < P_TAP_N; tap_idx++) begin
      i_c[tap_idx*P_C_W +: P_C_W] = coeff_value(tap_idx);
      sample_hist_q[tap_idx] = 0;
    end

    for (int idx = 0; idx <= LP_LATENCY; idx++) begin
      expected_pipe_q[idx] = 0;
    end

    i_x = '0;
    cycle_q = 0;

    repeat (4) @(posedge i_clk);

    for (int cycle = 0; cycle < LP_CHECK_N; cycle++) begin
      i_x = sample_value(cycle);
      @(posedge i_clk);
      #1;

      for (int tap_idx = P_TAP_N-1; tap_idx > 0; tap_idx--) begin
        sample_hist_q[tap_idx] = sample_hist_q[tap_idx-1];
      end
      sample_hist_q[0] = sample_value(cycle);

      for (int idx = LP_LATENCY; idx > 0; idx--) begin
        expected_pipe_q[idx] = expected_pipe_q[idx-1];
      end

      expected_pipe_q[0] = reference_sum();

      if (cycle >= P_TAP_N + LP_LATENCY) begin
        if (o_y !== expected_pipe_q[LP_LATENCY]) begin
          $error("Mismatch at cycle %0d: expected %0d, got %0d",
                 cycle, expected_pipe_q[LP_LATENCY], o_y);
          $finish;
        end
      end
    end

    $display("fir_filter_tb passed");
    $finish;
  end

endmodule
