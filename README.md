# RISC-V UVM Verification Project

## Overview

Welcome to the **RISC-V UVM Verification Project**.

In this project, the RTL design has already been provided. Your objective is to build a complete **SystemVerilog UVM verification environment** for the RISC-V core.

The repository already contains:

- RTL source files
- Verilator Makefile
- Project directory structure
- Simulation setup

You are responsible for developing the complete UVM testbench.

---

# Repository Structure

```
RISC-v_Verif/
│
├── Makefile
│
├── rtl_riscv_core/
│   ├── ALU.v
│   ├── Branch_Predictor.v
│   ├── Decoder.v
│   ├── Extend_Unit.v
│   ├── Hazard_Unit.v
│   ├── Imm_Adder.v
│   ├── Load_Unit.v
│   ├── PC_Unit.v
│   ├── Reg_D_E.v
│   ├── Reg_E_M.v
│   ├── Reg_F_D.v
│   ├── Register_File.v
│   ├── Reg_M_W.v
│   ├── Store_Unit.v
│   └── WB_Unit.v
│
├── sim_Pip_RV32I/
│
└── tb_riscv_core/
    ├── environment/
    ├── sequences/
    └── tests/
```

---

# RTL Directory

```
rtl_riscv_core/
```

This directory contains the complete RTL implementation of the RISC-V processor.

> **Do not modify the RTL files unless instructed.**

The Makefile automatically compiles all `.v` files present in this directory.

---

# Testbench Directory

All verification files must be placed inside:

```
tb_riscv_core/
```

A recommended directory structure is shown below.

```
tb_riscv_core/
│
├── environment/
│   ├── transaction.sv
│   ├── sequencer.sv
│   ├── driver.sv
│   ├── monitor.sv
│   ├── agent.sv
│   ├── scoreboard.sv
│   ├── coverage.sv
│   ├── env.sv
│   └── config.sv
│
├── sequences/
│   ├── base_sequence.sv
│   ├── reset_sequence.sv
│   ├── random_sequence.sv
│   ├── directed_sequence.sv
│   └── ...
│
├── tests/
│   ├── base_test.sv
│   ├── smoke_test.sv
│   ├── random_test.sv
│   ├── branch_test.sv
│   ├── load_store_test.sv
│   └── ...
│
├── test_if.sv
├── test_pkg.sv
└── tb_top.sv
```

---

# Where to Add Your Files

## Interface

Create the DUT interface here:

```
tb_riscv_core/test_if.sv
```

The interface should contain:

- DUT signals
- Clock and reset
- Clocking blocks (if required)
- Modports (if required)

---

## Test Package

Create

```
tb_riscv_core/test_pkg.sv
```

The package should include all UVM components.

Example include order:

```systemverilog
package test_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // Environment Components
    `include "environment/transaction.sv"
    `include "environment/sequencer.sv"
    `include "environment/driver.sv"
    `include "environment/monitor.sv"
    `include "environment/agent.sv"
    `include "environment/scoreboard.sv"
    `include "environment/coverage.sv"
    `include "environment/env.sv"

    // Sequences
    `include "sequences/base_sequence.sv"
    `include "sequences/random_sequence.sv"

    // Tests
    `include "tests/base_test.sv"
    `include "tests/smoke_test.sv"

endpackage
```

---

## Environment Components

Store all environment-related files inside

```
tb_riscv_core/environment/
```

Recommended files:

```
transaction.sv
sequencer.sv
driver.sv
monitor.sv
agent.sv
scoreboard.sv
coverage.sv
env.sv
config.sv
```

---

## Sequences

Store all sequences inside

```
tb_riscv_core/sequences/
```

Example:

```
base_sequence.sv
reset_sequence.sv
random_sequence.sv
branch_sequence.sv
load_store_sequence.sv
```

---

## Tests

Store all tests inside

```
tb_riscv_core/tests/
```

Example:

```
base_test.sv
smoke_test.sv
random_test.sv
branch_test.sv
hazard_test.sv
```

---

## Top Testbench

Create

```
tb_riscv_core/tb_top.sv
```

This module should:

- Instantiate the DUT
- Instantiate the interface
- Connect interface to DUT
- Import the test package
- Call `run_test()`

---

# Makefile Configuration (Read Carefully)

The provided Makefile is already configured for the project.

**Only modify the lines that are explicitly marked with:**

```make
## Change this ...
```

Do **not** modify any other part of the Makefile unless instructed.

---

## 1. Testbench Top Module

Locate:

```make
TB_TOP := tb_top_name    ## Change this to your testbench top-level module name
```

Replace it with your top module.

Example:

```make
TB_TOP := tb_top
```

---

## 2. Default UVM Test

Locate:

```make
UVM_TEST := test_name1    ## Change this to your default UVM test name
```

Example:

```make
UVM_TEST := smoke_test
```

This test will run when executing:

```bash
make simulate
```

---

## 3. Regression Test List

Locate:

```make
TEST_LIST := test_name1 \
             test_name2 \
             test_name3 \
             test_name4 \
             test_name5
```

Replace these placeholder names with your actual UVM test names.

Example:

```make
TEST_LIST := smoke_test \
             random_test \
             branch_test \
             load_store_test \
             hazard_test
```

These tests are executed using:

```bash
make regression
```

---

## 4. Test Package File

Locate:

```make
$(TB_BASE)/test_pkg.sv    ## Change this to your testbench package file
```

If your package filename is different, update it here.

Otherwise, simply keep:

```
test_pkg.sv
```

---

## 5. Interface File

Locate:

```make
$(TB_BASE)/test_if.sv    ## Change this to your testbench interface file
```

If your interface filename is different, update it.

Otherwise, keep:

```
test_if.sv
```

---

## Summary of Required Makefile Changes

| Placeholder | Replace With |
|-------------|--------------|
| `TB_TOP := tb_top_name` | Your top-level testbench module |
| `UVM_TEST := test_name1` | Your default UVM test |
| `TEST_LIST := ...` | Your regression test names |
| `test_pkg.sv` | Your package filename (if different) |
| `test_if.sv` | Your interface filename (if different) |

> **Everything else in the Makefile has already been configured for you.**

---

# Running Simulation

Compile and run the default test:

```bash
make simulate
```

Run a specific test:

```bash
make UVM_TEST=smoke_test simulate
```

Example:

```bash
make UVM_TEST=random_test simulate
```

Run all regression tests:

```bash
make regression
```

Run RTL lint:

```bash
make lint
```

View waveform:

```bash
make view_vcd
```

Clean generated files:

```bash
make clean
```

---

# Recommended Development Flow

Develop your verification environment incrementally.

1. Create the Interface
2. Create the Transaction (Sequence Item)
3. Create the Sequencer
4. Create the Driver
5. Create the Monitor
6. Create the Agent
7. Create the Scoreboard
8. Create Functional Coverage
9. Create the Environment
10. Create Base Sequence
11. Create Base Test
12. Create the Top Testbench
13. Run a Smoke Test
14. Add Random and Directed Tests
15. Improve Functional Coverage
16. Run Full Regression

---

# Final Expected Directory Structure

```
RISC-v_Verif/
│
├── Makefile
│
├── rtl_riscv_core/
│
├── sim_Pip_RV32I/
│
└── tb_riscv_core/
    │
    ├── environment/
    │   ├── transaction.sv
    │   ├── sequencer.sv
    │   ├── driver.sv
    │   ├── monitor.sv
    │   ├── agent.sv
    │   ├── scoreboard.sv
    │   ├── coverage.sv
    │   └── env.sv
    │
    ├── sequences/
    │   ├── base_sequence.sv
    │   ├── random_sequence.sv
    │   └── ...
    │
    ├── tests/
    │   ├── base_test.sv
    │   ├── smoke_test.sv
    │   └── ...
    │
    ├── test_if.sv
    ├── test_pkg.sv
    └── tb_top.sv
```

---

# Mentor's Notes

- Do **not** modify the RTL unless instructed.
- Keep all verification code inside the `tb_riscv_core` directory.
- Only modify the Makefile lines marked with **`## Change this ...`**.
- Build and test one UVM component at a time instead of writing the entire environment in one go.
- Commit your work regularly using Git so that you can easily track progress and recover previous versions if needed.
- If you encounter compilation or simulation errors, fix them immediately before proceeding to the next component.
```