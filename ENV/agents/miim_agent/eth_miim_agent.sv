///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_miim_agent.sv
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
// Description: MIIM Agent component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef MIIM_AGENT_SV
`define MIIM_AGENT_SV

class eth_miim_agent extends uvm_agent;
  `uvm_component_utils(eth_miim_agent)

  eth_miim_driver    eth_miim_driver_h;
  eth_miim_monitor   eth_miim_monitor_h;
  eth_miim_sequencer eth_miim_sequencer_h;
  port_config    cfg;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_miim_agent", uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  function new(string name = "eth_miim_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description : Build phase to create components
  ////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    eth_miim_monitor_h = eth_miim_monitor::type_id::create("eth_miim_monitor_h", this);
    if(get_is_active() == UVM_ACTIVE) begin
      eth_miim_driver_h = eth_miim_driver::type_id::create("eth_miim_driver_h", this);
      eth_miim_sequencer_h = eth_miim_sequencer::type_id::create("eth_miim_sequencer_h", this);
    end
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : connect_phase
  // argument : uvm_phase phase
  // description : Connect phase to connect eth_miim_driver_h and eth_miim_sequencer_h
  ////////////////////////////////////////////////////////////////////////
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if(get_is_active() == UVM_ACTIVE) begin
      eth_miim_driver_h.seq_item_port.connect(eth_miim_sequencer_h.seq_item_export);
    end
  endfunction

endclass

`endif

