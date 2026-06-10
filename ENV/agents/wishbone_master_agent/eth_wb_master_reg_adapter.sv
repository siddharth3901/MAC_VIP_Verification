///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_master_reg_adapter.sv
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
// Description: Wishbone Master Register Adapter (RAL Adapter).
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETH_WB_MASTER_REG_ADAPTER_SV
`define ETH_WB_MASTER_REG_ADAPTER_SV

class eth_wb_master_reg_adapter extends uvm_reg_adapter;

  `uvm_object_utils(eth_wb_master_reg_adapter)

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_master_reg_adapter"
  // description : Constructor for register adapter
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_master_reg_adapter");


  ////////////////////////////////////////////////////////////////////////
  // function name : reg2bus
  // argument : const ref uvm_reg_bus_op rw
  // description : Converts RAL operation to Wishbone sequence item
  ////////////////////////////////////////////////////////////////////////
  extern virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);


  ////////////////////////////////////////////////////////////////////////
  // function name : bus2reg
  // argument : uvm_sequence_item bus_item,
  //            ref uvm_reg_bus_op rw
  // description : Converts Wishbone sequence item back to RAL operation
  ////////////////////////////////////////////////////////////////////////
  extern virtual function void bus2reg(uvm_sequence_item bus_item,
                                       ref uvm_reg_bus_op rw);

endclass


////////////////////////////////////////////////////////////////////////
// function name : new
// argument : string name = "eth_wb_master_reg_adapter"
// description : Constructor for register adapter
////////////////////////////////////////////////////////////////////////
function eth_wb_master_reg_adapter::new(string name = "eth_wb_master_reg_adapter");
  super.new(name);
endfunction


////////////////////////////////////////////////////////////////////////
// function name : reg2bus
// argument : const ref uvm_reg_bus_op rw
// description :
//   1. Creates Wishbone sequence item
//   2. Maps RAL address and data
//   3. Sets write/read control
////////////////////////////////////////////////////////////////////////
function uvm_sequence_item eth_wb_master_reg_adapter::reg2bus(const ref uvm_reg_bus_op rw);

  eth_wb_seq_item wb_item;

  wb_item = eth_wb_seq_item::type_id::create("wb_item");

  wb_item.addr = rw.addr;
  wb_item.we   = (rw.kind == UVM_WRITE);

  if (rw.kind == UVM_WRITE) begin
    wb_item.data_q.push_back(rw.data);
  end

  `uvm_info(get_type_name(),$sformatf("reg2bus: addr = %0h, data = %0h, rd_or_wr = %0h",wb_item.addr,wb_item.data_q[0],wb_item.we),UVM_HIGH)

  return wb_item;

endfunction


////////////////////////////////////////////////////////////////////////
// function name : bus2reg
// argument : uvm_sequence_item bus_item,
//            ref uvm_reg_bus_op rw
// description :
//   1. Casts bus item to Wishbone sequence item
//   2. Maps address and data back to RAL
//   3. Sets transaction type (READ/WRITE)
////////////////////////////////////////////////////////////////////////
function void eth_wb_master_reg_adapter::bus2reg(uvm_sequence_item bus_item,
                                   ref uvm_reg_bus_op rw);

  eth_wb_seq_item wb_item;

  if (!$cast(wb_item, bus_item)) begin
    `uvm_fatal("ADAPT_CAST_ERR","Provided bus_item is not of type eth_wb_seq_item")
    return;
  end

  rw.kind = (wb_item.we) ? UVM_WRITE : UVM_READ;
  rw.addr = wb_item.addr;

  if (wb_item.data_q.size() > 0)
    rw.data = wb_item.data_q.pop_front();
  else
    rw.data = '0;

  `uvm_info(get_type_name(),$sformatf("bus2reg: addr = %0h, data = %0h, rd_or_wr = %0p",rw.addr,rw.data,rw.kind),UVM_HIGH)

endfunction

`endif
