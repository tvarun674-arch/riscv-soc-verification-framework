#include "Vfetch_soc.h"
#include <cassert>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <vector>
int main(){
 Vfetch_soc d;
 auto tick=[&](){d.clk=0;d.eval();d.clk=1;d.eval();};
 auto ai=[](unsigned r,unsigned v){return (v<<20)|(r<<7)|0x13u;};
 auto sw=[](unsigned r,unsigned a){return ((a>>5)<<25)|(r<<20)|(2<<12)|((a&31)<<7)|0x23u;};
 auto lw=[](unsigned r,unsigned a){return (a<<20)|(2<<12)|(r<<7)|3u;};
 std::vector<uint32_t> p={ai(1,123),sw(1,0),ai(1,456),sw(1,4),ai(1,0),sw(1,260),ai(1,8),sw(1,264),ai(1,2),sw(1,268),lw(2,32),lw(3,36),lw(4,272),ai(1,0),sw(1,268),lw(5,272)};
 d.reset=1;d.run=0;d.irq=0;d.load_en=0;tick();d.reset=0;
 for(unsigned i=0;i<p.size();i++){d.load_en=1;d.load_addr=i;d.load_data=p[i];tick();}
 d.load_en=0;d.run=1;
 for(int i=0;i<100 && d.pc<p.size()*4;i++){tick();assert(!d.fault);}
 assert(d.pc==p.size()*4);
 auto reg=[&](int r){d.debug_reg=r;d.eval();return d.debug_data;};
 assert(reg(2)==123);assert(reg(3)==456);assert(reg(4)==2);assert(reg(5)==4);
 d.final();
 std::ofstream f("functional-coverage.json");
 f<<"{\"fetch_program\":1,\"dma_copy\":1,\"dma_done\":1,\"dma_zero_count_error\":1}\n";
 std::cout<<"PASS: fetched program, DMA copy, completion and zero-count rejection\n";
}
