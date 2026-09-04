# defaults
#SIM ?= icarus
SIM ?= verilator
TOPLEVEL_LANG ?= verilog
WAVES ?= 1
export AWIDTH ?= 8
#export AWIDTH ?= 16
export DWIDTH ?= 16
WAIT ?= 1
export F1 ?= 20
export F2 ?= 40
export F3 ?= 60

ifeq ($(SIM), verilator)
    # Enable processing of #delay statements
    DEFINE ?= "+define+"
    EXTRA_ARGS += --trace
    COMPILE_ARGS += --timing
else
    COMPILE_ARGS += -g2005-sv
    DEFINE ?= "-D "
endif

COMPILE_ARGS += $(DEFINE)DW=$(DWIDTH)
COMPILE_ARGS += $(DEFINE)AW=$(AWIDTH)
COMPILE_ARGS += $(DEFINE)WS=$(WAIT)
COMPILE_ARGS += $(DEFINE)SIMULATION=1

VERILOG_SOURCES += $(PWD)/DFFRAM.v
VERILOG_SOURCES += $(PWD)/apb_s.v
# use VHDL_SOURCES for VHDL files

# COCOTB_TOPLEVEL is the name of the toplevel module in your Verilog or VHDL file
COCOTB_TOPLEVEL = apb_s

# COCOTB_TEST_MODULES is the basename of the Python test file(s)
COCOTB_TEST_MODULES = apb_test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim
