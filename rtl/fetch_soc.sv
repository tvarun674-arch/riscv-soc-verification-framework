module fetch_soc(input logic clk,reset,run,irq,load_en,input logic [5:0] load_addr,input logic [31:0] load_data,input logic [4:0] debug_reg,output logic [31:0] debug_data,pc,output logic fault,irq_pending);
logic [31:0] rom[0:63];
logic [31:0] ins;
assign ins=pc<256 ? rom[pc[7:2]] : 32'hffffffff;
always_ff @(posedge clk) if(load_en && !run) rom[load_addr]<=load_data;
soc core(clk,reset,run && !load_en,irq,ins,debug_reg,debug_data,pc,fault,irq_pending);
endmodule
