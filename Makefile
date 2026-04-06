PWD := $(shell pwd)
PYTHON := $(shell which python)

DUV ?= toy
SRCS := $(shell find src/$(DUV) -type f -name '*.sv')

DEST ?= $(PWD)/build
VERILOG_DUMP := $(DEST)/top.dump.v
CEX_DUMP := $(DEST)/cex.txt
CEX_CERT := $(DEST)/cert.txt
INV_DUMP := $(DEST)/invariants.txt
CEX_VCD  := $(DEST)/cex.vcd

sv2aig_FLAG := --top-module top --dump --aag --dst $(DEST)
ifneq ($(origin DOT), undefined)
sv2aig_FLAG += --dot
endif

RIC3_DIR := $(PWD)/rIC3
RIC3_TMP_DIR := /tmp/rIC3-$(shell whoami)
RIC3 := $(RIC3_DIR)/target/release/rIC3
RIC3_FLAG := --model-map $(DEST)/top.map $(DEST)/top.aag $(CEX_CERT) --inv-dump $(INV_DUMP) --cex-dump $(CEX_DUMP)
BMC_K := 5 

AIGER_LIB := $(PWD)/aiger

$(DEST):
	mkdir -p $(DEST)

ric3:
	mkdir -p $(RIC3_DIR) && git submodule update --init $(RIC3_DIR) && cd $(RIC3_DIR) && git submodule update --init --recursive && cargo build --release

aigerlib:
	mkdir -p $(AIGER_LIB) && git submodule update --init $(AIGER_LIB) && cd $(AIGER_LIB) && ./configure.sh && make -j4

aiger: $(DEST)
	$(PYTHON) -m scripts.sv2aig $(sv2aig_FLAG) $(SRCS)

bmc: $(DEST)
	mkdir -p $(RIC3_TMP_DIR)
	RIC3_TMP_DIR=$(RIC3_TMP_DIR) $(RIC3) --engine=bmc --bmc-max-k $(BMC_K) $(RIC3_FLAG) 2>&1 | tee $(DEST)/run.txt

umc: $(DEST)
	mkdir -p $(RIC3_TMP_DIR)
	RIC3_TMP_DIR=$(RIC3_TMP_DIR) $(RIC3) --engine=ic3 $(RIC3_FLAG) 2>&1 | tee $(DEST)/run.txt

scripts/zeroall.vpi: scripts/zeroall.c
	cd scripts; iverilog-vpi zeroall.c

cex: scripts/zeroall.vpi
	mkdir -p $(DEST)/simulate
	python scripts/cex2tb.py $(VERILOG_DUMP) $(DEST)/top.map $(CEX_CERT) $(CEX_VCD) --certificate > $(DEST)/simulate/cex_tb.sv
	iverilog -g2012 -gassertions $(DEST)/simulate/cex_tb.sv $(VERILOG_DUMP) -o $(DEST)/simulate/cex_tb.out
	vvp -M $(PWD)/scripts -m zeroall $(DEST)/simulate/cex_tb.out

clean:
	rm -rf $(DEST)

.PHONY: ric3 aigerlib aiger bmc umc cex clean
