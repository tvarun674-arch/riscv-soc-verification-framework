# Educational RV32I subset SoC

Externally supplied instruction -> arithmetic decoder -> register file / RAM / interrupt latch. PC increments on each step. Supported instructions: ADD, SUB, ADDI, LW, SW. RAM addresses 0–252 (aligned words); address 0x100 reads interrupt pending and writes acknowledge it. IRQ is level sampled; simultaneous acknowledge and IRQ retains pending. Invalid instructions and invalid RAM addresses raise fault. This is not a complete RISC-V core: no instruction fetch, branches, privilege CSRs, architectural traps, DMA or FPGA integration.

## Run on Ubuntu
```sh
sudo apt-get install verilator g++ make
verilator --cc --exe --build --top-module soc rtl/soc.sv rtl/rv32_alu.sv tests/soc_test.cpp
./obj_dir/Vsoc
```
The deterministic seed 42 drives 1000 arithmetic and RAM sequences, plus interrupt acknowledgement, x0 and fault checks. CI runs on pushes and pull requests. Test counts are planned stimulus counts, not measured coverage.
