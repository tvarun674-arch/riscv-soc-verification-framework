module rv32_alu(input logic [31:0] ins,a,b, output logic [31:0] result, output logic valid);
always_comb begin
 result=0; valid=1;
 case(ins[6:0])
 7'h13: if(ins[14:12]==0) result=a+{{20{ins[31]}},ins[31:20]}; else valid=0;
 7'h33: if(ins[14:12]!=0) valid=0; else case(ins[31:25])
 0: result=a+b;
 32: result=a-b;
 default: valid=0;
 endcase
 default: valid=0;
 endcase
end
endmodule
