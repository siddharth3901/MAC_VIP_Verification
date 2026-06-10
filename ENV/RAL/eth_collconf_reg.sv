//------------------------------------------------------------------------------
// Register: eth_collconf_reg
// Description:
//   UVM register model for Ethernet Collision Configuration Register.
//   This register is 32-bits wide and contains configuration fields related
//   to collision handling behavior.
//------------------------------------------------------------------------------
`ifndef ETH_COLLCONF_REG
`define ETH_COLLCONF_REG

class eth_collconf_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_collconf_reg)

  // Register fields
  uvm_reg_field collvalid;  // Collision valid threshold field
  uvm_reg_field maxret;     // Maximum retry count field

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled for this register
  //--------------------------------------------------------------------------
	extern function new(string n="eth_collconf_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
	extern function void build();

endclass

  function eth_collconf_reg::new(string n="eth_collconf_reg");
    super.new(n, 32, UVM_NO_COVERAGE);
  endfunction

  function void eth_collconf_reg::build();
    //--------------------------------------------------------------------------
    // Field: collvalid
    // Width      : 6 bits
    // LSB Pos    : 0
    // Access     : RW (Read/Write)
    // Reset      : 6'd63
    // Volatile   : 0 (not volatile)
    // Has Reset  : 1 (reset value valid)
    // Is Random  : 0 (not randomized by default)
    //
    // Purpose:
    //   Defines the collision valid window or collision threshold.
    //--------------------------------------------------------------------------
    collvalid = uvm_reg_field::type_id::create("collvalid");
    collvalid.configure(
        this,        // parent register
        6,           // number of bits
        0,           // LSB position
        "RW",        // access type
        0,           // volatile
        6'd63,       // reset value
        1,           // has reset
        0,           // is randomizable
        0            // individually accessible
    );

    //--------------------------------------------------------------------------
    // Field: maxret
    // Width      : 4 bits
    // LSB Pos    : 16
    // Access     : RW (Read/Write)
    // Reset      : 4'd15
    // Volatile   : 0
    // Has Reset  : 1
    // Is Random  : 0
    //
    // Purpose:
    //   Defines the maximum number of retransmission attempts
    //   after collision detection.
    //--------------------------------------------------------------------------
    maxret = uvm_reg_field::type_id::create("maxret");
    maxret.configure(
        this,        // parent register
        4,           // number of bits
        16,          // LSB position
        "RW",        // access type
        0,           // volatile
        4'd15,       // reset value
        1,           // has reset
        0,           // is randomizable
        0            // individually accessible
    );

	endfunction

`endif
