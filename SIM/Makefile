############################################################
# Include Directories
############################################################
INCL = +incdir+../ENV/ +incdir+../ENV/agents/ +incdir+../ENV/agents/miim_agent/ \
       +incdir+../ENV/agents/rx_phy_agent/ +incdir+../ENV/agents/tx_phy_agent/ \
       +incdir+../ENV/agents/wishbone_master_agent/ +incdir+../ENV/agents/wishbone_slave_agent/ \
       +incdir+../RTL/ +incdir+../TEST/ +incdir+../TEST/SEQUENCES +incdir+../TOP/ +incdir+../ENV/RAL

############################################################
# Packages
############################################################
BASE_PKG = ../TEST/ethernet_mac_test_pkg.sv
RAL_PKG  = ../TEST/ethernet_reg_pkg.sv

############################################################
# Test Control
############################################################
TEST_NAME ?= ethernet_mac_base_test
RTL = ../RTL/ethmac.v ../TOP/top.sv
SEED ?= 1
UVM_VERBO ?= UVM_LOW
COVERAGE_ENABLE ?= 1
TIMEOUT = 15000000

############################################################
# Regression Control
############################################################
ITERATIONS ?= 3
TEST_LIST ?= rand_testlist.f
MERGED_COV_NAME ?= merged.vdb

############################################################
# Directories
############################################################
LOG_DIR          = logs
COV_DIR          = cov_db
COV_SINGLE_DIR   = cov_db_single

############################################################
# Mode Control
############################################################
REGRESSION_MODE ?= 0

############################################################
# Coverage Types
############################################################
VCS_COVERAGE = -cm line+cond+fsm+tgl+branch

############################################################
# Coverage Name
############################################################
CM_NAME = $(TEST_NAME)_$(SEED)

############################################################
# UVM CLI
############################################################
UVM_CLI_SWITCH = +ntb_random_seed=$(SEED) \
                 +UVM_TESTNAME=$(TEST_NAME) \
                 +UVM_TIMEOUT=$(TIMEOUT) \
                 +UVM_TR_RECORD \
                 +UVM_LOG_RECORD \
                 +UVM_VERBOSITY=$(UVM_VERBO)

############################################################
# VCS OPTIONS
############################################################
VCS_RUN_OPTS  = -l $(LOG_DIR)/sim_$(TEST_NAME)_$(SEED).log

VCS_COMP_OPTS = -lca -sverilog \
                -l $(LOG_DIR)/compile.log \
                -debug_access+all -ntb_opts uvm-1.2 \
                $(INCL) $(BASE_PKG)

############################################################
# Tool Select
############################################################
RUN_CMD     = ./simv $(VCS_RUN_OPTS)
COMPILE_CMD = vcs $(VCS_COMP_OPTS)

ifeq ($(COVERAGE_ENABLE),1)
  RUN_CMD     = ./simv $(VCS_COVERAGE) -cm_name $(CM_NAME) $(VCS_RUN_OPTS)
  COMPILE_CMD = vcs $(VCS_COMP_OPTS) $(VCS_COVERAGE)
endif

############################################################
# Default Target
############################################################
all: clean comp regress merge_cov html_cov

############################################################
# Compile
############################################################
comp:
	@mkdir -p $(LOG_DIR)
	$(COMPILE_CMD) $(RTL)

############################################################
# Run Single Test
############################################################
run:
	@echo "Running Test $(TEST_NAME) Seed $(SEED)"
	$(RUN_CMD) $(UVM_CLI_SWITCH) +testname=$(TEST_NAME)_$(SEED)

ifeq ($(COVERAGE_ENABLE),1)
ifeq ($(REGRESSION_MODE),0)
	@mkdir -p $(COV_SINGLE_DIR)
	@cp -r simv.vdb $(COV_SINGLE_DIR)/$(TEST_NAME)_$(SEED).vdb
	@echo "Single-test coverage saved to $(COV_SINGLE_DIR)/$(TEST_NAME)_$(SEED).vdb"
endif
endif

############################################################
# Compile + Run
############################################################
run_comp: comp run

############################################################
# Regression
############################################################
regress: comp
	@echo "Starting Regression..."
	@for i in `seq 1 $(ITERATIONS)` ; do \
		seed=`date +%s`; \
		echo "=== Regression Iteration $$i Seed $$seed ==="; \
		while read testname; do \
			echo "Running $$testname"; \
			$(MAKE) run \
				TEST_NAME=$$testname \
				SEED=$$seed \
				REGRESSION_MODE=1 \
				COVERAGE_ENABLE=$(COVERAGE_ENABLE); \
		done < $(TEST_LIST); \
		if [ "$(COVERAGE_ENABLE)" = "1" ]; then \
			mkdir -p $(COV_DIR); \
			cp -r simv.vdb $(COV_DIR)/regress_itr_$$i_seed_$$seed.vdb; \
			echo "Saved Iteration $$i coverage"; \
		fi; \
	done

############################################################
# Auto Merge Coverage Across Iterations
############################################################
merge_cov:
	@echo "Merging Coverage Databases..."
	@urg -dir $(COV_DIR)/*.vdb -dbname $(MERGED_COV_NAME)

############################################################
# HTML Coverage Report
############################################################
html_cov:
	@echo "Generating HTML Coverage Report..."
	@urg -dir $(MERGED_COV_NAME) -format both -report cov_html

############################################################
# View Coverage
############################################################
view_cov:
	verdi -cov -covdir $(MERGED_COV_NAME) &

############################################################
# Clean
############################################################
clean:
	rm -rf simv* csrc work \
		$(LOG_DIR) $(MERGED_COV_NAME) cov_html \
		vc_hdrs.h vcdrs.log vcdrs.vpd vcdrs.fdb \
		urgReport vdCovLog *.rc *.log *.fsdb \
		*.key *.ypd

