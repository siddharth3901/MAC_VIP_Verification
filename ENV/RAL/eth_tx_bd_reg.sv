//------------------------------------------------------------------------------
// Register: eth_tx_bd_reg
// Description:
//   UVM register model for Ethernet Transmit Buffer Descriptor (TX BD).
//   This is a 64-bit descriptor consisting of:
//
//   [31:0]  - Status / Control / Length word
//   [63:32] - Transmit buffer pointer
//
//   Used by DMA engine for transmit buffer management.
//------------------------------------------------------------------------------
`ifndef ETH_TX_BD_REG
`define ETH_TX_BD_REG

class eth_tx_bd_reg extends uvm_reg;

  `uvm_object_utils(eth_tx_bd_reg)

  // Status / Control fields
  rand uvm_reg_field LEN, RD, IRQ, WR, PAD, CRC;
  rand uvm_reg_field UR, RTRY, RL, LC, DF, CS;
  rand uvm_reg_field res9, res10;

  // Pointer field
  rand uvm_reg_field TXPNT;

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string name = "eth_tx_bd_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_tx_bd_reg::new(string name = "eth_tx_bd_reg");
  super.new(name, 64, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_tx_bd_reg::build();

  //---------------------------
  // Bits [31:16] - Frame Length
  //---------------------------
  LEN = uvm_reg_field::type_id::create("LEN");
  LEN.configure(this,16,16,"RW",0,16'h0000,1,0,0);

  //---------------------------
  // Bit 15 - RD (Ready)
  //---------------------------
  RD = uvm_reg_field::type_id::create("RD");
  RD.configure(this,1,15,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 14 - IRQ Enable
  //---------------------------
  IRQ = uvm_reg_field::type_id::create("IRQ");
  IRQ.configure(this,1,14,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 13 - WRAP
  //---------------------------
  WR = uvm_reg_field::type_id::create("WR");
  WR.configure(this,1,13,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 12 - PAD Enable
  //---------------------------
  PAD = uvm_reg_field::type_id::create("PAD");
  PAD.configure(this,1,12,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 11 - CRC Enable
  //---------------------------
  CRC = uvm_reg_field::type_id::create("CRC");
  CRC.configure(this,1,11,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bits [10:9] - Reserved
  // Marked RO to avoid bit-bash modifications
  //---------------------------
  res9  = uvm_reg_field::type_id::create("res9");
  res9.configure(this,1,9,"RO",1,1'b0,1,0,0);

  res10 = uvm_reg_field::type_id::create("res10");
  res10.configure(this,1,10,"RO",1,1'b0,1,0,0);

  //---------------------------
  // Bit 8 - UR (Underrun)
  //---------------------------
  UR = uvm_reg_field::type_id::create("UR");
  UR.configure(this,1,8,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bits [7:4] - Retry Count
  //---------------------------
  RTRY = uvm_reg_field::type_id::create("RTRY");
  RTRY.configure(this,4,4,"RW",0,4'h0,1,0,0);

  //---------------------------
  // Bit 3 - Retry Limit
  //---------------------------
  RL = uvm_reg_field::type_id::create("RL");
  RL.configure(this,1,3,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 2 - Late Collision
  //---------------------------
  LC = uvm_reg_field::type_id::create("LC");
  LC.configure(this,1,2,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 1 - Defer Indication
  //---------------------------
  DF = uvm_reg_field::type_id::create("DF");
  DF.configure(this,1,1,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 0 - Carrier Sense Lost
  //---------------------------
  CS = uvm_reg_field::type_id::create("CS");
  CS.configure(this,1,0,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bits [63:32] - Transmit Pointer
  //---------------------------
  TXPNT = uvm_reg_field::type_id::create("TXPNT");
  TXPNT.configure(this,32,32,"RW",0,32'h0000_0000,1,0,0);

endfunction

`endif
