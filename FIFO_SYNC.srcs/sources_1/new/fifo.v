`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/12/2025 10:39:29 PM
// Design Name: 
// Module Name: fifo
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module fifo #(parameter FIFO_DEPTH=8,FIFO_WIDTH=32)(
input clk,reset,cs,wr_en,rd_en,
input [FIFO_WIDTH-1:0] data_in,
output full,empty,
output reg[FIFO_WIDTH-1:0] data_out
    );
   localparam FIFO_BITS=$clog2(FIFO_DEPTH);
   
   reg [FIFO_WIDTH-1:0] fifo[FIFO_DEPTH-1:0];
   
   reg [FIFO_BITS:0] wr_ptr;
   reg [FIFO_BITS:0] rd_ptr;
   
   // write operation
   always @(posedge clk, negedge reset) begin
   if(!reset)
   wr_ptr<=0;
   else 
   if(cs && wr_en && !full) begin
   fifo[wr_ptr[FIFO_BITS-1:0]]<=data_in;
   wr_ptr<=wr_ptr+1;
   end
   end
   
   always @(posedge clk, negedge reset) begin
   if(!reset) 
   rd_ptr<=0;
   else
   if(cs && rd_en && !empty) begin
   data_out<=fifo[rd_ptr[FIFO_BITS-1:0]];
   rd_ptr<=rd_ptr+1;
   end 
   end
   
   assign empty= (rd_ptr==wr_ptr);
   assign full=(rd_ptr=={~wr_ptr[3],wr_ptr[2:0]});
   
    
    
endmodule
