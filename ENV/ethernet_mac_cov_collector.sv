///////////////////////////////////////////////////////////////////////////////////
// Filename: ethernet_mac_cov_collector.sv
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
// Description: Coverage collector component.
// Dependencies:
// Notes:
//////////////////////////////////////////////////////////////////////////////////

`ifndef ETHERNET_MAC_COV_COLLECTOR_SV
`define ETHERNET_MAC_COV_COLLECTOR_SV

  localparam ADDR_MODER       = 32'h00, ADDR_INT_SOURCE = 32'h01, ADDR_INT_MASK   = 32'h02;
  localparam ADDR_IPGT        = 32'h03, ADDR_IPGR1      = 32'h04, ADDR_IPGR2      = 32'h05;
  localparam ADDR_PACKETLEN   = 32'h06, ADDR_COLLCONF   = 32'h07, ADDR_CTRLMODER  = 32'h09;
  localparam ADDR_MIIMODER    = 32'h0A, ADDR_MIICOMMAND = 32'h0B, ADDR_MIIADDRESS = 32'h0C;
  localparam ADDR_MIITX_DATA  = 32'h0D, ADDR_MIIRX_DATA  = 32'h0E, ADDR_MIISTATUS  = 32'h0F;
  localparam ADDR_MAC_ADDR0   = 32'h10, ADDR_MAC_ADDR1   = 32'h11, ADDR_HASH0      = 32'h12;
  localparam ADDR_HASH1       = 32'h13, ADDR_TXCTRL      = 32'h14, ADDR_TX_BD_NUM  = 32'h08;

covergroup eth_registers_cg with function sample(input logic [31:0] addr, input logic [31:0] data);
  option.per_instance = 1;

  //--------------------------------------------------------------------
  // COV_1: MODER (Mode Register)
  //--------------------------------------------------------------------
  MODER_RECSMALL: coverpoint data[16] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_PAD:      coverpoint data[15] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_HUGEN:    coverpoint data[14] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_CRCEN:    coverpoint data[13] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_DLYCRC:   coverpoint data[12] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_FULLD:    coverpoint data[10] iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_EXDFR:    coverpoint data[9]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_NOBCK:    coverpoint data[8]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_LOOPBCK:  coverpoint data[7]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_IFG:      coverpoint data[6]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_PRO:      coverpoint data[5]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_IAM:      coverpoint data[4]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_BRO:      coverpoint data[3]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_NOPRE:    coverpoint data[2]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_TXEN:     coverpoint data[1]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }
  MODER_RXEN:     coverpoint data[0]  iff (addr == ADDR_MODER) { bins b = {0, 1}; }

  //--------------------------------------------------------------------
  // COV_2 & 3: Interrupt Source & Mask
  //--------------------------------------------------------------------
  INT_SOURCE: coverpoint data[6:0] iff (addr == ADDR_INT_SOURCE) {
    bins BITS[] = { [0:6] }; // Coverage for each interrupt event bit
  }
  INT_MASK: coverpoint data[6:0] iff (addr == ADDR_INT_MASK) {
    bins BITS[] = { [0:6] }; // Coverage for masking each event
  }

  //--------------------------------------------------------------------
  // COV_4, 5, 6: IPG (Inter-Packet Gap)
  //--------------------------------------------------------------------
  IPGT:  coverpoint data[6:0] iff (addr == ADDR_IPGT)  { bins RANGE = {[0:127]}; }
  IPGR1: coverpoint data[6:0] iff (addr == ADDR_IPGR1) { bins RANGE = {[0:127]}; }
  IPGR2: coverpoint data[6:0] iff (addr == ADDR_IPGR2) { bins RANGE = {[0:127]}; }

  //--------------------------------------------------------------------
  // COV_7: Packet Length (Min and Max)
  //--------------------------------------------------------------------
  PKT_LEN_MIN: coverpoint data[31:16] iff (addr == ADDR_PACKETLEN) { bins b = {[0:65535]}; }
  PKT_LEN_MAX: coverpoint data[15:0]  iff (addr == ADDR_PACKETLEN) { bins b = {[0:65535]}; }

  //--------------------------------------------------------------------
  // COV_9: Control Moder
  //--------------------------------------------------------------------
  CTRLMODER: coverpoint data[2:0] iff (addr == ADDR_CTRLMODER) {
    bins TXFLOW  = {32'h4};
    bins RXFLOW  = {32'h2};
    bins PASSALL = {32'h1};
  }

  //--------------------------------------------------------------------
  // COV_10-13: MII Management (Moder, Command, Address, Data)
  //--------------------------------------------------------------------
  MII_MODER_NOPRE: coverpoint data[8]   iff (addr == ADDR_MIIMODER) { bins b = {0, 1}; }
  MII_MODER_CLK:   coverpoint data[7:0] iff (addr == ADDR_MIIMODER) { bins b = {[0:255]}; }
  
  MII_CTRL: coverpoint data[2:0] iff (addr == ADDR_MIICOMMAND) {
    bins WCTRL = {32'h4}; bins RSTAT = {32'h2}; bins SCAN = {32'h1};
  }
  
  MII_ADDR_PHY: coverpoint data[12:8] iff (addr == ADDR_MIIADDRESS) { bins b = {[0:31]}; }
  MII_ADDR_REG: coverpoint data[4:0]  iff (addr == ADDR_MIIADDRESS) { bins b = {[0:31]}; }

  MII_TX_DATA: coverpoint data[15:0] iff (addr == ADDR_MIITX_DATA) { bins b = {[0:65535]}; }
  MII_RX_DATA: coverpoint data[15:0] iff (addr == ADDR_MIIRX_DATA) { bins b = {[0:65535]}; }
  
  MII_STATUS_BUSY: coverpoint data[0] iff (addr == ADDR_MIISTATUS) { bins b = {0, 1}; }

  //--------------------------------------------------------------------
  // COV_17 & 18: MAC Address & Hash Tables
  //--------------------------------------------------------------------
  MAC_ADDR_LOW:  coverpoint data       iff (addr == ADDR_MAC_ADDR0) { bins b = {[0:$]}; }
  MAC_ADDR_HIGH: coverpoint data[15:0] iff (addr == ADDR_MAC_ADDR1) { bins b = {[0:$]}; }
  
  HASH_TABLE0: coverpoint data iff (addr == ADDR_HASH0) { bins b = {[0:$]}; }
  HASH_TABLE1: coverpoint data iff (addr == ADDR_HASH1) { bins b = {[0:$]}; }

  //--------------------------------------------------------------------
  // TX_BD_NUM
  //--------------------------------------------------------------------
  TX_BD_NUM_VAL: coverpoint data[7:0] iff (addr == ADDR_TX_BD_NUM) {
    bins range = {[0:128]};
    bins boundary[] = {0, 64, 128};
  }

endgroup

// ==========================================================
// 2. TX Descriptor Coverage
// ==========================================================
covergroup tx_bd_bits_cg with function sample(input logic [31:0] data);
  option.per_instance = 1;
  
  READY: coverpoint data[15] { bins b = {1}; }
  IRQ:   coverpoint data[14] { bins b = {1}; }
  WRAP:  coverpoint data[13] { bins b = {1}; }
  PAD:   coverpoint data[12] { bins b = {1}; }
  CRC:   coverpoint data[11] { bins b = {1}; }
  UR_ERROR : coverpoint data[8] { bins b = {1};}
  RTRY_COUNT : coverpoint data[7:4] { bins b[] = {[0:15]};}
  RL_ERROR : coverpoint data[3] { bins b = {1};}
  LC_ERROR : coverpoint data[2] { bins b = {1};}
  DF_STATUS : coverpoint data[1] { bins b = {1};}
  CS_ERROR : coverpoint data[0] { bins b = {1};}
 
  LENGTH: coverpoint data[31:16] {
    bins MIN    = {64};
    bins MAX    = {1518, 1522};
    bins NORMAL = {[65:1517]};
    bins HUGE   = {[1523:65535]};
  }
endgroup

// ==========================================================
// 3. RX Descriptor Coverage
// ==========================================================
covergroup rx_bd_bits_cg with function sample(input logic [31:0] data);
  option.per_instance = 1;

  EMPTY: coverpoint data[15] { bins b = {1}; }
  IRQ:   coverpoint data[14] { bins b = {1}; }
  WRAP:  coverpoint data[13] { bins b = {1}; }
  CTRL_FRAME: coverpoint data[8] { bins b = {1}; }
  OVERRUN:   coverpoint data[6] { bins b = {1}; }
  INV_SYMBL:  coverpoint data[5] { bins b = {1}; }
  DRIBBLE: coverpoint data[4] { bins b = {1}; }
  TOOLONG:   coverpoint data[3] { bins b = {1}; }
  SHORT:  coverpoint data[2] { bins b = {1}; }
  CRC_ERR:   coverpoint data[1] { bins b = {1}; }
  LATE_COL:  coverpoint data[0] { bins b = {1}; }

  LENGTH: coverpoint data[31:16] {
    bins MIN    = {64};
    bins MAX    = {1518, 1522};
    bins NORMAL = {[65:1517]};
  }
endgroup

  covergroup phy_cg with function sample(eth_phy_seq_item tx);
    option.per_instance = 1;

    //------------------------------------------------------
    // Preamble detection
    //------------------------------------------------------
    cp_preamble : coverpoint tx.preamble_received {
      bins detected     = {1};
      bins not_detected = {0};
    }

    //------------------------------------------------------
    // SFD detection
    //------------------------------------------------------
    cp_sfd : coverpoint tx.sfd_received {
      bins detected     = {1};
      bins not_detected = {0};
    }

    //------------------------------------------------------
    // Destination address type
    //------------------------------------------------------
    cp_da_type : coverpoint tx.dest_addr[0] {
      bins unicast   = {0};
      bins multicast = {1};
    }

    //------------------------------------------------------
    // Payload size coverage
    //------------------------------------------------------
    cp_payload_size : coverpoint tx.payload.size() {
      bins min_frame 	 = {[46:46]};
      bins small_pld     = {[47:127]};
      bins medium_pld    = {[128:511]};
      bins large_pld     = {[512:1499]};
      bins max_frame	 = {[1500:1500]};
    }

    //------------------------------------------------------
    // Length/Type field coverage
    //------------------------------------------------------
    cp_length_type : coverpoint tx.length_type {
      bins length_mode = {[1:1500]};
      bins type_mode   = {[16'h0600:16'hFFFF]};
    }

    //------------------------------------------------------
    // CRC coverage
    //------------------------------------------------------
    cp_crc_present : coverpoint tx.crc.size() {
      bins valid_crc = {4};
    }

    //------------------------------------------------------
    // Cross coverage
    //------------------------------------------------------
    cross_frame_validity :
    cross cp_preamble, cp_sfd, cp_payload_size;
  endgroup
 
`uvm_analysis_imp_decl(_wishbone_master_imp)
`uvm_analysis_imp_decl(_tx_phy)
`uvm_analysis_imp_decl(_rx_phy)

class ethernet_mac_cov_collector extends uvm_component;
  `uvm_component_utils(ethernet_mac_cov_collector)
	 
	int bds;//if bd is txbd value = 1 , rx_bd = 0 , if regular registers = -1

	uvm_analysis_imp_wishbone_master_imp #(eth_wb_seq_item,ethernet_mac_cov_collector) wishbone_master_imp;
	uvm_analysis_imp_tx_phy #(eth_phy_seq_item,ethernet_mac_cov_collector) tx_phy_imp;
	uvm_analysis_imp_rx_phy #(eth_phy_seq_item,ethernet_mac_cov_collector) rx_phy_imp;

	//cover groups
	eth_registers_cg register_cg;
	tx_bd_bits_cg    tx_bd_cg;
  rx_bd_bits_cg    rx_bd_cg;
	phy_cg           tx_cg,rx_cg;

  ////////////////////////////////////////////////////////////////////////
  // function name : new
  // argument : string name = "ethernet_mac_cov_collector", uvm_component parent = null
  // description : Class constructor
  ////////////////////////////////////////////////////////////////////////
  function new(string name = "ethernet_mac_cov_collector", uvm_component parent = null);
    super.new(name, parent);
		wishbone_master_imp = new("wishbone_master_imp",this);
		tx_phy_imp = new("tx_phy_imp",this);
		rx_phy_imp = new("rx_phy_imp",this);
		register_cg = new();
		tx_bd_cg = new();
		rx_bd_cg = new();
		tx_cg = new();
		rx_cg = new();
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : write_wishbone_master
  // argument : eth_wb_seq_item t
  // description : master wishbone write function
  ////////////////////////////////////////////////////////////////////////
  function void write_wishbone_master_imp(eth_wb_seq_item t);
	  eth_wb_seq_item trans;
		$cast(trans,t.clone());
    bds = is_txbd(trans.addr,64);//TODO:txbd num sample from seq item and use it

		if( bds == 1)begin
		  tx_bd_cg.sample(trans.data_q.pop_front());
		end
		if( bds == 0)begin
		  rx_bd_cg.sample(trans.data_q.pop_front());
		end
		if( bds == -1)begin
	    register_cg.sample(trans.addr,trans.data_q.pop_front());
		end
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : write_wishbone_tx_phy
  // argument : eth_phy_seq_item t
  // description : phy tx write function
  ////////////////////////////////////////////////////////////////////////
  function void write_tx_phy(eth_phy_seq_item t);
	  eth_phy_seq_item trans;
		$cast(trans,t.clone());
     
    tx_cg.sample(trans);
  endfunction

  ////////////////////////////////////////////////////////////////////////
  // function name : write_wishbone_rx_phy
  // argument : eth_phy_seq_item t
  // description : phy rx write function
  ////////////////////////////////////////////////////////////////////////
  function void write_rx_phy(eth_phy_seq_item t);
	  eth_phy_seq_item trans;
		$cast(trans,t.clone());
     
    rx_cg.sample(trans);
  endfunction

	function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    $display("\n================ ETH PHY COVERAGE REPORT ================");
    $display(" TX_CG COVERAGE               = %0.2f%%", tx_cg.get_coverage());
    $display("---------------------------------------------------------");
    $display(" RX_CG COVERAGE               = %0.2f%%", rx_cg.get_coverage());
    $display("---------------------------------------------------------");
    $display(" TX_BD_CG COVERAGE               = %0.2f%%", tx_bd_cg.get_coverage());
    $display("---------------------------------------------------------");
    $display(" RX_BD_CG COVERAGE               = %0.2f%%", rx_bd_cg.get_coverage());
    $display("---------------------------------------------------------");
    $display(" REGISTER_CG COVERAGE               = %0.2f%%", register_cg.get_coverage());
    $display("---------------------------------------------------------");
     
    $display("=========================================================\n");
  endfunction

	function automatic int is_txbd(input logic [31:0] addr, input logic [7:0]  txbd_num);
    int index;

    if (addr < 32'h100 || addr > 32'h1FE) begin
		  return -1;
    end else begin
      index = (addr - 32'h100) >> 1;

      if (index < txbd_num)
			  return 1;
      else
			  return 0;
      end
  endfunction

endclass

`endif
