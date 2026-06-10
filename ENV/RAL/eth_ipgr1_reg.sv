//------------------------------------------------------------------------------
// Register: eth_ipgr1_reg
// Description:
//   UVM register model for Ethernet IPGR1 (Inter-Packet Gap Register 1).
//   This 32-bit register controls part of the Inter-Packet Gap timing
//   between transmitted Ethernet frames.
//------------------------------------------------------------------------------
`ifndef ETH_IPGR1_REG
`define ETH_IPGR1_REG

class eth_ipgr1_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_ipgr1_reg)

  // Register fields
  uvm_reg_field ipgr1;  // Inter-Packet Gap segment 1 field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string n="eth_ipgr1_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_ipgr1_reg::new(string n="eth_ipgr1_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_ipgr1_reg::build();

  //--------------------------------------------------------------------------
  // Field: ipgr1
  // Width      : 7 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 7'h0C
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Defines the first segment of the Inter-Packet Gap timing.
  //   Controls spacing between consecutive transmitted Ethernet frames.
  //--------------------------------------------------------------------------

  ipgr1 = uvm_reg_field::type_id::create("ipgr1");
  ipgr1.configure(
      this,       // parent register
      7,          // number of bits
      0,          // LSB position
      "RW",       // access type
      0,          // volatile
      7'h0C,      // reset value
      1,          // has reset
      0,          // is randomizable
      0           // individually accessible
  );

endfunction

`endif
