module fir_filter #(
  parameter int P_TAP_N        = 32,
  parameter int P_X_W          = 16,
  parameter int P_C_W          = 16,
  parameter int P_Y_W          = 32,
  parameter int P_OUT_SHIFT    = 0,
  parameter int P_PIPE_STAGE_N = $clog2(P_TAP_N) + 2,
  parameter bit [P_PIPE_STAGE_N-1:0] P_PIPE_MASK = '0
) (
  input  logic                              i_clk,
  input  logic signed [P_X_W-1:0]           i_x,
  input  logic signed [P_TAP_N*P_C_W-1:0]   i_c,
  output logic signed [P_Y_W-1:0]           o_y
);

  localparam int LP_TREE_LEVELS = $clog2(P_TAP_N);
  localparam int LP_TREE_IN_N   = 1 << LP_TREE_LEVELS;
  localparam int LP_PROD_W      = P_X_W + P_C_W;
  localparam int LP_ACC_W       = LP_PROD_W + LP_TREE_LEVELS;
  localparam int LP_ROUND_W     = LP_ACC_W + 1;

  initial begin
    if (P_TAP_N < 1) begin
      $error("P_TAP_N must be greater than zero");
    end

    if (P_PIPE_STAGE_N != (LP_TREE_LEVELS + 2)) begin
      $error("P_PIPE_STAGE_N must be $clog2(P_TAP_N) + 2");
    end

    if (P_OUT_SHIFT < 0 || P_OUT_SHIFT >= LP_ACC_W) begin
      $error("P_OUT_SHIFT must be in the range 0..LP_ACC_W-1");
    end
  end

  logic signed [P_X_W-1:0] x_delay_q [P_TAP_N-1:0];

  always_ff @(posedge i_clk) begin
    x_delay_q[0] <= i_x;

    for (int tap_idx = 1; tap_idx < P_TAP_N; tap_idx++) begin
      x_delay_q[tap_idx] <= x_delay_q[tap_idx-1];
    end
  end

  logic signed [P_C_W-1:0]    coeff_data [LP_TREE_IN_N-1:0];
  logic signed [LP_ACC_W-1:0] tree_stage_d    [0:LP_TREE_LEVELS][LP_TREE_IN_N-1:0];
  logic signed [LP_ACC_W-1:0] tree_stage_q    [0:LP_TREE_LEVELS][LP_TREE_IN_N-1:0];
  logic signed [LP_ACC_W-1:0] tree_stage_data [0:LP_TREE_LEVELS][LP_TREE_IN_N-1:0];

  genvar gen_stage_idx;
  generate
    for (gen_stage_idx = 0; gen_stage_idx < LP_TREE_IN_N; gen_stage_idx++) begin : gen_products
      if (gen_stage_idx < P_TAP_N) begin : gen_real_product
        assign coeff_data[gen_stage_idx] = i_c[gen_stage_idx*P_C_W +: P_C_W];
        assign tree_stage_d[0][gen_stage_idx] =
            $signed(x_delay_q[gen_stage_idx]) * $signed(coeff_data[gen_stage_idx]);
      end else begin : gen_zero_product
        assign coeff_data[gen_stage_idx] = '0;
        assign tree_stage_d[0][gen_stage_idx] = '0;
      end

      if (P_PIPE_MASK[0]) begin : gen_product_pipe
        always_ff @(posedge i_clk) begin
          tree_stage_q[0][gen_stage_idx] <= tree_stage_d[0][gen_stage_idx];
        end

        assign tree_stage_data[0][gen_stage_idx] = tree_stage_q[0][gen_stage_idx];
      end else begin : gen_no_product_pipe
        assign tree_stage_data[0][gen_stage_idx] = tree_stage_d[0][gen_stage_idx];
      end
    end
  endgenerate

  genvar gen_level_idx;
  genvar gen_node_idx;
  generate
    for (gen_level_idx = 1; gen_level_idx <= LP_TREE_LEVELS; gen_level_idx++) begin : gen_adder_level
      localparam int LP_NODE_N = LP_TREE_IN_N >> gen_level_idx;

      for (gen_node_idx = 0; gen_node_idx < LP_TREE_IN_N; gen_node_idx++) begin : gen_adder_node
        if (gen_node_idx < LP_NODE_N) begin : gen_real_adder
          assign tree_stage_d[gen_level_idx][gen_node_idx] =
              tree_stage_data[gen_level_idx-1][2*gen_node_idx]
            + tree_stage_data[gen_level_idx-1][2*gen_node_idx+1];
        end else begin : gen_unused_adder
          assign tree_stage_d[gen_level_idx][gen_node_idx] = '0;
        end

        if (P_PIPE_MASK[gen_level_idx]) begin : gen_sum_pipe
          always_ff @(posedge i_clk) begin
            tree_stage_q[gen_level_idx][gen_node_idx] <=
                tree_stage_d[gen_level_idx][gen_node_idx];
          end

          assign tree_stage_data[gen_level_idx][gen_node_idx] =
              tree_stage_q[gen_level_idx][gen_node_idx];
        end else begin : gen_no_sum_pipe
          assign tree_stage_data[gen_level_idx][gen_node_idx] =
              tree_stage_d[gen_level_idx][gen_node_idx];
        end
      end
    end
  endgenerate

  logic signed [LP_ROUND_W-1:0] acc_ext;
  logic signed [LP_ROUND_W-1:0] rounded;
  logic signed [P_Y_W-1:0]      y_d;
  logic signed [P_Y_W-1:0]      y_q;

  assign acc_ext = {{(LP_ROUND_W-LP_ACC_W){tree_stage_data[LP_TREE_LEVELS][0][LP_ACC_W-1]}},
                    tree_stage_data[LP_TREE_LEVELS][0]};

  generate
    if (P_OUT_SHIFT == 0) begin : gen_no_round_shift
      assign rounded = acc_ext;
    end else begin : gen_round_shift
      logic signed [LP_ROUND_W-1:0] round_bias;

      assign round_bias = {{(LP_ROUND_W-P_OUT_SHIFT){1'b0}},
                           1'b1,
                           {(P_OUT_SHIFT-1){1'b0}}};
      assign rounded = acc_ext[LP_ROUND_W-1] ? ((acc_ext - round_bias) >>> P_OUT_SHIFT)
                                             : ((acc_ext + round_bias) >>> P_OUT_SHIFT);
    end
  endgenerate

  generate
    if (P_Y_W >= LP_ROUND_W) begin : gen_widen_output
      assign y_d = {{(P_Y_W-LP_ROUND_W){rounded[LP_ROUND_W-1]}}, rounded};
    end else begin : gen_saturate_output
      localparam int LP_HIGH_W = LP_ROUND_W - P_Y_W + 1;

      logic [LP_HIGH_W-1:0] high_bits;
      logic                 pos_overflow;
      logic                 neg_overflow;

      assign high_bits    = rounded[LP_ROUND_W-1:P_Y_W-1];
      assign pos_overflow = !rounded[LP_ROUND_W-1] && |high_bits[LP_HIGH_W-2:0];
      assign neg_overflow =  rounded[LP_ROUND_W-1] && !(&high_bits[LP_HIGH_W-2:0]);

      assign y_d = pos_overflow ? {1'b0, {(P_Y_W-1){1'b1}}} :
                   neg_overflow ? {1'b1, {(P_Y_W-1){1'b0}}} :
                                  rounded[P_Y_W-1:0];
    end
  endgenerate

  generate
    if (P_PIPE_MASK[LP_TREE_LEVELS+1]) begin : gen_output_pipe
      always_ff @(posedge i_clk) begin
        y_q <= y_d;
      end

      assign o_y = y_q;
    end else begin : gen_no_output_pipe
      assign o_y = y_d;
    end
  endgenerate

endmodule
