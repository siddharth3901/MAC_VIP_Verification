///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_master_monitor.sv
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
// Description: Wishbone Master Monitor component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_MASTER_MONITOR_SV
`define WISHBONE_MASTER_MONITOR_SV

`define dsvif m_vif.mon_cb 

class eth_wb_master_monitor extends uvm_monitor;

  `uvm_component_utils(eth_wb_master_monitor)

  //virtual wishbone master interface
  virtual wishbone_master_interface m_vif;

  //eth_wb_master_monitor analysis port 
  uvm_analysis_port #(eth_wb_seq_item) eth_wb_master_monitor_analysis_port;

  //wishbone seq item handles
  eth_wb_seq_item eth_wb_mas_mon_wr_seq_item_h;
  eth_wb_seq_item eth_wb_mas_mon_rd_seq_item_h;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "eth_wb_master_monitor", 
  //            uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_master_monitor",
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
  // description : Run phase for monitoring signals
  ////////////////////////////////////////////////////////////////////////
  extern task run_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // function name : monitor
  // argument : none
  // description : Monitors Wishbone bus transactions and sends to analysis port
  ////////////////////////////////////////////////////////////////////////
  extern task monitor();

endclass


////////////////////////////////////////////////////////////////////////
// function name : new
// argument : string name = "eth_wb_master_monitor",
//            uvm_component parent = null
// description : Class constructor
////////////////////////////////////////////////////////////////////////
function eth_wb_master_monitor::new(string name = "eth_wb_master_monitor",
                                    uvm_component parent = null);
  super.new(name, parent);
  eth_wb_master_monitor_analysis_port =
      new("eth_wb_master_monitor_analysis_port", this);
endfunction


////////////////////////////////////////////////////////////////////////
// function name : build_phase
// argument : uvm_phase phase
// description : Build phase to get virtual interface
////////////////////////////////////////////////////////////////////////
function void eth_wb_master_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if(!uvm_config_db#(virtual wishbone_master_interface)::get(this, "", "m_vif", m_vif))
    `uvm_fatal("NOVIF", "Virtual interface not set for eth_wb_master_monitor")
endfunction


////////////////////////////////////////////////////////////////////////
// function name : run_phase
// argument : uvm_phase phase
// description : Run phase for monitoring signals
////////////////////////////////////////////////////////////////////////
task eth_wb_master_monitor::run_phase(uvm_phase phase);
  monitor();
endtask


////////////////////////////////////////////////////////////////////////
// function name : monitor
// argument : none
// description : 
//   1. Waits for valid Wishbone cycle (cyc & stb)
//   2. Captures write/read information
//   3. Waits for ACK
//   4. Sends completed transaction to analysis port
////////////////////////////////////////////////////////////////////////
task eth_wb_master_monitor::monitor();

  forever begin

    @(`dsvif);

    if (`dsvif.cyc && `dsvif.stb) begin

      // Create write transaction object
      eth_wb_mas_mon_wr_seq_item_h = eth_wb_seq_item::type_id::create("eth_wb_mas_mon_wr_seq_item_h");

      // Capture control signals
      eth_wb_mas_mon_wr_seq_item_h.we   = `dsvif.we;
      eth_wb_mas_mon_wr_seq_item_h.addr = `dsvif.adr;

      // Write transaction
      if(`dsvif.we) begin
        eth_wb_mas_mon_wr_seq_item_h.data_q.push_back(`dsvif.dat_w);
      end
      else begin
        // Read transaction handling
        fork
          begin
            $cast(eth_wb_mas_mon_rd_seq_item_h,eth_wb_mas_mon_wr_seq_item_h.clone());

            @(`dsvif);
            eth_wb_mas_mon_rd_seq_item_h.data_q.push_back(`dsvif.dat_r);

            eth_wb_master_monitor_analysis_port.write(eth_wb_mas_mon_rd_seq_item_h);

            `uvm_info(get_name(),$sformatf("monitored complete: %s",eth_wb_mas_mon_rd_seq_item_h.sprint()),UVM_HIGH)
          end
        join_none
      end

      `uvm_info(get_type_name(),"After sending eth_wb_mas_mon_wr_seq_item_h to slave sequencer",UVM_DEBUG)

      // Wait for ACK
      fork
        begin
          @(`dsvif iff(`dsvif.ack));
        end
        begin
          #1000;
          `uvm_error(get_full_name(),"not recieving ack");
        end
      join_any

      disable fork;

      // Send write transaction after ACK
      if(eth_wb_mas_mon_wr_seq_item_h.we) begin
        `uvm_info(get_name(),$sformatf("monitored transaction complete: %s",eth_wb_mas_mon_wr_seq_item_h.sprint()),UVM_HIGH)

        eth_wb_master_monitor_analysis_port.write(eth_wb_mas_mon_wr_seq_item_h);
      end

    end
  end

endtask

`endif
