///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_tx_phy_driver.sv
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
//   Tx PHY Driver component.
//   Responsible for driving transmit PHY interface signals
//   based on received sequence items.
//
// Dependencies:
//   - phy_tx_interface
//
// Notes:
//   - Extends uvm_driver
//   - Currently contains placeholder run_phase
//////////////////////////////////////////////////////////////////////////////////

`ifndef TX_PHY_DRIVER_SV
`define TX_PHY_DRIVER_SV

class eth_tx_phy_driver extends uvm_driver #(uvm_sequence_item);

  `uvm_component_utils(eth_tx_phy_driver)

  // ------------------------------------------------------------
  // Virtual Interface
  // Used to drive PHY transmit signals
  // ------------------------------------------------------------
  virtual phy_tx_interface vif;

  ////////////////////////////////////////////////////////////////////////
  // Constructor
  // Creates driver component
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_tx_phy_driver",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // Build Phase
  // Retrieves virtual interface from UVM configuration database
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // Run Phase
  // Main driver execution phase
  ////////////////////////////////////////////////////////////////////////
  extern task run_phase(uvm_phase phase);

endclass


// ================================================================
// Constructor
// ================================================================
function eth_tx_phy_driver::new(string name = "eth_tx_phy_driver",
                                uvm_component parent = null);
  super.new(name, parent);
endfunction


// ================================================================
// Build Phase
// Gets virtual interface handle from config DB
// ================================================================
function void eth_tx_phy_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if(!uvm_config_db#(virtual phy_tx_interface)::get(this, "", "vif", vif))
    `uvm_fatal("NOVIF","Virtual interface not set for eth_tx_phy_driver")
endfunction


// ================================================================
// Run Phase
// Placeholder for driver logic
// ================================================================
task eth_tx_phy_driver::run_phase(uvm_phase phase);

  // Driver logic

endtask

`endif
