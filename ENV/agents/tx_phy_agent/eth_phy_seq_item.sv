///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_phy_seq_item.sv
//
// Author: Gaurav
// Date: 15/12/2025
// Revision: 1
//
// Company: Scaledge Technology Pvt.
//
// Copyright (c) 2025 Scaledge Technology Pvt. All rights reserved.
//
// This file is part of the Ethernet_MAC_VIP project.
//
// Description:
//   Physical Layer Sequence Item.
//   Used by both TX and RX PHY agents to represent Ethernet frames,
//   including optional error and jam information.
//
// Dependencies:
//   - UVM
//
// Notes:
//   - Supports randomization of frame fields
//   - Includes constraints for Ethernet frame structure
//////////////////////////////////////////////////////////////////////////////////

`ifndef PHY_SEQ_ITEM
`define PHY_SEQ_ITEM

class eth_phy_seq_item extends uvm_sequence_item;

  // ------------------------------------------------------------------
  // Frame Status Fields
  // ------------------------------------------------------------------
  rand bit preamble_received;   // Indicates preamble detected
  rand bit sfd_received;        // Indicates SFD detected

  // ------------------------------------------------------------------
  // MAC Header Fields
  // ------------------------------------------------------------------
  rand byte dest_addr [$];      // Destination MAC address (6 bytes)
  rand byte src_addr  [$];      // Source MAC address (6 bytes)
  rand bit[15:0] length_type;   // Length / Type field

  // ------------------------------------------------------------------
  // Frame Payload & CRC
  // ------------------------------------------------------------------
  rand byte payload   [$];      // Payload data
  rand bit[7:0] crc   [$];      // Frame Check Sequence (4 bytes)

  // ------------------------------------------------------------------
  // Error Injection Controls
  // ------------------------------------------------------------------
  rand int after_byte_error;    // Byte position after which error occurs
  rand int error_bytes;         // Number of bytes to corrupt
  rand bit err;                 // Error enable flag

  // ------------------------------------------------------------------
  // Collision / Jam Indicator
  // ------------------------------------------------------------------
  bit jam_recieved;             // Indicates jam sequence detected

  // ------------------------------------------------------------------
  // UVM Automation Macros
  // Enables print, copy, compare, pack, unpack
  // ------------------------------------------------------------------
  `uvm_object_utils_begin(eth_phy_seq_item)
    `uvm_field_int(preamble_received, UVM_ALL_ON)
    `uvm_field_int(sfd_received, UVM_ALL_ON)
    `uvm_field_queue_int(dest_addr, UVM_ALL_ON)
    `uvm_field_queue_int(src_addr, UVM_ALL_ON)
    `uvm_field_int(length_type, UVM_ALL_ON)
    `uvm_field_queue_int(payload, UVM_ALL_ON)
    `uvm_field_queue_int(crc, UVM_ALL_ON)
    `uvm_field_int(after_byte_error, UVM_ALL_ON)
    `uvm_field_int(err, UVM_ALL_ON)
    `uvm_field_int(error_bytes, UVM_ALL_ON)
    `uvm_field_int(jam_recieved, UVM_ALL_ON)
  `uvm_object_utils_end


  ////////////////////////////////////////////////////////////////////////
  // Constructor
  // Creates sequence item object
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_phy_seq_item");


  // ------------------------------------------------------------------
  // Payload Size Constraint
  // Ensures Ethernet payload is within valid range
  // (46 to 1500 bytes as per standard)
  // ------------------------------------------------------------------
  constraint payload_c {
    soft payload.size() > 46;
    soft payload.size() < 1500;
  }

  // ------------------------------------------------------------------
  // MAC Structure Constraint
  // Enforces proper Ethernet frame structure
  // ------------------------------------------------------------------
  constraint mac_size_c {
    dest_addr.size() == 6;
    src_addr.size()  == 6;
    crc.size()       == 4;
    length_type == payload.size();
  }

endclass


// ================================================================
// Constructor Definition
// ================================================================
function eth_phy_seq_item::new(string name = "eth_phy_seq_item");
  super.new(name);
endfunction

`endif
