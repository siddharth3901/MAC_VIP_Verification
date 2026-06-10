//------------------------------------------------------------------------------
// Register: eth_ipgr2_reg
// Description:
//   UVM register model for Ethernet IPGR2 (Inter-Packet Gap Register 2).
//   This 32-bit register controls the second segment of the
//   Inter-Packet Gap timing between transmitted Ethernet frames.
//------------------------------------------------------------------------------
`ifndef ETH_IPGR2_REG
`define ETH_IPGR2_REG

class eth_ipgr2_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_ipgr2_reg)

  // Register fields
  uvm_reg_field ipgr2;  // Inter-Packet Gap segment 2 field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string n="eth_ipgr2_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_ipgr2_reg::new(string n="eth_ipgr2_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_ipgr2_reg::build();

  //--------------------------------------------------------------------------
  // Field: ipgr2
  // Width      : 7 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 7'h12
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Defines the second segment of the Inter-Packet Gap timing.
  //   Works together with IPGR1 to control frame spacing.
  //--------------------------------------------------------------------------

  ipgr2 = uvm_reg_field::type_id::create("ipgr2");
  ipgr2.configure(
      this,       // parent register
      7,          // number of bits
      0,          // LSB position
      "RW",       // access type
      0,          // volatile
      7'h12,      // reset value
      1,          // has reset
      0,          // is randomizable
      0           // individually accessible
  );

endfunction

`endif
