///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_seq_item.sv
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
// Description: Wishbone Sequence Item.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETH_WB_SEQ_ITEM_SV
`define ETH_WB_SEQ_ITEM_SV

class eth_wb_seq_item extends uvm_sequence_item;

  // --------------------------------------------------------------------
  // Physical Signals
  // --------------------------------------------------------------------

  rand logic [31:0] addr;        // Address
  rand logic [31:0] data_q[$];   // Data queue (Write data if we=1, Read data if we=0)
  rand logic        we;          // Write Enable (1=Write, 0=Read)
  rand logic        err_flag;    // Flag to drive error during transfer
  rand int          ack_delay;   // Number of cycles delay before driving ACK


  // --------------------------------------------------------------------
  // Factory Registration
  // --------------------------------------------------------------------

  `uvm_object_utils_begin(eth_wb_seq_item)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_queue_int(data_q, UVM_ALL_ON)
    `uvm_field_int(we, UVM_ALL_ON)
    `uvm_field_int(err_flag, UVM_ALL_ON | UVM_NOCOPY)
    `uvm_field_int(ack_delay, UVM_ALL_ON | UVM_NOCOPY)
  `uvm_object_utils_end


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_seq_item"
  // description : Constructor for sequence item
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_seq_item");


  ////////////////////////////////////////////////////////////////////////
  // constraint name : err
  // description : Default constraint to disable error injection
  ////////////////////////////////////////////////////////////////////////
  constraint err {
    soft err_flag == 0;
  }


  ////////////////////////////////////////////////////////////////////////
  // constraint name : ack_delay_constraint
  // description : Default constraint to keep ACK delay zero
  ////////////////////////////////////////////////////////////////////////
  constraint ack_delay_constraint {
    soft ack_delay == 0;
  }

endclass


////////////////////////////////////////////////////////////////////////
// function name : new
// argument : string name = "eth_wb_seq_item"
// description : Constructor for sequence item
////////////////////////////////////////////////////////////////////////
function eth_wb_seq_item::new(string name = "eth_wb_seq_item");
  super.new(name);
endfunction

`endif
