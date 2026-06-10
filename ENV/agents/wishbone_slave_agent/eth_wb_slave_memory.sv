///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_slave_memory.sv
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
// Description: Wishbone Slave memory component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_STORAGE
`define WISHBONE_STORAGE

// ----------------------------------------------------------------------
// Type Definitions
// ----------------------------------------------------------------------

// 32-bit word type (Wishbone data width)
typedef bit [31:0] octet_t;



class eth_wb_slave_memory extends uvm_component;

  `uvm_component_utils(eth_wb_slave_memory)

  // --------------------------------------------------------------------
  // Sparse, Unbounded Word-Addressable Memory
  // --------------------------------------------------------------------
  octet_t mem_words [octet_t];


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_slave_memory",
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_slave_memory",
                      uvm_component parent = null);


  ////////////////////////////////////////////////////////////////////////
  // function name : write_word
  // argument : octet_t addr, octet_t data
  // description :
  //   Writes a 32-bit word into memory at given address
  ////////////////////////////////////////////////////////////////////////
  extern function void write_word(octet_t addr,
                                  octet_t data);


  ////////////////////////////////////////////////////////////////////////
  // function name : read_word
  // argument : octet_t addr
  // return : octet_t data
  // description :
  //   Reads word from memory.
  //   If address does not exist, performs read-allocate with random data.
  ////////////////////////////////////////////////////////////////////////
  extern function octet_t read_word(octet_t addr);

endclass



////////////////////////////////////////////////////////////////////////
// function name : new
////////////////////////////////////////////////////////////////////////
function eth_wb_slave_memory::new(string name = "eth_wb_slave_memory",
                                  uvm_component parent = null);
  super.new(name, parent);
endfunction



////////////////////////////////////////////////////////////////////////
// function name : write_word
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_memory::write_word(octet_t addr,
                                              octet_t data);

  mem_words[addr] = data;

  `uvm_info(get_type_name(),$sformatf("WRITE: addr = %0h data = %0h",addr, data),UVM_DEBUG)

endfunction



////////////////////////////////////////////////////////////////////////
// function name : read_word
////////////////////////////////////////////////////////////////////////
function octet_t eth_wb_slave_memory::read_word(octet_t addr);

  octet_t data;

  // ------------------------------------------------------------
  // Read-Allocate Behavior
  // ------------------------------------------------------------
  if (!mem_words.exists(addr)) begin

    data = $urandom;
    mem_words[addr] = data;

    `uvm_info(get_type_name(),$sformatf("READ-ALLOCATE: addr = %0h initialized with %0h",addr, data),UVM_DEBUG)
  end
  else begin

    data = mem_words[addr];

    `uvm_info(get_type_name(),$sformatf("READ: addr = %0h data = %0h",addr, data),UVM_DEBUG)
  end

  return data;

endfunction

`endif
