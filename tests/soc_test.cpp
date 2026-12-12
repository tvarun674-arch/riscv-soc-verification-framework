#include "Vsoc.h"
#include <cassert>
#include <cstdint>
#include <random>
#include <iostream>
int main(){
 Vsoc d;
 auto tick=[&](){d.clk=0;d.eval();d.clk=1;d.eval();};
 auto exec=[&](uint32_t i){d.ins=i;d.step=1;tick();d.step=0;};
 auto reg=[&](int r){d.debug_reg=r;d.eval();return d.debug_data;};
 auto addi=[](unsigned rd,unsigned rs,int imm){return ((uint32_t(imm)&4095)<<20)|(rs<<15)|(rd<<7)|0x13;};
 d.reset=1;d.step=0;d.irq=0;tick();d.reset=0;
 std::mt19937 rng(42);
 for(int i=0;i<1000;i++){
 int a=int(rng()%4096)-2048,b=int(rng()%4096)-2048;
 exec(addi(1,0,a));exec(addi(2,0,b));
 exec(0x002081b3);assert(reg(3)==uint32_t(a+b));
 exec(0x402081b3);assert(reg(3)==uint32_t(a-b));
 exec(addi(0,0,a));assert(reg(0)==0);
 unsigned addr=(rng()%64)*4;
 exec(addi(4,0,addr));exec(0x00122023);exec(0x00022283);
 assert(!d.fault && reg(5)==uint32_t(a));
 }
 d.irq=1;tick();d.irq=0;assert(d.irq_pending);
 exec(addi(4,0,256));exec(0x00022283);assert(reg(5)==1);
 exec(0x00022023);assert(!d.irq_pending);
 exec(addi(4,0,3));exec(0x00022283);assert(d.fault);
 exec(0xffffffff);assert(d.fault);
 d.final();std::cout<<"PASS: 1000 randomized arithmetic and RAM sequences; interrupt and fault checks\n";
}
