//------------------------------------------------------------------------------
// Register: eth_ipgt_reg
// Description:
//   UVM register model for Ethernet IPGT (Inter-Packet Gap Transmit Register).
//   This 32-bit register defines the minimum Inter-Packet Gap timing
//   for back-to-back frame transmission in Ethernet MAC.
//------------------------------------------------------------------------------
`ifndef ETH_IPGT_REG
`define ETH_IPGT_REG

class eth_ipgt_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_ipgt_reg)

  // Register fields
  uvm_reg_field ipgt;  // Inter-Packet Gap Transmit field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string n="eth_ipgt_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_ipgt_reg::new(string n="eth_ipgt_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_ipgt_reg::build();

  //--------------------------------------------------------------------------
  // Field: ipgt
  // Width      : 7 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 7'h12
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Defines the minimum Inter-Packet Gap for transmitted frames.
  //   Controls spacing between successive frames in half-duplex mode.
  //--------------------------------------------------------------------------

  ipgt = uvm_reg_field::type_id::create("ipgt");
  ipgt.configure(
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
