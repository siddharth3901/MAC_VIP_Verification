//------------------------------------------------------------------------------
// Register: eth_moder_reg
// Description:
//   UVM register model for Ethernet Mode Register (MODER).
//   This register controls major MAC operating modes including
//   transmit/receive enable, filtering, duplex mode, CRC handling,
//   padding, loopback, and frame behavior.
//------------------------------------------------------------------------------
`ifndef ETH_MODER_REG
`define ETH_MODER_REG

class eth_moder_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_moder_reg)

  // Register fields
  uvm_reg_field rxen, txen, nopre, bro, iam, pro, ifg, loopbck;
  uvm_reg_field nobckof, exdfr_en, fulld, res11;
  uvm_reg_field dlycrcen, crcen, hugen, pad, recsmall;

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string name="eth_moder_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_moder_reg::new(string name="eth_moder_reg");
  super.new(name, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_moder_reg::build();

  //--------------------------------------------------------------------------
  // Bit 0 : RXEN  - Receiver Enable
  //--------------------------------------------------------------------------
  rxen = uvm_reg_field::type_id::create("rxen");
  rxen.configure(this,1,0,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 1 : TXEN  - Transmitter Enable
  //--------------------------------------------------------------------------
  txen = uvm_reg_field::type_id::create("txen");
  txen.configure(this,1,1,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 2 : NOPRE - No Preamble
  //--------------------------------------------------------------------------
  nopre = uvm_reg_field::type_id::create("nopre");
  nopre.configure(this,1,2,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 3 : BRO - Broadcast Address Enable
  //--------------------------------------------------------------------------
  bro = uvm_reg_field::type_id::create("bro");
  bro.configure(this,1,3,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 4 : IAM - Individual Address Mode
  //--------------------------------------------------------------------------
  iam = uvm_reg_field::type_id::create("iam");
  iam.configure(this,1,4,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 5 : PRO - Promiscuous Mode Enable
  //--------------------------------------------------------------------------
  pro = uvm_reg_field::type_id::create("pro");
  pro.configure(this,1,5,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 6 : IFG - Interframe Gap Check Enable
  //--------------------------------------------------------------------------
  ifg = uvm_reg_field::type_id::create("ifg");
  ifg.configure(this,1,6,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 7 : LOOPBCK - Loopback Enable
  //--------------------------------------------------------------------------
  loopbck = uvm_reg_field::type_id::create("loopbck");
  loopbck.configure(this,1,7,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 8 : NOBCKOF - No Backoff
  //--------------------------------------------------------------------------
  nobckof = uvm_reg_field::type_id::create("nobckof");
  nobckof.configure(this,1,8,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 9 : EXDFR_EN - Excessive Deferral Enable
  //--------------------------------------------------------------------------
  exdfr_en = uvm_reg_field::type_id::create("exdfr_en");
  exdfr_en.configure(this,1,9,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 10 : FULLD - Full Duplex Enable
  //--------------------------------------------------------------------------
  fulld = uvm_reg_field::type_id::create("fulld");
  fulld.configure(this,1,10,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 11 : Reserved
  // Spec says reserved. Marked RO to avoid bit-bash modification.
  //--------------------------------------------------------------------------
  res11 = uvm_reg_field::type_id::create("res11");
  res11.configure(this,1,11,"RO",1,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 12 : DLYCRCEN - Delayed CRC Enable
  //--------------------------------------------------------------------------
  dlycrcen = uvm_reg_field::type_id::create("dlycrcen");
  dlycrcen.configure(this,1,12,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 13 : CRCEN - CRC Enable
  // Default set (part of reset value 0xA000)
  //--------------------------------------------------------------------------
  crcen = uvm_reg_field::type_id::create("crcen");
  crcen.configure(this,1,13,"RW",0,1'b1,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 14 : HUGEN - Huge Frame Enable
  //--------------------------------------------------------------------------
  hugen = uvm_reg_field::type_id::create("hugen");
  hugen.configure(this,1,14,"RW",0,1'b0,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 15 : PAD - Padding Enable
  // Default set (part of reset value 0xA000)
  //--------------------------------------------------------------------------
  pad = uvm_reg_field::type_id::create("pad");
  pad.configure(this,1,15,"RW",0,1'b1,1,0,0);

  //--------------------------------------------------------------------------
  // Bit 16 : RECSMALL - Receive Small Frames Enable
  //--------------------------------------------------------------------------
  recsmall = uvm_reg_field::type_id::create("recsmall");
  recsmall.configure(this,1,16,"RW",0,1'b0,1,0,0);

endfunction

`endif
