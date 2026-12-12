module dma(input logic clk,reset,start,input logic [5:0] src,dst,input logic [6:0] count,output logic busy,done,error,output logic [5:0] rd_addr,wr_addr,output logic wr_en,input logic [31:0] rd_data,output logic [31:0] wr_data);
logic [6:0] remaining;
assign wr_en=busy;
assign wr_data=rd_data;
always_ff @(posedge clk) begin
 if(reset) begin busy<=0;done<=0;error<=0;remaining<=0;rd_addr<=0;wr_addr<=0;end
 else if(busy) begin
  if(remaining==1) begin busy<=0;done<=1;remaining<=0;end
  else begin remaining<=remaining-1;rd_addr<=rd_addr+1;wr_addr<=wr_addr+1;end
 end else if(start) begin
  done<=0;error<=0;
  if(count==0 || {2'b0,src}+{1'b0,count}>8'd64 || {2'b0,dst}+{1'b0,count}>8'd64 || (dst>src && {2'b0,dst}<{2'b0,src}+{1'b0,count})) error<=1;
  else begin busy<=1;remaining<=count;rd_addr<=src;wr_addr<=dst;end
 end
end
endmodule
