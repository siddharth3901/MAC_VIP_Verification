///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_slave_agent.sv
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
// Description: Wishbone Slave Agent component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_SLAVE_AGENT_SV
`define WISHBONE_SLAVE_AGENT_SV


class eth_wb_slave_agent extends uvm_agent;

  `uvm_component_utils(eth_wb_slave_agent)

  // --------------------------------------------------------------------
  // Component Handles
  // --------------------------------------------------------------------

  eth_wb_slave_driver      eth_wb_slave_driver_h;
  eth_wb_slave_monitor     eth_wb_slave_monitor_h;
  eth_wb_slave_sequencer   eth_wb_slave_sequencer_h;

  port_config              cfg;

  // --------------------------------------------------------------------
  // RAL Block Handle
  // --------------------------------------------------------------------
  eth_reg_block            eth_reg_block_h;


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_slave_agent",
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_slave_agent",
                      uvm_component parent = null);


  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description :
  //   1. Create monitor (always)
  //   2. Create driver & sequencer if agent is ACTIVE
  //   3. Pass RAL block handle to monitor
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);


  ////////////////////////////////////////////////////////////////////////
  // function name : connect_phase
  // argument : uvm_phase phase
  // description :
  //   1. Connect driver <-> sequencer
  //   2. Connect monitor analysis port to sequencer FIFO
  ////////////////////////////////////////////////////////////////////////
  extern function void connect_phase(uvm_phase phase);

endclass



////////////////////////////////////////////////////////////////////////
// function name : new
////////////////////////////////////////////////////////////////////////
function eth_wb_slave_agent::new(string name = "eth_wb_slave_agent",
                                 uvm_component parent = null);
  super.new(name, parent);
endfunction



////////////////////////////////////////////////////////////////////////
// function name : build_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_agent::build_phase(uvm_phase phase);

  super.build_phase(phase);

  // ------------------------------------------------------------
  // Create Monitor (Always Present)
  // ------------------------------------------------------------
  eth_wb_slave_monitor_h =eth_wb_slave_monitor::type_id::create("eth_wb_slave_monitor_h", this);

  // ------------------------------------------------------------
  // Create Driver & Sequencer if ACTIVE
  // ------------------------------------------------------------
  if (get_is_active() == UVM_ACTIVE) begin

    eth_wb_slave_driver_h = eth_wb_slave_driver::type_id::create("eth_wb_slave_driver_h", this);

    eth_wb_slave_sequencer_h = eth_wb_slave_sequencer::type_id::create("eth_wb_slave_sequencer_h", this);

  end

  // ------------------------------------------------------------
  // Pass RAL Block to Monitor
  // ------------------------------------------------------------
  eth_wb_slave_monitor_h.eth_reg_block_h = this.eth_reg_block_h;

endfunction



////////////////////////////////////////////////////////////////////////
// function name : connect_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_agent::connect_phase(uvm_phase phase);

  super.connect_phase(phase);

  if (get_is_active() == UVM_ACTIVE) begin

    // Driver <-> Sequencer Connection
    eth_wb_slave_driver_h.seq_item_port.connect(eth_wb_slave_sequencer_h.seq_item_export);

    // Monitor -> Sequencer Analysis Connection
    eth_wb_slave_monitor_h.eth_wb_slv_mon_to_eth_wb_slv_seqr_analysis_port.connect(eth_wb_slave_sequencer_h.eth_wb_slv_sqr_to_eth_wb_slv_sqr_analysis_fifo_export);

  end

endfunction


`endif
