# 5-bit Manchester Carry Look-Ahead Adder Design

A VLSI implementation of a high-speed 5-bit Manchester Carry Look-Ahead (CLA) adder using cascaded domino logic in TSMC 180nm CMOS technology. This project demonstrates advanced digital circuit design techniques including dynamic logic, pipelining, and custom flip-flop implementation.

## 🎯 Overview

This project presents a fully synchronous 5-bit adder that achieves fast carry propagation through Manchester carry chain architecture. Unlike conventional CLA implementations that use complex multi-level AND-OR logic, this design employs cascaded domino logic for more efficient carry computation.

**Key Innovation**: The Manchester carry chain eliminates traditional static logic trees by using dynamic domino stages where each carry stage directly feeds into the next, creating a fast ripple path through the circuit.

## 📋 Features

- **Manchester Carry Chain Architecture** with cascaded domino logic
- **Dynamic CMOS Logic** for propagate-generate computation
- **Custom Positive Edge-Triggered Master-Slave Flip-Flops** for synchronization
- **TSMC 180nm Technology** implementation (λ = 0.09 μm, VDD = 1.8V)
- **Complete Layout Design** with DRC-clean MAGIC layouts
- **Post-Layout Verification** with parasitic extraction
- **FPGA Implementation** with hardware testing
- **Verilog Structural Description** for synthesis

## 🏗️ Architecture

### Design Stages

1. **Input Register Stage**: Positive edge-triggered D flip-flops capture 5-bit input vectors (a[4:0] and b[4:0])
2. **Propagate/Generate Block**: Computes pi = ai ⊕ bi and gi = ai · bi for each bit
3. **Manchester Carry Chain**: Cascaded domino logic implements ci+1 = gi + pi · ci
4. **Sum Generation**: Computes si = pi ⊕ ci-1
5. **Output Stage**: Registers final sum and carry-out with D flip-flops

### Circuit Components

```
├── Propagate-Generate Logic (XOR & AND gates)
├── Manchester Carry Chain (5 cascaded domino stages)
├── Sum Logic (XOR gates)
├── Input Flip-Flops (10 D-FFs for 5-bit inputs)
└── Output Flip-Flops (6 D-FFs for sum and carry-out)
```

## 📊 Performance Specifications

### Pre-Layout Simulation
- **Maximum Clock Frequency**: ~33.3 MHz
- **Adder Delay**: ~25 ns
- **Minimum Clock Period**: 30 ns

### Post-Layout Simulation (with parasitics)
- **Maximum Clock Frequency**: ~3.93 MHz
- **Critical Path Delay**: 202 ns
- **Carry Propagation Delay**: 27.1 ns
- **Clock-to-Q Delay**: 20 ns

### Flip-Flop Timing Parameters
- **Setup Time**: 11.8 ns
- **Hold Time**: 8.45 ns
- **Clock-to-Q Delay**: 1.65 ns (pre-layout)

## 🔧 Design Parameters

### Technology
- **Process**: TSMC 180nm CMOS
- **Lambda (λ)**: 0.09 μm
- **Supply Voltage**: 1.8V
- **Minimum Length**: L = 2λ = 0.18 μm

### Transistor Sizing

**Manchester Carry Chain (Domino Logic)**:
- NMOS: WN = 120λ = 10.8 μm
- PMOS: WP = 50λ = 4.5 μm

**Propagate-Generate Logic**:
- XOR Gates: WN = 12λ (1.08 μm), WP = 24λ (2.16 μm)
- AND Gates: WN = 20λ (1.8 μm), WP = 40λ (3.6 μm)

**Flip-Flops (Master-Slave)**:
- WN = 40λ = 3.6 μm
- WP = 80λ = 7.2 μm

## 📁 Project Structure

```
.
├── MAGIC/              # MAGIC VLSI layout files
│   ├── inverter.mag
│   ├── and_gate.mag
│   ├── xor_gate.mag
│   ├── flip_flop.mag
│   ├── manchester_carry.mag
│   └── complete_adder.mag
├── NGSAICE/            # NGSPICE simulation files
│   ├── netlists/
│   ├── testbenches/
│   └── waveforms/
├── Photos/             # Circuit diagrams, layouts, and simulation results
├── VERILOG/            # Verilog structural descriptions and testbenches
└── Report.pdf          # Complete project documentation
```

## 🚀 Getting Started

### Prerequisites

- **MAGIC VLSI Layout Tool** (version 8.2 or later)
- **NGSPICE Circuit Simulator** (version 34 or later)
- **TSMC 180nm Technology Files**
- **Verilog Simulator** (ModelSim, Icarus Verilog, or Vivado)
- **FPGA Development Board** (for hardware testing)

### Installation

1. Clone the repository
```bash
git clone https://github.com/shabajsha/5bit-Manchester-CLA-Adder.git
cd 5bit-Manchester-CLA-Adder
```

2. Set up MAGIC with TSMC 180nm technology
```bash
# Ensure MAGIC can find the technology file
export CAD_ROOT=/path/to/cad/tools
export MAGIC_TECH=$CAD_ROOT/tech/tsmc180nm.tech
```

3. Verify NGSPICE installation
```bash
ngspice --version
```

### Running Simulations

#### Pre-Layout Simulation
```bash
cd NGSAICE/
ngspice adder_prelayout.cir
```

#### Post-Layout Simulation
```bash
# Extract netlist from MAGIC layout
magic -T tsmc180nm.tech -noconsole << EOF
load complete_adder
extract all
ext2spice
quit
EOF

# Run extracted netlist
ngspice adder_postlayout.sp
```

#### Verilog Simulation
```bash
cd VERILOG/
iverilog -o adder_tb adder_structural.v adder_tb.v
vvp adder_tb
gtkwave adder_waveform.vcd
```

## 🧪 Testing

### Test Cases

The design has been verified with multiple test cases:

| Test | A (binary) | B (binary) | Cin | Sum (expected) | Cout |
|------|------------|------------|-----|----------------|------|
| 1    | 00001 (1)  | 00001 (1)  | 0   | 00010 (2)      | 0    |
| 2    | 01010 (10) | 00101 (5)  | 0   | 01111 (15)     | 0    |
| 3    | 11111 (31) | 00001 (1)  | 0   | 00000 (0)      | 1    |
| 4    | 10101 (21) | 01010 (10) | 1   | 00000 (0)      | 1    |

All test cases pass with correct arithmetic results verified through:
- NGSPICE transient simulation
- Post-layout extracted simulation
- Verilog behavioral simulation
- FPGA hardware implementation

## 📈 Simulation Results

### Functional Verification
All building blocks verified individually:
- ✅ Inverter: Rail-to-rail operation confirmed
- ✅ AND Gate: Truth table verified
- ✅ XOR Gate: All combinations tested
- ✅ Flip-Flop: Edge-triggered behavior validated
- ✅ Manchester Carry Chain: Domino precharge-evaluate cycles working
- ✅ Complete Adder: All test cases pass

### Timing Analysis
Critical path identified: Input FF → P/G Logic → Carry Chain → Sum Logic → Output FF

Post-layout parasitic effects cause ~8x degradation in performance compared to ideal schematic simulation, primarily due to:
- Long metal interconnects
- Junction capacitances
- Dynamic node loading in carry chain
- Diffusion area parasitics

## 🎨 Layout Design

All layouts designed in MAGIC are DRC-clean with:
- Regular cell-based structure for uniform parasitic distribution
- Row-based datapath organization
- Shared VDD (top) and GND (bottom) rails
- Optimized metal routing to minimize interconnect delay
- Compact floor plan with minimal white space

**Total Layout Area**: Optimized for density while maintaining signal integrity

## 🔬 Circuit Techniques

### Domino Logic Implementation
- **Precharge Phase** (CLK=0): Output nodes precharged to VDD
- **Evaluation Phase** (CLK=1): Conditional discharge based on inputs
- **Cascading**: Dynamic outputs directly drive next stage evaluation networks

### Advantages of Manchester Architecture
- Eliminates complex multi-level AND-OR structures
- Regular, cascadable layout structure
- Better area-delay trade-offs for moderate bit widths
- Simplified routing with uniform cell height

## 📚 Documentation

Complete documentation available in [Report.pdf](./Report.pdf) including:
- Detailed architecture description
- Circuit schematics and stick diagrams
- Complete layout designs
- Pre-layout and post-layout simulation results
- Timing analysis and critical path discussion
- FPGA implementation methodology
- Performance analysis and comparison

## 🤝 Contributing

Contributions are welcome! Areas for improvement:
- Optimization of transistor sizing for better speed-power trade-off
- Extension to larger bit widths (8-bit, 16-bit)
- Alternative carry chain architectures (hybrid CLA-Manchester)
- Power consumption analysis and optimization
- Advanced node technology ports (90nm, 65nm)

Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on the code of conduct and the process for submitting pull requests.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Md Shabaj**
- Institution: International Institute of Information Technology, Hyderabad
- Roll No: 2024102016
- Email: mitaigarmohammad.s@students.iiit.ac.in

## 🙏 Acknowledgments

- IIIT Hyderabad VLSI Design Course
- TSMC for 180nm technology files
- MAGIC VLSI layout tool developers
- NGSPICE development team
- OpenSource EDA community

## 📖 References

- Weste & Harris, "CMOS VLSI Design: A Circuits and Systems Perspective"
- Rabaey, Chandrakasan & Nikolic, "Digital Integrated Circuits"
- Manchester Carry Chain architecture papers
- Domino logic design methodologies

## 🔗 Related Projects

- Static CMOS CLA Adder implementations
- Kogge-Stone parallel prefix adders
- Brent-Kung adder architectures
- High-speed multiplier designs using fast adders

---

⭐ **If you find this project useful, please consider giving it a star!**

**Note**: This is an academic project developed as part of VLSI Design coursework. Performance characteristics are specific to TSMC 180nm technology and may vary with different fabrication processes.
