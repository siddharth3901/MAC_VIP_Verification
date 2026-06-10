///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_base_test.sv
//
// Author:
// Date: 12/12/2025
// Revision: 1
//
// Company: Scaledge Technology Pvt.
//
// Copyright (c) 2025 Scaledge Technology Pvt. All rights reserved.
//
// This file is part of the Ethernet_MAC_VIP project.
//
// Description: Base test component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_BASE_TEST_SV
`define ETHERNET_MAC_BASE_TEST_SV

`define TX_SEQR ethernet_mac_env_h.ethernet_mac_virtual_sequencer_h.eth_tx_phy_sequencer_h
`define RX_SEQR ethernet_mac_env_h.ethernet_mac_virtual_sequencer_h.eth_rx_phy_sequencer_h
`define WB_MAS_SEQR ethernet_mac_env_h.ethernet_mac_virtual_sequencer_h.eth_wb_master_sequencer_h
`define WB_SLV_SEQR ethernet_mac_env_h.ethernet_mac_virtual_sequencer_h.eth_wb_slave_sequencer_h
`define MIIM_SEQR ethernet_mac_env_h.ethernet_mac_virtual_sequencer_h.eth_miim_sequencer_h

class ethernet_mac_base_test extends uvm_test;
  `uvm_component_utils(ethernet_mac_base_test)

  ethernet_mac_env ethernet_mac_env_h;
	system_config cfg_h;

// wb_master_sequence wb_master_seq;
 // wb_slave_sequence wb_slave_seq;
  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "ethernet_mac_base_test", uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  function new(string name = "ethernet_mac_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description : Build phase to create environment
  ////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ethernet_mac_env_h = ethernet_mac_env::type_id::create("ethernet_mac_env_h", this);
		cfg_h = system_config::type_id::create("cfg_h");
		uvm_config_db#(system_config)::set(this,"ethernet_mac_env_h","sys_cfg",cfg_h);
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : end_of_elaboration_phase
  // argument : uvm_phase phase
  // description : End of elaboration phase to print topology
  ////////////////////////////////////////////////////////////////////////
  function void end_of_elaboration_phase(uvm_phase phase);
	  `ifdef PRINT_TOPOLOGY
      uvm_top.print_topology();
		`endif
  endfunction

  task run_phase(uvm_phase phase);
  endtask

  function void report_phase(uvm_phase phase);
    uvm_report_server svr;
    svr = uvm_report_server::get_server();
    
    if (svr.get_severity_count(UVM_WARNING) > 0 || svr.get_severity_count(UVM_ERROR) > 0) begin
	$display("  ███████╗ █████╗ ██╗██╗     ███████╗██╗");
        $display("  ██╔════╝██╔══██╗██║██║     ██╔════╝██║");
        $display("  █████╗  ███████║██║██║     █████╗  ██║");
        $display("  ██╔══╝  ██╔══██║██║██║     ██╔══╝  ╚═╝");
        $display("  ██║     ██║  ██║██║███████╗███████╗██╗");
        $display("  ╚═╝     ╚═╝  ╚═╝╚═╝╚══════╝╚══════╝╚═╝");
        $display("     Found %0d Errors and %0d Warnings", svr.get_severity_count(UVM_ERROR), svr.get_severity_count(UVM_WARNING));
        $display("         ❌ PLEASE CHECK THE LOG ❌");
    end else begin
	$display("  ██████╗  █████╗ ███████╗███████╗██╗");
        $display("  ██╔══██╗██╔══██╗██╔════╝██╔════╝██║");
        $display("  ██████╔╝███████║███████╗███████╗██║");
        $display("  ██╔═══╝ ██╔══██║╚════██║╚════██║╚═╝");
        $display("  ██║     ██║  ██║███████║███████║██╗");
        $display("  ╚═╝     ╚═╝  ╚═╝╚══════╝╚══════╝╚═╝");
        $display("     [ ZERO ERRORS • ZERO WARNINGS ] ");
        $display("         ✨ SIMULATION SUCCESS ✨");
    end
  endfunction

endclass

`endif

