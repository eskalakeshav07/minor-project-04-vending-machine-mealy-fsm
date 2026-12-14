# Vending Machine — Mealy Finite State Machine (FSM)

**Minor Project 4 — VLSI Design & Verification**  
Item Price: ₹15 | Coins Accepted: ₹5 / ₹10 | Change Returned: ₹5

---

## Project Overview

This project presents a simulation-based design and verification of a **Vending Machine Mealy FSM** implemented in Verilog HDL. Finite State Machines (FSMs) are fundamental building blocks in VLSI design, widely used in control units, communication systems, and digital circuits. Designing an FSM directly in hardware is error-prone and difficult to debug because of multiple states, transitions, and timing constraints.

This vending machine accepts ₹5 and ₹10 coins, dispenses an item when ₹15 or more is accumulated, and returns ₹5 change when ₹20 is inserted. The design was verified using a self-checking testbench on EDA Playground (Icarus Verilog) and ModelSim, producing correct state transitions and Mealy outputs for all test scenarios.

---

## Project Structure

```
vending_machine_mealy/
├── README.md                      # This file
├── verilog/
│   └── vending_machine_mealy.v    # Verilog HDL design (Mealy FSM)
├── testbench/
│   └── vending_machine_mealy_tb.v # Self-checking testbench (8 checks, 4 scenarios)
├── outputs/
│   └── simulation_log.txt         # Expected simulation output
├── live_demo/
│   └── index.html                 # Browser-based live demo (open in Chrome/Firefox/Edge)
└── reports/
    ├── Vending_Machine_Mealy_FSM_Report.html  # Professional report (save as PDF)
    └── Vending_Machine_Mealy_FSM_Report.md    # Markdown report
```

---

## Design Details

### State Encoding

| State | Encoding | Meaning |
|-------|----------|---------|
| S0 | 2'b00 | ₹0 accumulated (IDLE) |
| S1 | 2'b01 | ₹5 accumulated |
| S2 | 2'b10 | ₹10 accumulated |

### Mealy State Transition Table

| Current State | Input | Next State | dispense | return5 | Meaning |
|---------------|-------|------------|----------|---------|---------|
| S0 | coin5 = 1 | S1 | 0 | 0 | ₹5 accumulated |
| S0 | coin10 = 1 | S2 | 0 | 0 | ₹10 accumulated |
| S1 | coin5 = 1 | S2 | 0 | 0 | ₹10 accumulated |
| S1 | coin10 = 1 | S0 | 1 | 0 | ₹15 — dispense item |
| S2 | coin5 = 1 | S0 | 1 | 0 | ₹15 — dispense item |
| S2 | coin10 = 1 | S0 | 1 | 1 | ₹20 — dispense + ₹5 change |
| Reset (any state) | — | S0 | 0 | 0 | Machine cleared |

**Key Mealy characteristic:** Outputs (`dispense`, `return5`) are asserted **during** the input cycle when the reaching coin arrives — they depend on both current state AND present input.

---

## Verification Results

The self-checking testbench runs 4 scenarios with 8 individual checks:

| Scenario | Sequence | Expected Result |
|----------|----------|-----------------|
| 1 | 5, 5, 5 | dispense=1 on 3rd coin |
| 2 | 10, 10 | dispense=1 + return5=1 on 2nd coin |
| 3 | 5, 10 | dispense=1 on 2nd coin, no change |
| 4 | 10 | No dispense (₹10 < ₹15) |

**Expected Output:**
```
ALL TESTS PASSED
```

---

## How to Run

### Option 1: EDA Playground (Recommended — No Install)

1. Open `https://www.edaplayground.com`
2. Select **Icarus Verilog** as simulator
3. Paste `verilog/vending_machine_mealy.v` in Design file
4. Paste `testbench/vending_machine_mealy_tb.v` in Testbench file
5. Set Top module = `vending_machine_mealy_tb`
6. Click **Run** → Output tab shows 8× PASS + `ALL TESTS PASSED`

### Option 2: ModelSim

```bash
vlib work
vlog vending_machine_mealy.v vending_machine_mealy_tb.v
vsim vending_machine_mealy_tb
add wave -r /*
run -all
```

### Option 3: Browser Live Demo (No Verilog Install Needed)

Open `live_demo/index.html` in Chrome, Firefox, or Edge. Insert ₹5/₹10 coins, reset, and observe state changes, waveform, and transition log in real time. Click **Run All Self-Check Tests** → should show 8/8 checks passed.

---

## Report

The professional project report is available as:
- `reports/Vending_Machine_Mealy_FSM_Report.html` — Open in Chrome → Ctrl+P → Save as PDF
- `reports/Vending_Machine_Mealy_FSM_Report.md` — Markdown version

---

## Submission Checklist

- [ ] Verilog design file (`verilog/vending_machine_mealy.v`)
- [ ] Self-checking testbench (`testbench/vending_machine_mealy_tb.v`)
- [ ] Simulation output log (`outputs/simulation_log.txt`)
- [ ] Browser live demo (`live_demo/index.html`)
- [ ] Professional report PDF (save `reports/Vending_Machine_Mealy_FSM_Report.html` as PDF)
- [ ] Waveform screenshots (generate from ModelSim/EDA Playground)

---

## License

Educational project — Minor Project 4 (VLSI Design & Verification)
