///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_slave_monitor.sv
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
// Description: Wishbone Slave Monitor component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_SLAVE_MONITOR_SV
`define WISHBONE_SLAVE_MONITOR_SV

`define dsvif s_vif.mon_cb

typedef eth_reg_block;


class eth_wb_slave_monitor extends uvm_monitor;

  `uvm_component_utils(eth_wb_slave_monitor)

  // ------------------------------------------------------------
  // Register Model Handle
  // ------------------------------------------------------------
  eth_reg_block eth_reg_block_h;

  // ------------------------------------------------------------
  // Virtual Interface
  // ------------------------------------------------------------
  virtual wishbone_slave_interface s_vif;

  // ------------------------------------------------------------
  // Analysis Ports
  // ------------------------------------------------------------
  uvm_analysis_port #(eth_wb_seq_item) eth_wb_slv_mon_to_eth_scb_analysis_port;

  uvm_analysis_port #(eth_wb_seq_item) eth_wb_slv_mon_to_eth_wb_slv_seqr_analysis_port;

  // ------------------------------------------------------------
  // Transaction Objects
  // ------------------------------------------------------------
  eth_wb_seq_item eth_wb_slv_mon_transaction_seq_item_h;
  eth_wb_seq_item eth_wb_slv_mon_transfer_seq_item_h;

  // ------------------------------------------------------------
  // Internal Variables
  // ------------------------------------------------------------
  int idle_count;// counter counts the idle cycles when transfer is not initiated
  const int IDLE_GAP = 100;  // Idle cycles to mark end of transaction (if idle_count is reached to the IDLE_GAP limit that indicates that previous transaction is over)
  bit first_addr; // flag to indicate that transactions first address has arrived

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument      : string name, uvm_component parent
  // description   : Constructor
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_slave_monitor",
                      uvm_component parent = null);

  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument      : uvm_phase phase
  // description   : Retrieves virtual interface from config DB
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // task name     : run_phase
  // argument      : uvm_phase phase
  // description   : Main run phase controlling monitoring threads
  ////////////////////////////////////////////////////////////////////////
  extern task run_phase(uvm_phase phase);

  ////////////////////////////////////////////////////////////////////////
  // task name     : monitor
  // description   : Captures transactions and transfers
  ////////////////////////////////////////////////////////////////////////
  extern task monitor();

  ////////////////////////////////////////////////////////////////////////
  // task name     : wait_for_rst_assert
  // description   : Waits for reset assertion
  ////////////////////////////////////////////////////////////////////////
  extern task wait_for_rst_assert();

endclass



////////////////////////////////////////////////////////////////////////
// function name : new
////////////////////////////////////////////////////////////////////////
function eth_wb_slave_monitor::new(string name = "eth_wb_slave_monitor",
                                   uvm_component parent = null);
  super.new(name, parent);

  eth_wb_slv_mon_to_eth_wb_slv_seqr_analysis_port = new("eth_wb_slv_mon_to_eth_wb_slv_seqr_analysis_port", this);

  eth_wb_slv_mon_to_eth_scb_analysis_port = new("eth_wb_slv_mon_to_eth_scb_analysis_port", this);
endfunction



////////////////////////////////////////////////////////////////////////
// function name : build_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if(!uvm_config_db#(virtual wishbone_slave_interface)::get(this, "", "s_vif", s_vif))
    `uvm_fatal("NO vif","Virtual interface not set for wishbone_master_driver")
endfunction



////////////////////////////////////////////////////////////////////////
// task name : run_phase
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_monitor::run_phase(uvm_phase phase);

  wait_for_rst_assert();

  forever begin
    @(posedge s_vif.clk iff(!s_vif.rst_n));

    fork
      monitor();
      wait_for_rst_assert();
    join_any

    disable fork;
  end

endtask



////////////////////////////////////////////////////////////////////////
// task name : monitor
// discription : monitors whole slave transaciton
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_monitor::monitor();

  fork

    //------------------------------------------------------------
    // Transaction-Level Monitoring Thread
    //------------------------------------------------------------
    forever begin

      // Wait for start of transaction
      do @(`dsvif);
      while (!(`dsvif.cyc && `dsvif.stb));

      eth_wb_slv_mon_transaction_seq_item_h = eth_wb_seq_item::type_id::create("eth_wb_slv_mon_transaction_seq_item_h");

      idle_count = 0;
      first_addr = 1;

      // Capture burst transfer
      forever begin
        @(`dsvif);

        if (`dsvif.cyc && `dsvif.stb) begin

          idle_count = 0;

          //sample first address
          if(first_addr) begin
            eth_wb_slv_mon_transaction_seq_item_h.we   = `dsvif.we;
            eth_wb_slv_mon_transaction_seq_item_h.addr = `dsvif.adr;
						first_addr = 0;
          end

          @(`dsvif iff(`dsvif.ack));

          if (`dsvif.we)
            eth_wb_slv_mon_transaction_seq_item_h.data_q.push_back(`dsvif.dat_w);
          else
            eth_wb_slv_mon_transaction_seq_item_h.data_q.push_back(`dsvif.dat_r);

          `uvm_info(get_name(),$sformatf("Transfer complete: %s",eth_wb_slv_mon_transaction_seq_item_h.sprint()),UVM_DEBUG)
        end
        else begin

          idle_count++;//if there is no transfer increase the idle counter

          `uvm_info(get_name(),$sformatf("idle count : %0d", idle_count),UVM_DEBUG)

          // if idle counter is reached then IDLE_GAP consider the transaction to be over
          if (idle_count >= IDLE_GAP) begin

            `uvm_info(get_name(),$sformatf("Whole Transaction complete: %s",eth_wb_slv_mon_transaction_seq_item_h.sprint()),UVM_HIGH)

            first_addr = 1;

            eth_wb_slv_mon_to_eth_scb_analysis_port.write(eth_wb_slv_mon_transaction_seq_item_h);

            break;
          end
        end
      end
    end


    //------------------------------------------------------------
    // Transfer-Level Monitoring Thread (Reactive Path)
    //------------------------------------------------------------
    forever begin

      eth_wb_slv_mon_transfer_seq_item_h = eth_wb_seq_item::type_id::create("eth_wb_slv_mon_transfer_seq_item_h");

      @(`dsvif);

      if (`dsvif.cyc && `dsvif.stb) begin

        eth_wb_slv_mon_transfer_seq_item_h.we   = `dsvif.we;
        eth_wb_slv_mon_transfer_seq_item_h.addr = `dsvif.adr;

        if (`dsvif.we)
          eth_wb_slv_mon_transfer_seq_item_h.data_q.push_back(`dsvif.dat_w);

        eth_wb_slv_mon_to_eth_wb_slv_seqr_analysis_port.write(eth_wb_slv_mon_transfer_seq_item_h);

        @(`dsvif iff(`dsvif.ack));

        if(!`dsvif.we)
          eth_wb_slv_mon_transfer_seq_item_h.data_q.push_back(`dsvif.dat_r);

        `uvm_info(get_name(),$sformatf("Transfer complete from reactive part: %s",eth_wb_slv_mon_transaction_seq_item_h.sprint()),UVM_DEBUG)
      end
    end

  join

endtask



////////////////////////////////////////////////////////////////////////
// task name : wait_for_rst_assert
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_monitor::wait_for_rst_assert();
  @(posedge s_vif.rst_n);
endtask


`endif
