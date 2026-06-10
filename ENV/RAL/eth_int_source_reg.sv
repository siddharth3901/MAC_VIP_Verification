//------------------------------------------------------------------------------
// Register: eth_int_source_reg
// Description:
//   UVM register model for Ethernet Interrupt Source Register.
//   This 32-bit register indicates pending interrupt sources.
//   Each bit is W1C (Write-One-to-Clear):
//     - Hardware sets the bit when an interrupt event occurs.
//     - Software clears the bit by writing '1' to it.
//------------------------------------------------------------------------------
`ifndef ETH_INT_SOURCE_REG
`define ETH_INT_SOURCE_REG

class eth_int_source_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_int_source_reg)

  // Register fields (Interrupt Source Bits)
  uvm_reg_field txb;   // Transmit Buffer interrupt
  uvm_reg_field txe;   // Transmit Error interrupt
  uvm_reg_field rxb;   // Receive Buffer interrupt
  uvm_reg_field rxe;   // Receive Error interrupt
  uvm_reg_field busy;  // Busy interrupt
  uvm_reg_field txc;   // Transmit Control frame interrupt
  uvm_reg_field rxc;   // Receive Control frame interrupt

  //--------------------------------------------------------------------------
  // Constructor
  // name : Register name
  // 32   : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string name="eth_int_source_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures interrupt source fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_int_source_reg::new(string name="eth_int_source_reg");
  super.new(name, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_int_source_reg::build();

  //--------------------------------------------------------------------------
  // All fields below:
  // Width      : 1 bit each
  // Access     : W1C (Write 1 to Clear)
  // Reset      : 1'b0
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //--------------------------------------------------------------------------

  // Bit 0 – TX Buffer Interrupt Source
  txb = uvm_reg_field::type_id::create("txb");
  txb.configure(this, 1, 0, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 1 – TX Error Interrupt Source
  txe = uvm_reg_field::type_id::create("txe");
  txe.configure(this, 1, 1, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 2 – RX Buffer Interrupt Source
  rxb = uvm_reg_field::type_id::create("rxb");
  rxb.configure(this, 1, 2, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 3 – RX Error Interrupt Source
  rxe = uvm_reg_field::type_id::create("rxe");
  rxe.configure(this, 1, 3, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 4 – Busy Interrupt Source
  busy = uvm_reg_field::type_id::create("busy");
  busy.configure(this, 1, 4, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 5 – TX Control Frame Interrupt Source
  txc = uvm_reg_field::type_id::create("txc");
  txc.configure(this, 1, 5, "W1C", 0, 1'b0, 1, 0, 0);

  // Bit 6 – RX Control Frame Interrupt Source
  rxc = uvm_reg_field::type_id::create("rxc");
  rxc.configure(this, 1, 6, "W1C", 0, 1'b0, 1, 0, 0);

endfunction

`endif
