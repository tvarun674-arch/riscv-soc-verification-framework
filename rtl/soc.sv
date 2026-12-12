module soc(input logic clk, reset, step, irq, input logic [31:0] ins,
input logic [4:0] debug_reg, output logic [31:0] debug_data, pc,
output logic fault, irq_pending);
logic [31:0] regs[0:31], ram[0:63];
logic [31:0] a,b,result,addr;
logic valid;
logic dma_start,dma_busy,dma_done,dma_error,dma_we;
logic [5:0] dma_src,dma_dst,dma_rd,dma_wr;
logic [6:0] dma_count;
logic [31:0] dma_data;
dma engine(clk,reset,dma_start,dma_src,dma_dst,dma_count,dma_busy,dma_done,dma_error,dma_rd,dma_wr,dma_we,ram[dma_rd],dma_data);
assign a=regs[ins[19:15]];
assign b=regs[ins[24:20]];
assign debug_data=regs[debug_reg];
assign addr=a+((ins[6:0]==7'h23)?{{20{ins[31]}},ins[31:25],ins[11:7]}:{{20{ins[31]}},ins[31:20]});
rv32_alu alu(ins,a,b,result,valid);
always_ff @(posedge clk) begin
 if(reset) begin
  pc<=0; fault<=0; irq_pending<=0; dma_start<=0; dma_src<=0; dma_dst<=0; dma_count<=0;
  for(int i=0;i<32;i++) regs[i]<=0;
  for(int i=0;i<64;i++) ram[i]<=0;
 end else begin
  dma_start<=0;
  if(dma_we) ram[dma_wr]<=dma_data;
  if(irq) irq_pending<=1;
  if(step && !dma_busy && !dma_start) begin
   fault<=0;
   pc<=pc+4;
   if(valid) begin
    if(ins[11:7]!=0) regs[ins[11:7]]<=result;
   end else if(ins[6:0]==7'h03 && ins[14:12]==2) begin
    if(addr==32'h110) begin
     if(ins[11:7]!=0) regs[ins[11:7]]<={29'b0,dma_error,dma_done,dma_busy};
    end else if(addr==32'h100) begin
     if(ins[11:7]!=0) regs[ins[11:7]]<={31'b0,irq_pending};
    end else if(addr<256 && addr[1:0]==0) begin
     if(ins[11:7]!=0) regs[ins[11:7]]<=ram[addr[7:2]];
    end else fault<=1;
   end else if(ins[6:0]==7'h23 && ins[14:12]==2) begin
    if(addr==32'h104) dma_src<=b[5:0];
    else if(addr==32'h108) dma_dst<=b[5:0];
    else if(addr==32'h10c) begin dma_count<=b[6:0];dma_start<=1;end
    else if(addr==32'h100) irq_pending<=irq;
    else if(addr<256 && addr[1:0]==0) ram[addr[7:2]]<=b;
    else fault<=1;
   end else fault<=1;
  end
 end
end
endmodule
