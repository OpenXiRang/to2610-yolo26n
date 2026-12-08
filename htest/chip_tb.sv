`timescale 1ns/1ps
module chip_tb;
  logic clk = 0;
  logic rst_n = 0;
  logic cfg_we = 0;
  logic [5:0] cfg_addr = 0;
  logic signed [7:0] cfg_wdata = 0;
  logic act_we = 0;
  logic [3:0] act_addr = 0;
  logic signed [7:0] act_wdata = 0;
  logic start_i = 0;
  logic busy_o, done_o, out_valid_o;
  logic [5:0] out_idx_o;
  logic signed [7:0] out_data_o;

  always #5 clk <= ~clk;

  to2610_yolo26n dut (.*);

  logic [7:0] act_vec [0:15];
  logic [7:0] wgt_vec [0:35];
  logic [7:0] gld_vec [0:63];
  int errors = 0;
  int seen = 0;

  initial begin
    $readmemh("act.hex", act_vec);
    $readmemh("weights.hex", wgt_vec);
    $readmemh("golden.hex", gld_vec);

    for (int i = 0; i < 16; i++) begin
      @(negedge clk);
      act_we = 1; act_addr = i[3:0]; act_wdata = signed'(act_vec[i]);
      @(posedge clk);
    end
    act_we = 0;
    for (int i = 0; i < 36; i++) begin
      @(negedge clk);
      cfg_we = 1; cfg_addr = i[5:0]; cfg_wdata = signed'(wgt_vec[i]);
      @(posedge clk);
    end
    cfg_we = 0;

    @(negedge clk);
    rst_n = 1;
    @(negedge clk);
    start_i = 1;
    @(posedge clk);
    @(negedge clk);
    start_i = 0;

    for (int cyc = 0; cyc < 5000; cyc++) begin
      @(posedge clk);
      if (out_valid_o) begin
        seen++;
        if (out_data_o !== signed'(gld_vec[out_idx_o])) errors++;
      end
      if (done_o && !busy_o) break;
    end

    if (seen !== 64 || errors !== 0) begin
      $display("FAIL to2610-yolo26n seen=%0d errors=%0d", seen, errors);
      $finish(1);
    end
    $display("PASS to2610-yolo26n: MPC-Frame 64/64 INT8 bit-exact");
    $finish(0);
  end
endmodule
