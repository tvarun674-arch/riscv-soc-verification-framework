def execute(ins, regs):
    op=ins & 127
    rd=(ins>>7)&31
    a=regs[(ins>>15)&31]
    b=regs[(ins>>20)&31]
    imm=ins>>20
    if imm&2048: imm-=4096
    if op==19 and ((ins>>12)&7)==0: v=a+imm
    elif op==51 and ((ins>>12)&7)==0 and ins>>25 in (0,32): v=a-b if ins>>25==32 else a+b
    else: raise ValueError("unsupported instruction")
    if rd: regs[rd]=v&0xffffffff
    regs[0]=0
