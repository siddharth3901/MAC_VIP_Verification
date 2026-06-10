//------------------------------------------------------------------------------
// Register: eth_rx_bd_reg
// Description:
//   UVM register model for Ethernet Receive Buffer Descriptor (RX BD).
//   This is a 64-bit descriptor consisting of:
//
//   [31:0]  - Status / Control / Length word
//   [63:32] - Receive buffer pointer
//
//   Used by DMA engine for receive buffer management.
//------------------------------------------------------------------------------
`ifndef ETH_RX_BD_REG
`define ETH_RX_BD_REG

class eth_rx_bd_reg extends uvm_reg;

  `uvm_object_utils(eth_rx_bd_reg)

  // Status/Control fields
  rand uvm_reg_field LEN, E, IRQ, WRAP;
  rand uvm_reg_field CF, M, OR, IS, DN, TL, SF, CRC, LC;
  rand uvm_reg_field res9, res10, res11, res12;

  // Pointer field
  rand uvm_reg_field RXPNT;

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string name = "eth_rx_bd_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_rx_bd_reg::new(string name = "eth_rx_bd_reg");
  super.new(name, 64, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_rx_bd_reg::build();

  //---------------------------
  // Bits [31:16] - Frame Length
  //---------------------------
  LEN = uvm_reg_field::type_id::create("LEN");
  LEN.configure(this,16,16,"RW",0,16'h0000,1,0,0);

  //---------------------------
  // Bit 15 - E (Empty)
  //---------------------------
  E = uvm_reg_field::type_id::create("E");
  E.configure(this,1,15,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 14 - IRQ Enable
  //---------------------------
  IRQ = uvm_reg_field::type_id::create("IRQ");
  IRQ.configure(this,1,14,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 13 - WRAP
  //---------------------------
  WRAP = uvm_reg_field::type_id::create("WRAP");
  WRAP.configure(this,1,13,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bits [12:9] - Reserved
  // Marked RO so bit-bash skips them
  //---------------------------
  res9  = uvm_reg_field::type_id::create("res9");
  res9.configure(this,1,9,"RO",1,1'b0,1,0,0);

  res10 = uvm_reg_field::type_id::create("res10");
  res10.configure(this,1,10,"RO",1,1'b0,1,0,0);

  res11 = uvm_reg_field::type_id::create("res11");
  res11.configure(this,1,11,"RO",1,1'b0,1,0,0);

  res12 = uvm_reg_field::type_id::create("res12");
  res12.configure(this,1,12,"RO",1,1'b0,1,0,0);

  //---------------------------
  // Bit 8 - CF (Control Frame)
  //---------------------------
  CF = uvm_reg_field::type_id::create("CF");
  CF.configure(this,1,8,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 7 - M (Multicast)
  //---------------------------
  M = uvm_reg_field::type_id::create("M");
  M.configure(this,1,7,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 6 - OR (Overrun)
  //---------------------------
  OR = uvm_reg_field::type_id::create("OR");
  OR.configure(this,1,6,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 5 - IS (Invalid Symbol)
  //---------------------------
  IS = uvm_reg_field::type_id::create("IS");
  IS.configure(this,1,5,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 4 - DN (Dribble Nibble)
  //---------------------------
  DN = uvm_reg_field::type_id::create("DN");
  DN.configure(this,1,4,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 3 - TL (Too Long)
  //---------------------------
  TL = uvm_reg_field::type_id::create("TL");
  TL.configure(this,1,3,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 2 - SF (Short Frame)
  //---------------------------
  SF = uvm_reg_field::type_id::create("SF");
  SF.configure(this,1,2,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 1 - CRC Error
  //---------------------------
  CRC = uvm_reg_field::type_id::create("CRC");
  CRC.configure(this,1,1,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bit 0 - LC (Late Collision)
  //---------------------------
  LC = uvm_reg_field::type_id::create("LC");
  LC.configure(this,1,0,"RW",0,1'b0,1,0,0);

  //---------------------------
  // Bits [63:32] - Receive Pointer
  //---------------------------
  RXPNT = uvm_reg_field::type_id::create("RXPNT");
  RXPNT.configure(this,32,32,"RW",0,32'h0000_0000,1,0,0);

endfunction

`endif
