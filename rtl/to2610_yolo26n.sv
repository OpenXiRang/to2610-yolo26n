`timescale 1ns/1ps

module to2610_yolo26n #(
  parameter int QUANT_BITS  = 8,
  parameter int PORT_MODE   = 2,
  parameter int WEIGHT_MODE = 1
)(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        cfg_we,
  input  logic [5:0]  cfg_addr,
  input  logic signed [7:0] cfg_wdata,
  input  logic        act_we,
  input  logic [3:0]  act_addr,
  input  logic signed [7:0] act_wdata,
  input  logic        start_i,
  output logic        busy_o,
  output logic        done_o,
  output logic        out_valid_o,
  output logic [5:0]  out_idx_o,
  output logic signed [7:0] out_data_o
);
  yolo26n_core #(
    .QUANT_BITS(QUANT_BITS),
    .PORT_MODE(PORT_MODE),
    .WEIGHT_MODE(WEIGHT_MODE)
  ) u_yolo (.*);
endmodule
