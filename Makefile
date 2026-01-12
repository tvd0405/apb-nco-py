# defaults
SIM ?= icarus
TOPLEVEL_LANG ?= verilog
WAVES ?= 1
export AWIDTH ?= 8
export DWIDTH ?= 16
WAIT ?= 1
export F1 ?= 20
export F2 ?= 40
export F3 ?= 60
COMPILE_ARGS += -D DW=$(DWIDTH)
COMPILE_ARGS += -D AW=$(AWIDTH)
COMPILE_ARGS += -D WS=$(WAIT)
COMPILE_ARGS += -D SIMULATION=1
COMPILE_ARGS += -g2005-sv

ifeq ($(SIM), verilator)
    # Enable processing of #delay statements
    COMPILE_ARGS += --timing
endif

#VERILOG_SOURCES += $(PWD)/DFFRAM.v
VERILOG_SOURCES += $(PWD)/sky130_sram_256byte_1w1r_8x256_8/sky130_sram_256byte_1w1r_8x256_8.v
VERILOG_SOURCES += $(PWD)/apb_s.v
# use VHDL_SOURCES for VHDL files

# COCOTB_TOPLEVEL is the name of the toplevel module in your Verilog or VHDL file
COCOTB_TOPLEVEL = apb_s

# COCOTB_TEST_MODULES is the basename of the Python test file(s)
COCOTB_TEST_MODULES = apb_test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim
