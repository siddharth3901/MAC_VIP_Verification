///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_master_agent.sv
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
// Description: Wishbone Master Agent component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_MASTER_AGENT_SV
`define WISHBONE_MASTER_AGENT_SV

class eth_wb_master_agent extends uvm_agent;

  `uvm_component_utils(eth_wb_master_agent)

  // --------------------------------------------------------------------
  // Component Handles
  // --------------------------------------------------------------------

  eth_wb_master_driver     eth_wb_master_driver_h;
  eth_wb_master_monitor    eth_wb_master_monitor_h;
  eth_wb_master_sequencer  eth_wb_master_sequencer_h;

  port_config cfg;


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_master_agent",
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_master_agent",
                      uvm_component parent = null);


  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description : 
  //   1. Creates monitor (always)
  //   2. Creates driver and sequencer if agent is ACTIVE
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);


  ////////////////////////////////////////////////////////////////////////
  // function name : connect_phase
  // argument : uvm_phase phase
  // description : 
  //   Connects driver seq_item_port to sequencer seq_item_export
  ////////////////////////////////////////////////////////////////////////
  extern function void connect_phase(uvm_phase phase);

endclass


////////////////////////////////////////////////////////////////////////
// function name : new
// argument : string name = "eth_wb_master_agent",
//            uvm_component parent = null
// description : Class constructor
////////////////////////////////////////////////////////////////////////
function eth_wb_master_agent::new(string name = "eth_wb_master_agent",
                                  uvm_component parent = null);
  super.new(name, parent);
endfunction


////////////////////////////////////////////////////////////////////////
// function name : build_phase
// argument : uvm_phase phase
// description :
//   1. Create monitor
//   2. If agent is ACTIVE, create driver and sequencer
////////////////////////////////////////////////////////////////////////
function void eth_wb_master_agent::build_phase(uvm_phase phase);

  super.build_phase(phase);

  // Create Monitor (Always Present)
  eth_wb_master_monitor_h =eth_wb_master_monitor::type_id::create("eth_wb_master_monitor_h", this);

  // Create Driver & Sequencer only if agent is ACTIVE
  if (get_is_active() == UVM_ACTIVE) begin

    eth_wb_master_driver_h =eth_wb_master_driver::type_id::create("eth_wb_master_driver_h", this);

    eth_wb_master_sequencer_h =eth_wb_master_sequencer::type_id::create("eth_wb_master_sequencer_h", this);

  end

endfunction


////////////////////////////////////////////////////////////////////////
// function name : connect_phase
// argument : uvm_phase phase
// description :
//   Connect driver and sequencer TLM ports
////////////////////////////////////////////////////////////////////////
function void eth_wb_master_agent::connect_phase(uvm_phase phase);

  super.connect_phase(phase);

  if (get_is_active() == UVM_ACTIVE) begin

    eth_wb_master_driver_h.seq_item_port.connect(eth_wb_master_sequencer_h.seq_item_export);

  end

endfunction

`endif
