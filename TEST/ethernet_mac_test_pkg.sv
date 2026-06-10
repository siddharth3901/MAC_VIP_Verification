///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_test_pkg.sv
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
// Description: Test package.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_TEST_PKG_SV
`define ETHERNET_MAC_TEST_PKG_SV

// Interfaces
`include "mac_interface.sv"
`include "wishbone_master_interface.sv"
`include "wishbone_slave_interface.sv"
`include "phy_tx_interface.sv"
`include "phy_rx_interface.sv"
`include "miim_interface.sv"

package ethernet_mac_test_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  // Global Events
  event rst_assert, rst_deassert;

  // ------------------------------------------------------------
  // Sequence Items
  // ------------------------------------------------------------
  `include "eth_wb_seq_item.sv"
  `include "eth_phy_seq_item.sv"

  // ------------------------------------------------------------
  // Config Objects
  // ------------------------------------------------------------
  `include "port_config.sv"
  `include "system_config.sv"

  // ------------------------------------------------------------
  // Wishbone Master Agent
  // ------------------------------------------------------------
  `include "eth_wb_master_sequencer.sv"
  `include "eth_wb_master_driver.sv"
  `include "eth_wb_master_monitor.sv"
  `include "eth_wb_master_agent.sv"
  `include "eth_wb_master_reg_adapter.sv"

  // ------------------------------------------------------------
  // Wishbone Slave Agent
  // ------------------------------------------------------------
  `include "eth_wb_slave_memory.sv"
  `include "eth_wb_slave_sequencer.sv"
  `include "eth_wb_slave_driver.sv"
  `include "eth_wb_slave_monitor.sv"
  `include "eth_wb_slave_agent.sv"

  // ------------------------------------------------------------
  // TX PHY Agent
  // ------------------------------------------------------------
  `include "eth_tx_phy_driver.sv"
  `include "eth_tx_phy_monitor.sv"
  `include "eth_tx_phy_sequencer.sv"
  `include "eth_tx_phy_agent.sv"

  // ------------------------------------------------------------
  // RX PHY Agent
  // ------------------------------------------------------------
  `include "eth_rx_phy_driver.sv"
  `include "eth_rx_phy_monitor.sv"
  `include "eth_rx_phy_sequencer.sv"
  `include "eth_rx_phy_agent.sv"

  // ------------------------------------------------------------
  // MIIM Agent
  // ------------------------------------------------------------
  `include "eth_miim_driver.sv"
  `include "eth_miim_monitor.sv"
  `include "eth_miim_sequencer.sv"
  `include "eth_miim_agent.sv"

  // ------------------------------------------------------------
  // Environment Components
  // ------------------------------------------------------------
  `include "ethernet_mac_scoreboard.sv"
  `include "ethernet_mac_cov_collector.sv"
  `include "ethernet_mac_checker.sv"
  `include "ethernet_mac_virtual_sequencer.sv"

  // ------------------------------------------------------------
  // RAL Registers
  // ------------------------------------------------------------
  `include "eth_collconf_reg.sv"
  `include "eth_hash0_reg.sv"
  `include "eth_hash1_reg.sv"
  `include "eth_int_mask_reg.sv"
  `include "eth_int_source_reg.sv"
  `include "eth_ipgr1_reg.sv"
  `include "eth_ipgr2_reg.sv"
  `include "eth_ipgt_reg.sv"
  `include "eth_mac_addr0_reg.sv"
  `include "eth_mac_addr1_reg.sv"
  `include "eth_miiaddress_reg.sv"
  `include "eth_miicommand_reg.sv"
  `include "eth_miimoder_reg.sv"
  `include "eth_miirx_data_reg.sv"
  `include "eth_miistatus_reg.sv"
  `include "eth_miitx_data_reg.sv"
  `include "eth_moder_reg.sv"
  `include "eth_packetlen_reg.sv"
  `include "eth_rx_bd_reg.sv"
  `include "eth_tx_bd_reg.sv"
  `include "eth_tx_bd_num_reg.sv"
  `include "eth_txctrl_reg.sv"
  `include "eth_reg_block.sv"



  // ------------------------------------------------------------
	// Sequences
	// ------------------------------------------------------------
	`include "phy_rx_sequence.sv"
	// `include "phy_tx_sequence.sv"
  `include "wishbone_slave_sequence.sv"


  // ------------------------------------------------------------
  // Sequences
  // ------------------------------------------------------------
  `include "tx_phy_base_sequence.sv"
  `include "reg_seq.sv"
  `include "eth_core_cfg_seq.sv"
  `include "phy_col_seq.sv"
  `include "tx_phy_col_seq.sv"
  `include "phy_len600_crc_seq.sv"
  `include "rx_huge_pkt_seq.sv"
  `include "rx_intr_seq.sv"
  `include "phy_exs_defer_seq.sv"
  `include "in_bw_rst_seq.sv"
  `include "eth_max_tx_bd_seq.sv"
  `include "phy_rx_broadcast_seq.sv"

  // ------------------------------------------------------------
  // Environment
  // ------------------------------------------------------------
  `include "ethernet_mac_env.sv"

  // ------------------------------------------------------------
  // Tests
  // ------------------------------------------------------------
  `include "ethernet_mac_base_test.sv"
  `include "reg_test.sv"
 /* `include "ral_bit_bash_test.sv"
  `include "ral_rst_test.sv"
  `include "ral_access_test.sv"
  `include "sanity_test.sv"
  `include "phy_col_test.sv"
  `include "rand_test.sv"
  `include "col_test.sv"
  `include "max_retry_cnt_test.sv"
  `include "phy_len600_crc_test.sv"
  `include "rx_invalid_symbol_test.sv"
  `include "tx_huge_pkt_test.sv"
  `include "in_bw_rst_test.sv"
  `include "rx_huge_pkt_test.sv"
  `include "tx_bd_max_num_test.sv"
  `include "rx_intr_test.sv"
  `include "phy_exs_defer_test.sv"
  `include "tx_underrun_test.sv"
  `include "phy_rx_broadcast_test.sv"
  `include "phy_rx_overrun_test.sv"
  `include "rx_pkt_too_big_test.sv"
  `include "rx_min_len_test.sv"
  `include "rx_len47_127_test.sv"
  `include "rx_len512_1499_test.sv"
  `include "rx_len1500_test.sv"
  `include "rx_len1518_1522_test.sv"
*/
endpackage

`endif

