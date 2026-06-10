///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_tx_phy_agent.sv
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
// Description:
//   Transmit PHY Agent.
//   This agent encapsulates Driver, Monitor and Sequencer for
//   the TX Physical interface.
//
//   - Creates monitor always
//   - Creates driver and sequencer only in ACTIVE mode
//   - Connects driver to sequencer in connect phase
//
// Dependencies:
//   - UVM
//   - eth_tx_phy_driver
//   - eth_tx_phy_monitor
//   - eth_tx_phy_sequencer
//
// Notes:
//   Agent mode (ACTIVE/PASSIVE) is controlled via configuration.
//////////////////////////////////////////////////////////////////////////////////

`ifndef TX_PHY_AGENT_SV
`define TX_PHY_AGENT_SV

class eth_tx_phy_agent extends uvm_agent;

  `uvm_component_utils(eth_tx_phy_agent)

  // ------------------------------------------------------------------
  // Component Handles
  // ------------------------------------------------------------------
  eth_tx_phy_driver    eth_tx_phy_driver_h;     // TX PHY Driver
  eth_tx_phy_monitor   eth_tx_phy_monitor_h;    // TX PHY Monitor
  eth_tx_phy_sequencer eth_tx_phy_sequencer_h;  // TX PHY Sequencer

  // Configuration handle
  port_config cfg;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_tx_phy_agent",
  //            uvm_component parent = null
  // description :
  //   Constructor for TX PHY Agent
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_tx_phy_agent",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description :
  //   Creates internal components.
  //   - Monitor is always created.
  //   - Driver and Sequencer are created only if agent is ACTIVE.
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // function name : connect_phase
  // argument : uvm_phase phase
  // description :
  //   Connects driver seq_item_port to sequencer seq_item_export
  //   when agent is ACTIVE.
  ////////////////////////////////////////////////////////////////////////
  extern function void connect_phase(uvm_phase phase);

endclass


// ====================================================================
// Constructor Definition
// ====================================================================
function eth_tx_phy_agent::new(string name = "eth_tx_phy_agent",
                               uvm_component parent = null);
  super.new(name, parent);
endfunction


// ====================================================================
// Build Phase
// ====================================================================
function void eth_tx_phy_agent::build_phase(uvm_phase phase);
  super.build_phase(phase);

  // Create monitor (always present)
  eth_tx_phy_monitor_h = eth_tx_phy_monitor::type_id::create("eth_tx_phy_monitor_h", this);

  // Create driver and sequencer only if agent is active
  if(get_is_active() == UVM_ACTIVE) begin
    eth_tx_phy_driver_h = eth_tx_phy_driver::type_id::create("eth_tx_phy_driver_h", this);

    eth_tx_phy_sequencer_h = eth_tx_phy_sequencer::type_id::create("eth_tx_phy_sequencer_h", this);
  end
endfunction


// ====================================================================
// Connect Phase
// ====================================================================
function void eth_tx_phy_agent::connect_phase(uvm_phase phase);
  super.connect_phase(phase);

  // Connect driver to sequencer when active
  if(get_is_active() == UVM_ACTIVE) begin
    eth_tx_phy_driver_h.seq_item_port.connect(eth_tx_phy_sequencer_h.seq_item_export);
  end
endfunction

`endif
