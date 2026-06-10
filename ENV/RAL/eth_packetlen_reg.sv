//------------------------------------------------------------------------------
// Register: eth_packetlen_reg
// Description:
//   UVM register model for Ethernet Packet Length Register.
//   This register defines the minimum and maximum allowed
//   frame lengths for received/transmitted Ethernet frames.
//------------------------------------------------------------------------------
`ifndef ETH_PACKETLEN_REG
`define ETH_PACKETLEN_REG

class eth_packetlen_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_packetlen_reg)

  // Register fields
  uvm_reg_field minfl;   // Minimum frame length
  uvm_reg_field maxfl;   // Maximum frame length

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  extern function new(string n="eth_packetlen_reg");

  //--------------------------------------------------------------------------
  // Build method
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor
//------------------------------------------------------------------------------
function eth_packetlen_reg::new(string n="eth_packetlen_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method
//------------------------------------------------------------------------------
function void eth_packetlen_reg::build();

  //--------------------------------------------------------------------------
  // Field: MINFL  (Minimum Frame Length)
  // Width      : 16 bits
  // LSB Pos    : 0
  // Access     : RW
  // Reset      : 16'h0600 (1536 decimal)
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Defines the minimum allowed Ethernet frame length.
  //   Frames shorter than this value may be dropped
  //   unless RECSMALL mode is enabled.
  //--------------------------------------------------------------------------

  minfl = uvm_reg_field::type_id::create("minfl");
  minfl.configure(
      this,
      16,
      0,
      "RW",
      0,
      16'h0600,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: MAXFL  (Maximum Frame Length)
  // Width      : 16 bits
  // LSB Pos    : 16
  // Access     : RW
  // Reset      : 16'h0040 (64 decimal)
  // Volatile   : 0
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Defines the maximum allowed Ethernet frame length.
  //   Frames exceeding this size may be treated as oversized
  //   unless HUGEN mode is enabled.
  //--------------------------------------------------------------------------

  maxfl = uvm_reg_field::type_id::create("maxfl");
  maxfl.configure(
      this,
      16,
      16,
      "RW",
      0,
      16'h0040,
      1,
      0,
      0
  );

endfunction

`endif
