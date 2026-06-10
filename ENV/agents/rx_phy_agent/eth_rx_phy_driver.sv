///////////////////////////////////////////////////////////////////////////////////
// Filename: eth_rx_phy_driver.sv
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
//   RX PHY Driver.
//   Converts eth_phy_seq_item into nibble-based PHY signaling.
//   Supports optional error injection during frame transmission.
//
// Dependencies:
//   - UVM
//   - phy_rx_interface
//   - eth_phy_seq_item
//
// Notes:
//   - Drives data nibble-wise (4-bit)
//   - Handles reset behavior
//   - Supports programmable error injection
//////////////////////////////////////////////////////////////////////////////////

`ifndef RX_PHY_DRIVER_SV
`define RX_PHY_DRIVER_SV

class eth_rx_phy_driver extends uvm_driver #(eth_phy_seq_item);

  `uvm_component_utils(eth_rx_phy_driver)

  // ------------------------------------------------------------------
  // Sequence Item Handles
  // ------------------------------------------------------------------
  eth_phy_seq_item eth_phy_rx_drv_seq_item_h;       // Active sequence item
  eth_phy_seq_item eth_phy_rx_drv_seq_item_temp_h;  // Temporary handle

  // ------------------------------------------------------------------
  // Virtual Interface
  // ------------------------------------------------------------------
  virtual phy_rx_interface vif;

  // ------------------------------------------------------------------
  // Internal Variables
  // ------------------------------------------------------------------
  bit [7:0] temp_byte;          // Stores current byte being driven
  byte ethernet_pkt[$];         // Complete Ethernet frame in byte form
  int byte_cnt;                 // Byte counter for error injection
  int err_cnt;                  // Error byte counter

  ///////////////////////////////////////////////////////////////////////
  // task name : ethernet_pkt_function
  // argument  : eth_phy_seq_item
  // description :
  //   Converts sequence item fields into full Ethernet byte stream.
  ///////////////////////////////////////////////////////////////////////
  task ethernet_pkt_function(eth_phy_seq_item eth_phy_rx_drv_seq_item_h);

    ethernet_pkt.delete();  // Clear previous packet data
    
    // -------------------------
    // Add Preamble (7 bytes)
    // -------------------------
    if(eth_phy_rx_drv_seq_item_h.preamble_received) begin
      for (int i = 0; i < 7; i++)
        ethernet_pkt.push_back(8'h55);
    end

    // -------------------------
    // Add Start Frame Delimiter
    // -------------------------
    if(eth_phy_rx_drv_seq_item_h.sfd_received) begin
      ethernet_pkt.push_back(8'h5d);
    end

    // -------------------------
    // Destination Address
    // -------------------------
    foreach (eth_phy_rx_drv_seq_item_h.dest_addr[i])
      ethernet_pkt.push_back({eth_phy_rx_drv_seq_item_h.dest_addr[i]});

    // -------------------------
    // Source Address
    // -------------------------
    foreach (eth_phy_rx_drv_seq_item_h.src_addr[i])
      ethernet_pkt.push_back(eth_phy_rx_drv_seq_item_h.src_addr[i]);

    // -------------------------
    // Length / Type Field
    // -------------------------
    ethernet_pkt.push_back(eth_phy_rx_drv_seq_item_h.length_type[15:8]);
    ethernet_pkt.push_back(eth_phy_rx_drv_seq_item_h.length_type[7:0]);

    // -------------------------
    // Payload
    // -------------------------
    foreach (eth_phy_rx_drv_seq_item_h.payload[i])
      ethernet_pkt.push_back(eth_phy_rx_drv_seq_item_h.payload[i]);

    // -------------------------
    // CRC
    // -------------------------
    foreach (eth_phy_rx_drv_seq_item_h.crc[i])
      ethernet_pkt.push_back(eth_phy_rx_drv_seq_item_h.crc[i]);

  endtask
  

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // description : Constructor
  ////////////////////////////////////////////////////////////////////////
  function new(string name = "eth_rx_phy_driver", uvm_component parent = null);
    super.new(name, parent);

    // Create reusable sequence item handle
    eth_phy_rx_drv_seq_item_h = eth_phy_seq_item::type_id::create("eth_phy_rx_drv_seq_item_h");
  endfunction


  ////////////////////////////////////////////////////////////////////////
  // function name : build_phase
  // description : Gets virtual interface from config DB
  ////////////////////////////////////////////////////////////////////////
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if(!uvm_config_db#(virtual phy_rx_interface)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "Virtual interface not set for eth_rx_phy_driver")
  endfunction


  ////////////////////////////////////////////////////////////////////////
  // task name : run_phase
  // description :
  //   Main execution loop.
  //   Waits for reset and continuously drives items.
  ////////////////////////////////////////////////////////////////////////
  virtual task run_phase(uvm_phase phase);

    wait_for_reset_assert();

    forever begin
      @(vif.drv_cb iff(!vif.rst_n));

      fork
        drive_item();
        wait_for_reset_assert();
      join_any

      disable fork;
    end

  endtask
        

  //////////////////////////////////////////////////////////////////////
  // task name : drive_item
  // description :
  //   Retrieves sequence item and drives Ethernet frame
  //   nibble-wise onto RX PHY interface.
  //   Supports error injection logic.
  //////////////////////////////////////////////////////////////////////
  virtual task drive_item();

    forever begin

      // Default signal values
      vif.drv_cb.rx_dv <= 0;
      vif.drv_cb.rx_er <= 0;
      vif.drv_cb.rxd   <= 0;

      // Get next transaction
      seq_item_port.get_next_item(eth_phy_rx_drv_seq_item_temp_h);

      `uvm_info(get_name(),$sformatf("recieved rx eth_phy_rx_drv_seq_item_h : %s",eth_phy_rx_drv_seq_item_temp_h.sprint()), UVM_DEBUG)

      // Clone item for local use
      $cast(eth_phy_rx_drv_seq_item_h,eth_phy_rx_drv_seq_item_temp_h.clone());

      seq_item_port.item_done();

      @(vif.drv_cb);

      // Enable data valid
      vif.drv_cb.rx_dv <= 1;
      vif.drv_cb.rx_er <= 0;

      // Build full Ethernet packet
      ethernet_pkt_function(eth_phy_rx_drv_seq_item_h);

      // Drive each byte
      for(int i = 0; i < ethernet_pkt.size(); i++) begin

        temp_byte = ethernet_pkt[i];

        // -------------------------
        // Error Injection Logic
        // -------------------------
        if(eth_phy_rx_drv_seq_item_h.err) begin

          if(i > 7) begin
            if(byte_cnt == eth_phy_rx_drv_seq_item_h.after_byte_error) begin

              if(err_cnt < eth_phy_rx_drv_seq_item_h.error_bytes) begin
                vif.drv_cb.rx_er <= 1;
                err_cnt++;
              end
              else begin
                vif.drv_cb.rx_er <= 0;
              end

            end

            byte_cnt++;
          end
        end

        // -------------------------
        // Drive upper nibble
        // -------------------------
        vif.drv_cb.rxd <= {temp_byte[7:4]};
        @(vif.drv_cb);

        // -------------------------
        // Drive lower nibble
        // -------------------------
        vif.drv_cb.rxd <= {temp_byte[3:0]};
        @(vif.drv_cb);

      end

      `uvm_info(get_type_name(),"RX PHY DRIVER EXECUTED",UVM_DEBUG)

    end

  endtask


  //////////////////////////////////////////////////////////////////////
  // task name : wait_for_reset_assert
  // description :
  //   Waits for reset assertion and initializes signals.
  //////////////////////////////////////////////////////////////////////
  task wait_for_reset_assert();

    @(posedge vif.rst_n);

    vif.drv_cb.rxd   <= 0;
    vif.drv_cb.rx_er <= 0;
    vif.drv_cb.rx_dv <= 0;

  endtask 
    
endclass
   
`endif
