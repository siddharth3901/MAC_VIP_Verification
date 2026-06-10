///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_master_driver.sv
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
// Description: Wishbone Master Driver component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_MASTER_DRIVER_SV
`define WISHBONE_MASTER_DRIVER_SV

`define dvif m_vif.drv_cb

class eth_wb_master_driver extends uvm_driver #(eth_wb_seq_item);

  `uvm_component_utils(eth_wb_master_driver)

  //wishbone master interface
  virtual wishbone_master_interface m_vif;

  //seq item objects
  eth_wb_seq_item eth_wb_mas_drv_seq_item_h;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_master_driver", 
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_master_driver",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument : uvm_phase phase
  // description : Build phase to get virtual interface
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // function name : run_phase
  // argument : uvm_phase phase
  // description : Task for driver logic
  ////////////////////////////////////////////////////////////////////////
  extern virtual task run_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // function name : drive_req
  // argument : none
  // description : Drives Wishbone transactions to DUT
  ////////////////////////////////////////////////////////////////////////
  extern virtual task drive_req();

  ////////////////////////////////////////////////////////////////////////
  // function name : wait_for_reset_assert
  // argument : none
  // description : Waits for reset to be asserted and drives idle values
  ////////////////////////////////////////////////////////////////////////
  extern task wait_for_reset_assert();

endclass


////////////////////////////////////////////////////////////////////////
// function name : new
// argument : string name = "eth_wb_master_driver",
//            uvm_component parent = null
// description : Class constructor
////////////////////////////////////////////////////////////////////////
function eth_wb_master_driver::new(string name = "eth_wb_master_driver",
                                   uvm_component parent = null);
  super.new(name, parent);
endfunction


////////////////////////////////////////////////////////////////////////
// function name : build_phase
// argument : uvm_phase phase
// description : Build phase to get virtual interface
////////////////////////////////////////////////////////////////////////
function void eth_wb_master_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if(!uvm_config_db#(virtual wishbone_master_interface)::get(this, "", "m_vif", m_vif))
    `uvm_fatal("NO vif", "Virtual interface not set for eth_wb_master_driver")
endfunction


////////////////////////////////////////////////////////////////////////
// function name : run_phase
// argument : uvm_phase phase
// description : Task for driver execution logic
////////////////////////////////////////////////////////////////////////
task eth_wb_master_driver::run_phase(uvm_phase phase);

  wait_for_reset_assert();

  forever begin

    //wait for reset deassert
    @(`dvif iff(!m_vif.rst));

    fork
      //drive the request
      drive_req();

      //monitor reset
      wait_for_reset_assert();
    join_any

    disable fork;

  end

endtask


////////////////////////////////////////////////////////////////////////
// function name : drive_req
// argument : none
// description : Drives Wishbone protocol transactions
////////////////////////////////////////////////////////////////////////
task eth_wb_master_driver::drive_req();

  forever begin

    seq_item_port.get_next_item(req);

    $cast(eth_wb_mas_drv_seq_item_h, req.clone());
    eth_wb_mas_drv_seq_item_h.set_name("eth_wb_mas_drv_seq_item_h");

    // Set Address and Control information
    `dvif.adr <= eth_wb_mas_drv_seq_item_h.addr;
    `dvif.we  <= eth_wb_mas_drv_seq_item_h.we;
    `dvif.cyc <= 1'b1; 
    `dvif.stb <= 1'b1; 
    `dvif.sel <= 4'hF; 

    // Write Operation
    if (eth_wb_mas_drv_seq_item_h.we) begin
      `dvif.dat_w <= eth_wb_mas_drv_seq_item_h.data_q[0];

      `uvm_info(get_name(),
        $sformatf("Writing ADDR=%h DATA=%h",eth_wb_mas_drv_seq_item_h.addr,eth_wb_mas_drv_seq_item_h.data_q.pop_front()),UVM_DEBUG)
    end

    // Wait for Acknowledge (Handshake)
    fork
      begin
        do begin
          @(`dvif);
        end while (!`dvif.ack && !`dvif.err);
      end
      begin
        #100;
        `uvm_error(get_full_name(),"not recieving ack");
      end
    join_any

    disable fork;

    // Read Operation
    if (!eth_wb_mas_drv_seq_item_h.we) begin
      eth_wb_mas_drv_seq_item_h.data_q.push_back(`dvif.dat_r);

      `uvm_info(get_name(),
        $sformatf("Read ADDR=%h DATA=%h",eth_wb_mas_drv_seq_item_h.addr,eth_wb_mas_drv_seq_item_h.data_q[0]),UVM_DEBUG)
    end

    // End the cycle (Return to Idle)
    `dvif.stb <= 1'b0;
    `dvif.cyc <= 1'b0;
    `dvif.we  <= 1'b0;
    `dvif.sel <= 1'b0;

    seq_item_port.item_done();

  end

endtask


////////////////////////////////////////////////////////////////////////
// function name : wait_for_reset_assert
// argument : none
// description : Waits for reset assertion and drives default values
////////////////////////////////////////////////////////////////////////
task eth_wb_master_driver::wait_for_reset_assert();

  @(posedge m_vif.rst);

  `dvif.adr   <= 32'h0;
  `dvif.dat_w <= 32'h0;
  `dvif.we    <= 1'b0;
  `dvif.stb   <= 1'b0;
  `dvif.cyc   <= 1'b0;
  `dvif.sel   <= 1'b0;

endtask

`endif
