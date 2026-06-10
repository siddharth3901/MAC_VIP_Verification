///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_wb_slave_driver.sv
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
//   Wishbone Slave Driver component.
//
//   This driver models the reactive behavior of a Wishbone slave.
//   It generates ACK responses and drives read data (DAT_R) based on
//   sequence items received from the slave sequencer.
//
//   Supported Operations:
//     • Write acknowledgment generation
//     • Read acknowledgment with data return
//     • Programmable ACK delay (ack_delay field)
//     • Reset-aware operation
//
// Dependencies:
//   - wishbone_slave_interface
//   - eth_wb_seq_item
//   - UVM library
//
// Notes:
//   • This driver assumes a reactive slave model.
//   • It does not initiate transfers; it only responds.
//   • Reset clears outputs and aborts active drive threads.
//
//////////////////////////////////////////////////////////////////////////////////

`ifndef WISHBONE_SLAVE_DRIVER_SV
`define WISHBONE_SLAVE_DRIVER_SV


class eth_wb_slave_driver extends uvm_driver #(eth_wb_seq_item);

  `uvm_component_utils(eth_wb_slave_driver)

  // --------------------------------------------------------------------
  // Virtual Interface
  // --------------------------------------------------------------------
  // Handle to the Wishbone slave interface
  virtual wishbone_slave_interface s_vif;

  // --------------------------------------------------------------------
  // Local Sequence Item Handle
  // --------------------------------------------------------------------
  // Used to store cloned transaction from sequencer
  eth_wb_seq_item eth_wb_slv_drv_seq_item_h;


  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument :
  //   string name   - Instance name
  //   uvm_component parent - Parent component
  //
  // description :
  //   Constructor.
  //   Initializes the driver component and registers it with UVM factory.
  ////////////////////////////////////////////////////////////////////////
  extern function new(string name = "eth_wb_slave_driver",
                      uvm_component parent = null);


  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // argument :
  //   uvm_phase phase
  //
  // description :
  //   Retrieves the virtual interface from UVM configuration database.
  //   Fatal error is generated if interface is not provided.
  ////////////////////////////////////////////////////////////////////////
  extern function void build_phase(uvm_phase phase);


  ////////////////////////////////////////////////////////////////////////
  // task name : run_phase
  // argument :
  //   uvm_phase phase
  //
  // description :
  //   Main execution phase of the driver.
  //
  //   Flow:
  //     1. Wait for reset deassertion.
  //     2. Continuously drive response.
  //     3. Abort driving if reset is asserted.
  //
  //   This ensures safe behavior across asynchronous resets.
  ////////////////////////////////////////////////////////////////////////
  extern task run_phase(uvm_phase phase);


  ////////////////////////////////////////////////////////////////////////
  // task name : drive_response
  //
  // description :
  //   Core reactive driving logic.
  //
  //   Operation:
  //     • Fetch next sequence item from sequencer.
  //     • Clone item locally.
  //     • Drive default values.
  //     • Based on 'we' field:
  //         - WRITE  : Generate ACK only.
  //         - READ   : Drive DAT_R and generate ACK.
  //     • ACK is asserted after programmable delay (ack_delay).
  //
  //   This task runs forever unless interrupted by reset.
  ////////////////////////////////////////////////////////////////////////
  extern task drive_response();


  ////////////////////////////////////////////////////////////////////////
  // task name : wait_for_rst_assert
  //
  // description :
  //   Waits for reset deassertion (rst_n = 1).
  //
  //   When reset is released:
  //     • Clears DAT_R
  //     • Deasserts ACK
  //
  //   Ensures driver outputs are in known state.
  ////////////////////////////////////////////////////////////////////////
  extern task wait_for_rst_assert();

endclass



////////////////////////////////////////////////////////////////////////
// function name : new
////////////////////////////////////////////////////////////////////////
function eth_wb_slave_driver::new(string name = "eth_wb_slave_driver",
                                  uvm_component parent = null);
  super.new(name, parent);
endfunction



////////////////////////////////////////////////////////////////////////
// function name : build_phase
////////////////////////////////////////////////////////////////////////
function void eth_wb_slave_driver::build_phase(uvm_phase phase);

  super.build_phase(phase);

  if (!uvm_config_db#(virtual wishbone_slave_interface)::get(this, "", "s_vif", s_vif))
    `uvm_fatal("NO_VIF","Virtual interface not set for eth_wb_slave_driver")

endfunction



////////////////////////////////////////////////////////////////////////
// task name : run_phase
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_driver::run_phase(uvm_phase phase);

  // Wait until reset is deasserted
  wait_for_rst_assert();

  forever begin

    // Wait for clock event while reset is inactive
    @(s_vif.drv_cb iff (!s_vif.rst_n));

    fork
      drive_response();        // Normal driving thread
      wait_for_rst_assert();   // Reset monitoring thread
    join_any

    disable fork;              // Kill remaining thread on reset

  end

endtask



////////////////////////////////////////////////////////////////////////
// task name : drive_response
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_driver::drive_response();

  forever begin

    // Fetch next transaction from sequencer
    seq_item_port.get_next_item(req);

    // Clone the request to local handle
    $cast(eth_wb_slv_drv_seq_item_h, req.clone());
    eth_wb_slv_drv_seq_item_h.set_name("eth_wb_slv_drv_seq_item_h");

    // Inform sequencer that item is accepted
    seq_item_port.item_done();

    // Drive default values
    @(s_vif.drv_cb);
    s_vif.drv_cb.ack   <= 1'b0;
    s_vif.drv_cb.dat_r <= '0;

    case (eth_wb_slv_drv_seq_item_h.we)

      // --------------------------------------------------------------
      // WRITE RESPONSE
      // --------------------------------------------------------------
      1: begin
        if (s_vif.drv_cb.cyc && s_vif.drv_cb.stb && s_vif.drv_cb.we) begin

          // Programmable ACK delay
          repeat (eth_wb_slv_drv_seq_item_h.ack_delay)
            @(s_vif.drv_cb);

          // Assert ACK for one cycle
          s_vif.drv_cb.ack <= 1'b1;
          @(s_vif.drv_cb);
          s_vif.drv_cb.ack <= 1'b0;

          `uvm_info("SLAVE_DRIVER","ACKED WRITE BEAT",UVM_HIGH)
        end
      end

      // --------------------------------------------------------------
      // READ RESPONSE
      // --------------------------------------------------------------
      0: begin
        if (s_vif.drv_cb.cyc &&
            s_vif.drv_cb.stb &&
           !s_vif.drv_cb.we) begin

          // Programmable ACK delay
          repeat (eth_wb_slv_drv_seq_item_h.ack_delay)
            @(s_vif.drv_cb);

          // Drive read data from sequence item queue
          s_vif.drv_cb.dat_r <= eth_wb_slv_drv_seq_item_h.data_q.pop_front();

          // Assert ACK
          s_vif.drv_cb.ack <= 1'b1;
          @(s_vif.drv_cb);
          s_vif.drv_cb.ack <= 1'b0;

          `uvm_info("SLAVE_DRIVER","ACKED READ BEAT",UVM_HIGH)
        end
      end

      default: begin
        `uvm_error("WB_SLAVE_DRV","Unsupported transaction type")
      end

    endcase

    `uvm_info("SLAVE_DRIVER","DRIVE_RESPONSE TASK EXECUTED",UVM_HIGH)

  end

endtask



////////////////////////////////////////////////////////////////////////
// task name : wait_for_rst_assert
////////////////////////////////////////////////////////////////////////
task eth_wb_slave_driver::wait_for_rst_assert();

  // Wait for reset deassertion
  @(posedge s_vif.rst_n);

  // Initialize outputs
  s_vif.drv_cb.dat_r <= '0;
  s_vif.drv_cb.ack   <= 1'b0;

endtask


`endif
