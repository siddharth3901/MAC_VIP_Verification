//------------------------------------------------------------------------------
// Register: eth_hash1_reg
// Description:
//   UVM register model for Ethernet Hash Register 1.
//   This register is 32-bits wide and typically stores the upper 32 bits
//   of the multicast hash table used for address filtering.
//------------------------------------------------------------------------------
`ifndef ETH_HASH1_REG
`define ETH_HASH1_REG

class eth_hash1_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_hash1_reg)

  // Register fields
  uvm_reg_field hash1;  // 32-bit hash table field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
  extern function new(string n="eth_hash1_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_hash1_reg::new(string n="eth_hash1_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_hash1_reg::build();

  //--------------------------------------------------------------------------
  // Field: hash1
  // Width      : 32 bits
  // LSB Pos    : 0
  // Access     : RW (Read/Write)
  // Reset      : 32'h0000_0000
  // Volatile   : 0 (not volatile)
  // Has Reset  : 1 (reset value valid)
  // Is Random  : 0 (not randomized by default)
  //
  // Purpose:
  //   Stores the upper 32 bits of the multicast hash table.
  //   Used for hash-based multicast address filtering in Ethernet MAC.
  //--------------------------------------------------------------------------

  hash1 = uvm_reg_field::type_id::create("hash1");
  hash1.configure(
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

