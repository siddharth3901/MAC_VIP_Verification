///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_tx_phy_sequencer.sv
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
//   Tx PHY Sequencer component.
//   Controls sequence execution for the TX PHY driver.
//
// Dependencies:
//   - phy_tx_interface
//
// Notes:
//   - Extends uvm_sequencer
//   - Retrieves virtual interface from config DB
//////////////////////////////////////////////////////////////////////////////////

`ifndef TX_PHY_SEQUENCER_SV
`define TX_PHY_SEQUENCER_SV

class eth_tx_phy_sequencer extends uvm_sequencer #(uvm_sequence_item);

  `uvm_component_utils(eth_tx_phy_sequencer)

  // ------------------------------------------------------------
  // Virtual Interface
  // Passed to sequences if required
  // ------------------------------------------------------------
  virtual phy_tx_interface vif;

  ////////////////////////////////////////////////////////////////////////
  // Constructor
  // Creates sequencer component
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_tx_phy_sequencer",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // Build Phase
  // Retrieves virtual interface from configuration database
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);

endclass


// ================================================================
// Constructor
// ================================================================
function eth_tx_phy_sequencer::new(string name = "eth_tx_phy_sequencer",
                                   uvm_component parent = null);
  super.new(name, parent);
endfunction


// ================================================================
// Build Phase
// Gets virtual interface from config DB
// ================================================================
function void eth_tx_phy_sequencer::build_phase(uvm_phase phase);

  super.build_phase(phase);

  if(!uvm_config_db#(virtual phy_tx_interface)::get(this, "", "vif", vif))
    `uvm_fatal(get_name(),"Virtual interface not set for tx_phy_monitor")

endfunction

`endif
