//------------------------------------------------------------------------------
// Register: eth_miistatus_reg
// Description:
//   UVM register model for Ethernet MII Status Register.
//   This register provides status information about
//   MDIO/MII operations and PHY link condition.
//------------------------------------------------------------------------------
`ifndef ETH_MIISTATUS_REG
`define ETH_MIISTATUS_REG

class eth_miistatus_reg extends uvm_reg;

  // Register factory registration
  `uvm_object_utils(eth_miistatus_reg)

  // Register fields
  uvm_reg_field linkfail;  // Link failure status
  uvm_reg_field busy;      // MDIO operation busy flag
  uvm_reg_field nvalid;    // Data not valid indicator

  //--------------------------------------------------------------------------
  // Constructor
  // n  : Register name
  // 32 : Register width (32 bits)
  // UVM_NO_COVERAGE : Functional coverage disabled
  //--------------------------------------------------------------------------
  extern function new(string n="eth_miistatus_reg");

  //--------------------------------------------------------------------------
  // Build method
  // Creates and configures register fields
  //--------------------------------------------------------------------------
  extern function void build();

endclass


//------------------------------------------------------------------------------
// Constructor Definition
//------------------------------------------------------------------------------
function eth_miistatus_reg::new(string n="eth_miistatus_reg");
  super.new(n, 32, UVM_NO_COVERAGE);
endfunction


//------------------------------------------------------------------------------
// Build Method Definition
//------------------------------------------------------------------------------
function void eth_miistatus_reg::build();

  //--------------------------------------------------------------------------
  // Field: linkfail
  // Width      : 1 bit
  // LSB Pos    : 0
  // Access     : RO (Read Only)
  // Reset      : 1'b0
  // Volatile   : 1 (hardware-driven status)
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Indicates PHY link failure condition.
  //
  //   1 -> Link failure detected
  //   0 -> Link OK
  //--------------------------------------------------------------------------

  linkfail = uvm_reg_field::type_id::create("linkfail");
  linkfail.configure(
      this,
      1,
      0,
      "RO",
      1,
      1'b0,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: busy
  // Width      : 1 bit
  // LSB Pos    : 1
  // Access     : RO
  // Reset      : 1'b0
  // Volatile   : 1
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Indicates that an MDIO transaction is in progress.
  //
  //   1 -> MDIO interface busy
  //   0 -> MDIO interface idle
  //--------------------------------------------------------------------------

  busy = uvm_reg_field::type_id::create("busy");
  busy.configure(
      this,
      1,
      1,
      "RO",
      1,
      1'b0,
      1,
      0,
      0
  );


  //--------------------------------------------------------------------------
  // Field: nvalid
  // Width      : 1 bit
  // LSB Pos    : 2
  // Access     : RO
  // Reset      : 1'b0
  // Volatile   : 1
  // Has Reset  : 1
  // Is Random  : 0
  //
  // Purpose:
  //   Indicates read data not valid.
  //
  //   1 -> Data from PHY is not valid
  //   0 -> Data is valid and can be read
  //--------------------------------------------------------------------------

  nvalid = uvm_reg_field::type_id::create("nvalid");
  nvalid.configure(
      this,
      1,
      2,
      "RO",
      1,
      1'b0,
      1,
      0,
      0
  );

endfunction

`endif
