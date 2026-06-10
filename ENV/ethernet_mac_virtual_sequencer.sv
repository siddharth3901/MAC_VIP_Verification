///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_virtual_sequencer.sv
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
// Description: Virtual sequencer component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_VIRTUAL_SEQUENCER_SV
`define ETHERNET_MAC_VIRTUAL_SEQUENCER_SV

class ethernet_mac_virtual_sequencer extends uvm_sequencer;

  `uvm_component_utils(ethernet_mac_virtual_sequencer)

  eth_wb_master_sequencer eth_wb_master_sequencer_h;
  eth_wb_slave_sequencer  eth_wb_slave_sequencer_h;
  eth_tx_phy_sequencer    eth_tx_phy_sequencer_h;
  eth_rx_phy_sequencer    eth_rx_phy_sequencer_h;
  eth_miim_sequencer      eth_miim_sequencer_h;

  virtual mac_interface   intf;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "ethernet_mac_virtual_sequencer", uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  function new(string name = "ethernet_mac_virtual_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
 
  function void build_phase(uvm_phase phase);
    if(!uvm_config_db#(virtual mac_interface)::get(this,"","main_vif",intf))
      `uvm_error(get_name(),"not gettin the virtual interface") 
  endfunction
    

endclass

`endif

