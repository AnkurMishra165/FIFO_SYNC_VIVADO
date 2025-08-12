`timescale 1ns/1ps

module fifo_tb;

  localparam FIFO_DEPTH = 8;
  localparam FIFO_WIDTH = 32;

  reg                   clk = 0;
  reg                   reset;          // active-low async in DUT (0 = reset)
  reg                   cs;
  reg                   wr_en, rd_en;
  reg  [FIFO_WIDTH-1:0] data_in;
  wire [FIFO_WIDTH-1:0] data_out;
  wire                  empty;
  wire                  full;

  integer i;

  fifo #(.FIFO_DEPTH(FIFO_DEPTH), .FIFO_WIDTH(FIFO_WIDTH)) dut (
    .clk(clk),
    .reset(reset),
    .cs(cs),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .full(full),
    .empty(empty),
    .data_out(data_out)
  );

  always #5 clk = ~clk;

  task automatic do_write(input [FIFO_WIDTH-1:0] din);
    begin
      @(posedge clk);
      cs    <= 1'b1;
      wr_en <= 1'b1;
      data_in <= din;
      @(posedge clk);
      wr_en <= 1'b0;
    end
  endtask

  task automatic do_read(output [FIFO_WIDTH-1:0] dout);
    begin
      @(posedge clk);
      cs    <= 1'b1;
      rd_en <= 1'b1;
      @(posedge clk);
      rd_en <= 1'b0;
      dout  = data_out;
    end
  endtask

  initial begin
    cs = 1'b0; wr_en = 1'b0; rd_en = 1'b0; data_in = '0;
    reset = 1'b0;                // assert active-low reset
    repeat (2) @(posedge clk);
    reset = 1'b1;                // deassert reset

    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
      do_write(i + 32'd1);
      $display("[%0t] Wrote %0d, full=%0b empty=%0b", $time, i+1, full, empty);
    end

    do_write(32'hDEAD_BEEF);
    $display("[%0t] Attempted extra write when full=%0b", $time, full);

    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
      reg [FIFO_WIDTH-1:0] dout;
      do_read(dout);
      $display("[%0t] Read %0d, full=%0b empty=%0b", $time, dout, full, empty);
    end

    $display("[%0t] Final flags: full=%0b empty=%0b", $time, full, empty);
    #50 $finish;
  end

  initial begin
    $dumpfile("fifo_tb.vcd");
    $dumpvars(0, fifo_tb);
  end

endmodule

