//------------------------------------------------------------------------------
// Register: eth_mac_addr0_reg
// Description:
//   UVM register model for Ethernet MAC Address Register 0.
//   This 32-bit register typically stores the lower 32 bits
//   of the 48-bit MAC address.
//------------------------------------------------------------------------------
`ifndef ETH_MAC_ADDR0_REG
`define ETH_MAC_ADDR0_REG

class eth_mac_addr0_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_mac_addr0_reg)

  // Register fields
  uvm_reg_field macaddr0;  // Lower 32 bits of MAC address

  //--------------------------------------------------------------------------
  // Constructor
  // name : Register name
  // 32   : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string name="eth_mac_addr0_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_mac_addr0_reg::new(string name="eth_mac_addr0_reg");
  super.new(name, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_mac_addr0_reg::build();

  //--------------------------------------------------------------------------
  // Field: macaddr0
  // Width      : 32 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 32'h0000_0000
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Stores the lower 32 bits of the device MAC address.
  //   Used for Ethernet frame source address generation and filtering.
  //--------------------------------------------------------------------------

  macaddr0 = uvm_reg_field::type_id::create("macaddr0");
  macaddr0.configure(
      this,            // parent register
      32,              // number of bits
      0,               // LSB position
      "RW",            // access type
      0,               // volatile
      32'h0000_0000,   // reset value
      1,               // has reset
      0,               // is randomizable
      0                // individually accessible
  );

endfunction

`endif
