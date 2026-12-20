# Run from WSL, in the project root.
#
#   make sim M=alu    build and run one module's testbench
#   make wave M=alu   open that run's waveform in GTKWave (Windows install)
#   make test         run every testbench (make -j4 -k test: parallel, don't stop at a failure)
#   make bit          build the ZedBoard bitstream (not implemented yet)
#   make clean        delete build/
#
# Conventions:
#   - module `foo` lives in rtl/<dir>/foo.sv, its testbench in sim/tests/foo_tb.cpp
#   - packages are named *_pkg.sv
#   - a testbench exits non-zero on failure and writes its waveform to waves.vcd

M ?=

BUILD    := build
PKGS     := $(sort $(shell find rtl -name '*_pkg.sv'))
RTL_DIRS := $(shell find rtl -type d)
MODULES  := $(patsubst sim/tests/%_tb.cpp,%,$(wildcard sim/tests/*_tb.cpp))
RUNS     := $(addprefix run-,$(MODULES))

VERILATOR ?= verilator
VFLAGS    := -Wall --cc --exe --build --trace $(addprefix -y ,$(RTL_DIRS))

.PHONY: help sim wave test bit clean check-module $(RUNS)

help:
	@sed -n '3,7s/^# *//p' Makefile

check-module:
	@test -n "$(M)" || { echo "Say which module, e.g. make $(firstword $(MAKECMDGOALS)) M=alu"; exit 1; }
	@test -f "sim/tests/$(M)_tb.cpp" || { echo "No testbench: sim/tests/$(M)_tb.cpp"; exit 1; }

sim: check-module
	@$(MAKE) --no-print-directory run-$(M)

# -y lets Verilator find submodules by file name. Packages must be listed
# explicitly, and before the modules that import them.
$(RUNS): run-%: sim/tests/%_tb.cpp
	@mkdir -p $(BUILD)/$*
	@$(VERILATOR) $(VFLAGS) --top-module $* --Mdir $(BUILD)/$* \
	    $(PKGS) $* $(abspath $<) > $(BUILD)/$*/build.log 2>&1 \
	    || { cat $(BUILD)/$*/build.log; echo "BUILD FAIL  $*"; exit 1; }
	@cd $(BUILD)/$* && ./V$* && echo "PASS  $*" || { echo "FAIL  $*"; exit 1; }

wave: check-module
	@test -f "$(BUILD)/$(M)/waves.vcd" || { echo "No waveform yet: run make sim M=$(M)"; exit 1; }
	cd $(BUILD)/$(M) && gtkwave.exe waves.vcd

test: $(RUNS)
	@echo "$(words $(MODULES)) testbench(es) run"

bit:
	@echo "make bit: not implemented yet (needs a build.tcl in fpga/zedboard/)"; exit 1

clean:
	rm -rf $(BUILD)
