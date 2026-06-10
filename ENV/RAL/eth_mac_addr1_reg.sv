//------------------------------------------------------------------------------
// Register: eth_mac_addr1_reg
// Description:
//   UVM register model for Ethernet MAC Address Register 1.
//   This 32-bit register typically stores the upper 16 bits
//   of the 48-bit MAC address (remaining bits may be reserved).
//------------------------------------------------------------------------------
`ifndef ETH_MAC_ADDR1_REG
`define ETH_MAC_ADDR1_REG

class eth_mac_addr1_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_mac_addr1_reg)

  // Register fields
  uvm_reg_field macaddr1;  // Upper 16 bits of MAC address

  //--------------------------------------------------------------------------
  // Constructor
  // name : Register name
  // 32   : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string name="eth_mac_addr1_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_mac_addr1_reg::new(string name="eth_mac_addr1_reg");
  super.new(name, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_mac_addr1_reg::build();

  //--------------------------------------------------------------------------
  // Field: macaddr1
  // Width      : 16 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 16'h0000
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Stores the upper 16 bits of the device MAC address.
  //   Together with MAC_ADDR0, forms the complete 48-bit MAC address.
  //
  //   MAC Address Layout:
  //     MAC_ADDR1[15:0]  -> MAC[47:32]
  //     MAC_ADDR0[31:0]  -> MAC[31:0]
  //--------------------------------------------------------------------------

  macaddr1 = uvm_reg_field::type_id::create("macaddr1");
  macaddr1.configure(
      this,           // parent register
      16,             // number of bits
      0,              // LSB position
      "RW",           // access type
      0,              // volatile
      16'h0000,       // reset value
      1,              // has reset
      0,              // is randomizable
      0               // individually accessible
  );

endfunction

`endif
