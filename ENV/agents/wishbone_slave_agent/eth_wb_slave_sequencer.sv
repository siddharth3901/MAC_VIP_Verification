///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_slave_sequencer.sv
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
// Description: Wishbone Slave Sequencer component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_SLAVE_SEQUENCER_SV
`define WISHBONE_SLAVE_SEQUENCER_SV


class eth_wb_slave_sequencer extends uvm_sequencer #(eth_wb_seq_item);

  `uvm_component_utils(eth_wb_slave_sequencer)

  // --------------------------------------------------------------------
  // Analysis Infrastructure
  // --------------------------------------------------------------------

  uvm_analysis_export #(eth_wb_seq_item) eth_wb_slv_sqr_to_eth_wb_slv_sqr_analysis_fifo_export;

  uvm_tlm_analysis_fifo #(eth_wb_seq_item)request_fifo;

  // --------------------------------------------------------------------
  // Storage Model
  // --------------------------------------------------------------------
  eth_wb_slave_memory wb_storage;


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_slave_sequencer",
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_slave_sequencer",
                      uvm_component parent = null);


  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description :
  //   Creates analysis export, FIFO, and storage model
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);


  ////////////////////////////////////////////////////////////////////////
  // function name : connect_phase
  // argument : uvm_phase phase
  // description :
  //   Connects analysis export to internal FIFO
  ////////////////////////////////////////////////////////////////////////
  extern function void connect_phase(uvm_phase phase);

endclass



////////////////////////////////////////////////////////////////////////
// function name : new
////////////////////////////////////////////////////////////////////////
function eth_wb_slave_sequencer::new(string name = "eth_wb_slave_sequencer",
                                     uvm_component parent = null);
  super.new(name, parent);
endfunction



////////////////////////////////////////////////////////////////////////
// function name : build_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_sequencer::build_phase(uvm_phase phase);

  super.build_phase(phase);

  // ------------------------------------------------------------
  // Create Analysis FIFO
  // ------------------------------------------------------------
  request_fifo = new("request_fifo", this);

  // ------------------------------------------------------------
  // Create Analysis Export
  // ------------------------------------------------------------
  eth_wb_slv_sqr_to_eth_wb_slv_sqr_analysis_fifo_export = new("eth_wb_slv_sqr_to_eth_wb_slv_sqr_analysis_fifo_export",this);

  // ------------------------------------------------------------
  // Create Storage Model
  // ------------------------------------------------------------
  wb_storage = eth_wb_slave_memory::type_id::create("wb_storage", this);

endfunction

////////////////////////////////////////////////////////////////////////
// function name : connect_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_sequencer::connect_phase(uvm_phase phase);

  super.connect_phase(phase);

  `uvm_info(get_type_name(),"Wishbone Slave Sequencer connect_phase",UVM_LOW)

  eth_wb_slv_sqr_to_eth_wb_slv_sqr_analysis_fifo_export.connect(request_fifo.analysis_export);

endfunction

`endif
