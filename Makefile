# ==============================================================================
# Makefile - Verilator + Simulation for RISC-V Core with UVM Testbench
# ==============================================================================

# -------------------------------- Configuration -------------------------------

# RTL Top-level TB_TOP
RTL_TOP := Pip_RV32I

# Testbench top-level TB_TOP
TB_TOP := tb_top_name 	## Change this to your testbench top-level module name

SIM_NAME := sim_$(RTL_TOP)

UVM_TEST := test_name1	## Change this to your default UVM test name

# List of all tests for regression
TEST_LIST := test_name1 \	## Change this to your list of UVM test names
			test_name2 \
			test_name3 \
			test_name4 \
			test_name5

# Number of parallel jobs for compilation
NPROC := $(shell expr `nproc` - 1)

# Base Directories
RTL_BASE := ./rtl_riscv_core
TB_BASE := ./tb_riscv_core
SIM_BASE := ./sim_$(RTL_TOP)
WAVE_BASE := ./waves

# Testbench Directories
UVM_ROOT ?= /home/razi/eda/designs/SystemVerilog/sv-uvm/uvm-verilator

# Collect all RTL Verilog files
RTL_SOURCES := $(shell find $(RTL_BASE) -name "*.v")

# Collect all TB SystemVerilog files
TB_SOURCES := \
    $(UVM_ROOT)/src/uvm_pkg.sv \
    $(TB_BASE)/test_pkg.sv \	## Change this to your testbench package file
	$(TB_BASE)/test_if.sv \		## Change this to your testbench interface file
    $(TB_BASE)/$(TB_TOP).sv

# ---------------------------- Includes Directories ---------------------------

INCLUDES := \
    	-I$(RTL_BASE) \
    	-I$(TB_BASE) \
    	-I$(UVM_ROOT)/src

# --------------------------------- Arguments ---------------------------------

# Compilation Arguments
CMPL_ARGS := -fno-gate -DUVM_NO_DPI \
			--coverage \
			--timing --trace --assert --main --cc --exe \
			-Mdir $(SIM_BASE) --prefix $(SIM_NAME) -o $(SIM_NAME)

# Warning Arguments
WRNG_ARGS := -Wno-lint \
			-Wno-SYMRSVDWORD \
			-Wno-IGNOREDRETURN \
			-Wno-CONSTRAINTIGN \
			-Wno-ZERODLY

# VCD Configuration
VCD_VARS := +VCD_DUMP
VCD_FILE := $(WAVE_BASE)/$(TB_TOP).vcd

# ==============================================================================
# Linting
# ==============================================================================
.PHONY: lint
lint:
	@echo "Running Verilator linting on $(RTL_TOP).v..."
	verilator --lint-only $(INCLUDES) $(RTL_BASE)/$(RTL_TOP).v


# -------------------------------------
# Make UVM test with Verilator
# -------------------------------------
$(SIM_BASE)/$(SIM_NAME).mk: $(wildcard tb/*.sv) $(wildcard rtl/*.v)
	@echo "=========================================="
	@echo "Checking UVM installation..."
	@echo "UVM_ROOT: $(UVM_ROOT)"
	@echo "=========================================="
	@if [ ! -d "$(UVM_ROOT)" ]; then \
		echo "ERROR: UVM directory not found at $(UVM_ROOT)"; \
		exit 1; \
	fi
	@if [ ! -f "$(UVM_ROOT)/src/uvm_pkg.sv" ]; then \
		echo "ERROR: uvm_pkg.sv not found in $(UVM_ROOT)/src/"; \
		exit 1; \
	fi
	@echo "UVM found successfully!"
	@echo "=========================================="
	@mkdir -p $(SIM_BASE)
	 verilator \
        $(CMPL_ARGS) \
        $(WRNG_ARGS) \
        $(INCLUDES) \
        $(RTL_SOURCES) \
        $(TB_SOURCES)

$(SIM_BASE)/$(SIM_NAME): $(SIM_BASE)/$(SIM_NAME).mk
	$(MAKE) -j$(NPROC) -C $(SIM_BASE) $(BUILD_ARGS) -f $(SIM_NAME).mk

simulate: $(SIM_BASE)/$(SIM_NAME)
	@echo "=========================================="
	@echo "Running test: $(UVM_TEST)"
	@echo "=========================================="
	$(SIM_BASE)/$(SIM_NAME) +UVM_TESTNAME=$(UVM_TEST) +UVM_VERBOSITY=UVM_MEDIUM


regression: $(SIM_BASE)/$(SIM_NAME)
	@for test in $(TEST_LIST); do \
		echo "=========================================="; \
		echo "Running test: $$test"; \
		echo "=========================================="; \
		$(SIM_BASE)/$(SIM_NAME) +UVM_TESTNAME=$$test +UVM_VERBOSITY=UVM_MEDIUM; \
	done

view_vcd:
	@if [ -f $(VCD_FILE) ]; then \
		gtkwave $(VCD_FILE) &; \
	else \
		echo "VCD file not found: $(VCD_FILE)"; \
	fi

clean:
	rm -rf $(SIM_BASE)
	rm -f *.vcd
	rm -f dump.vcd

help:
	@echo "=========================================="
	@echo "RISC-V Core UVM-Verilator Makefile"
	@echo "=========================================="
	@echo ""
	@echo "Targets:"
	@echo "  make                - Compile and run default test"
	@echo "  make simulate       - Compile and run simulation"
	@echo "  make UVM_TEST= <test_name> simulate - Run specific test"
	@echo "  make view_vcd       - View waveform"
	@echo "  make clean          - Clean build files"
	@echo "  make help           - Show this help"
	@echo ""
	@echo "Available tests:"
	@echo "  test_name1"
	@echo "  test_name2"
	@echo "  test_name3"
	@echo "  test_name4"
	@echo "  test_name5"
	@echo ""
	@echo "Examples:"
	@echo "  make UVM_TEST=test_name1 simulate"
	@echo "  make UVM_TEST=test_name2 simulate"
	@echo "	 Running all tests in regression:"
	@echo "  make regression"
	@echo "=========================================="

.PHONY: simulate clean view_vcd help