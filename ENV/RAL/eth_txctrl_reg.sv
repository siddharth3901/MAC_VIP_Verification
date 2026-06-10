//------------------------------------------------------------------------------
// Register: eth_txctrl_reg
// Description:
//   UVM register model for Ethernet Transmit Control Register.
//   This register controls transmission of PAUSE frames
//   for flow control operation.
//------------------------------------------------------------------------------
`ifndef ETH_TXCTRL_REG
`define ETH_TXCTRL_REG

class eth_txctrl_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_txctrl_reg)

  // Register fields
  uvm_reg_field txpauserq;   // Transmit PAUSE Request
  uvm_reg_field txpausetv;   // Transmit PAUSE Timer Value

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string n="eth_txctrl_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_txctrl_reg::new(string n="eth_txctrl_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_txctrl_reg::build();

  //--------------------------------------------------------------------------
  // Bit 16 : TXPAUSERQ  (Transmit PAUSE Request)
  //
  // Width      : 1 bit
  // Access     : RW
  // Reset      : 1'b0
  // Volatile   : 1  (self-clearing / hardware controlled)
  //
  // Purpose:
  //   When set, MAC transmits a PAUSE control frame
  //   using the pause timer value from TXPAUSETV field.
  //--------------------------------------------------------------------------

  txpauserq = uvm_reg_field::type_id::create("txpauserq");
  txpauserq.configure(
      this,
      1,
      16,
      "RW",
      1,
      1'b0,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Bits [15:0] : TXPAUSETV  (Transmit PAUSE Timer Value)
  //
  // Width      : 16 bits
  // Access     : RW
  // Reset      : 16'h0000
  // Volatile   : 0
  //
  // Purpose:
  //   Defines the pause time value inserted into the
  //   transmitted PAUSE control frame.
  //
  //   Pause time is measured in slot times (512 bit-times).
  //--------------------------------------------------------------------------

  txpausetv = uvm_reg_field::type_id::create("txpausetv");
  txpausetv.configure(
      this,
      16,
      0,
      "RW",
      0,
      16'h0000,
      1,
      0,
      0
  );

endfunction

`endif
